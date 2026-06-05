import { Response, NextFunction } from 'express';
import { AuthRequest } from '../types/index';
import { prisma } from '../lib/prisma';

export async function getDueReviews(req: AuthRequest, res: Response, next: NextFunction): Promise<void> {
  try {
    const limit = Math.min(parseInt((req.query.limit as string) ?? '20', 10), 100);

    const due = await prisma.userProgress.findMany({
      where: {
        userId: req.userId!,
        nextReview: { lte: new Date() },
        status: { in: ['learning', 'review'] },
      },
      include: { word: true },
      orderBy: { nextReview: 'asc' },
      take: limit,
    });

    res.json(due.map((p) => ({ progress: p, word: p.word })));
  } catch (err) {
    next(err);
  }
}
