import { Response, NextFunction } from 'express';
import { z } from 'zod';
import { AuthRequest } from '../types/index';
import { prisma } from '../lib/prisma';
import { updateStreak } from './progressController';
import { queueLevelWordsForPractice } from '../lib/practiceQueue';

async function findNextLevel(completedLevelId: number) {
  const current = await prisma.level.findUnique({
    where: { id: completedLevelId },
    include: { section: true },
  });
  if (!current) return null;

  const nextInSection = await prisma.level.findFirst({
    where: {
      sectionId: current.sectionId,
      sortOrder: { gt: current.sortOrder },
    },
    orderBy: { sortOrder: 'asc' },
  });
  if (nextInSection) return nextInSection;

  return prisma.level.findFirst({
    where: {
      section: { sortOrder: { gt: current.section.sortOrder } },
    },
    orderBy: [{ section: { sortOrder: 'asc' } }, { sortOrder: 'asc' }],
  });
}

const completeLevelSchema = z.object({
  xpEarned: z.number().int().min(0).default(0),
  stars: z.number().int().min(0).max(3).default(0),
  score: z.number().int().min(0).max(100).default(0),
});

export async function completeLevel(req: AuthRequest, res: Response, next: NextFunction): Promise<void> {
  try {
    const levelId = parseInt(req.params.id, 10);
    if (isNaN(levelId)) {
      res.status(400).json({ error: 'Invalid level id' });
      return;
    }

    const { xpEarned, stars, score } = completeLevelSchema.parse(req.body ?? {});
    const userId = req.userId!;

    const level = await prisma.level.findUnique({ where: { id: levelId } });
    if (!level) {
      res.status(404).json({ error: 'Level not found' });
      return;
    }

    const existing = await prisma.user.findUnique({
      where: { id: userId },
      select: { currentLevelId: true },
    });

    const nextLevel = await findNextLevel(levelId);

    // Only advance when finishing the user's current level. Replaying an earlier
    // level (e.g. section 1 while on section 2) must not move progress backward.
    const shouldAdvance = existing?.currentLevelId === levelId;
    const newCurrentLevelId = shouldAdvance
      ? (nextLevel?.id ?? null)
      : (existing?.currentLevelId ?? null);

    const user = await prisma.user.update({
      where: { id: userId },
      data: {
        xp: { increment: xpEarned },
        currentLevelId: newCurrentLevelId,
      },
      select: {
        id: true,
        name: true,
        email: true,
        xp: true,
        streak: true,
        currentLevelId: true,
      },
    });

    await updateStreak(userId);
    await queueLevelWordsForPractice(userId, levelId);

    // Persist the best star rating for this level — never downgrade it.
    const existingStar = await prisma.levelStar.findUnique({
      where: { userId_levelId: { userId, levelId } },
      select: { stars: true, score: true },
    });
    const bestStars = Math.max(existingStar?.stars ?? 0, stars);
    const bestScore = Math.max(existingStar?.score ?? 0, score);
    await prisma.levelStar.upsert({
      where: { userId_levelId: { userId, levelId } },
      create: { userId, levelId, stars, score },
      update: { stars: bestStars, score: bestScore },
    });

    res.json({ user, nextLevelId: nextLevel?.id ?? null, stars: bestStars });
  } catch (err) {
    next(err);
  }
}

export async function getLevels(_req: AuthRequest, res: Response, next: NextFunction): Promise<void> {
  try {
    const levels = await prisma.level.findMany({
      orderBy: [{ section: { sortOrder: 'asc' } }, { sortOrder: 'asc' }],
      include: { _count: { select: { words: true } } },
    });
    res.json(levels);
  } catch (err) {
    next(err);
  }
}

export async function getLevelWords(req: AuthRequest, res: Response, next: NextFunction): Promise<void> {
  try {
    const levelId = parseInt(req.params.id, 10);
    if (isNaN(levelId)) {
      res.status(400).json({ error: 'Invalid level id' });
      return;
    }

    const words = await prisma.word.findMany({
      where: { levelId },
      orderBy: { id: 'asc' },
    });

    if (!words.length) {
      const level = await prisma.level.findUnique({ where: { id: levelId } });
      if (!level) {
        res.status(404).json({ error: 'Level not found' });
        return;
      }
    }

    res.json(words);
  } catch (err) {
    next(err);
  }
}

export async function getLevelExercises(req: AuthRequest, res: Response, next: NextFunction): Promise<void> {
  try {
    const levelId = parseInt(req.params.id, 10);
    if (isNaN(levelId)) {
      res.status(400).json({ error: 'Invalid level id' });
      return;
    }

    const level = await prisma.level.findUnique({ where: { id: levelId } });
    if (!level) {
      res.status(404).json({ error: 'Level not found' });
      return;
    }

    const exercises = await prisma.exercise.findMany({
      where: { levelId },
      orderBy: [{ sortOrder: 'asc' }, { id: 'asc' }],
    });

    res.json(exercises);
  } catch (err) {
    next(err);
  }
}
