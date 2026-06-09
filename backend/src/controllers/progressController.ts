import { Response, NextFunction } from 'express';
import { z } from 'zod';
import { AuthRequest } from '../types/index';
import { prisma } from '../lib/prisma';

// SM-2 rating: 0=Again 3=Good 5=Easy
const progressSchema = z.object({
  wordId: z.number().int().positive(),
  rating: z.number().int().min(0).max(5),
});

const XP_PER_RATING: Record<number, number> = { 0: 0, 1: 2, 2: 4, 3: 8, 4: 12, 5: 15 };

/** Cap so nextReview never overflows (Prisma rejects dates far in the future). */
const MAX_REVIEW_INTERVAL_DAYS = 365;
const MS_PER_DAY = 86_400_000;

function sm2(
  rating: number,
  repetitions: number,
  interval: number,
  easeFactor: number
): { interval: number; repetitions: number; easeFactor: number; status: string } {
  if (rating < 3) {
    return { interval: 1, repetitions: 0, easeFactor, status: 'learning' };
  }

  const newEF = Math.max(1.3, easeFactor + 0.1 - (5 - rating) * (0.08 + (5 - rating) * 0.02));
  let newInterval: number;

  if (repetitions === 0) newInterval = 1;
  else if (repetitions === 1) newInterval = 6;
  else newInterval = Math.round(interval * newEF);

  newInterval = Math.min(Math.max(newInterval, 1), MAX_REVIEW_INTERVAL_DAYS);

  const status = newInterval >= 21 ? 'mastered' : 'review';

  return {
    interval: newInterval,
    repetitions: repetitions + 1,
    easeFactor: newEF,
    status,
  };
}

function addDays(from: Date, days: number): Date {
  const capped = Math.min(Math.max(days, 0), MAX_REVIEW_INTERVAL_DAYS);
  return new Date(from.getTime() + capped * MS_PER_DAY);
}

export async function recordProgress(req: AuthRequest, res: Response, next: NextFunction): Promise<void> {
  try {
    const { wordId, rating } = progressSchema.parse(req.body);
    const userId = req.userId!;

    const existing = await prisma.userProgress.findUnique({ where: { userId_wordId: { userId, wordId } } });

    const priorInterval = Math.min(existing?.interval ?? 1, MAX_REVIEW_INTERVAL_DAYS);

    const { interval, repetitions, easeFactor, status } = sm2(
      rating,
      existing?.repetitions ?? 0,
      priorInterval,
      existing?.easeFactor ?? 2.5
    );

    const nextReview = addDays(new Date(), interval);

    const progress = await prisma.userProgress.upsert({
      where: { userId_wordId: { userId, wordId } },
      create: { userId, wordId, status, interval, repetitions, easeFactor, nextReview, lastReview: new Date() },
      update: { status, interval, repetitions, easeFactor, nextReview, lastReview: new Date() },
    });

    const xpGain = XP_PER_RATING[rating] ?? 0;
    if (xpGain > 0) {
      await prisma.user.update({ where: { id: userId }, data: { xp: { increment: xpGain } } });
    }

    await updateStreak(userId);

    res.json({ progress, xpGain });
  } catch (err) {
    next(err);
  }
}

export async function updateStreak(userId: number): Promise<void> {
  const user = await prisma.user.findUniqueOrThrow({ where: { id: userId } });
  const now = new Date();
  const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());
  const lastActive = user.lastActiveDate ? new Date(user.lastActiveDate.getFullYear(), user.lastActiveDate.getMonth(), user.lastActiveDate.getDate()) : null;

  const diffDays = lastActive ? Math.floor((today.getTime() - lastActive.getTime()) / 86_400_000) : null;

  let streak = user.streak;
  if (diffDays === null || diffDays > 1) {
    streak = 1;
  } else if (diffDays === 1) {
    streak = streak + 1;
  }

  await prisma.user.update({ where: { id: userId }, data: { streak, lastActiveDate: now } });
}
