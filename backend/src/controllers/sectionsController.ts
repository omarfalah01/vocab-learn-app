import { Response, NextFunction } from 'express';
import { AuthRequest } from '../types/index';
import { prisma } from '../lib/prisma';

export async function getSections(req: AuthRequest, res: Response, next: NextFunction): Promise<void> {
  try {
    const userId = req.userId!;

    const [sections, stars] = await Promise.all([
      prisma.section.findMany({
        orderBy: { sortOrder: 'asc' },
        include: {
          levels: {
            orderBy: { sortOrder: 'asc' },
            include: { _count: { select: { words: true } } },
          },
        },
      }),
      prisma.levelStar.findMany({
        where: { userId },
        select: { levelId: true, stars: true },
      }),
    ]);

    const starsByLevel = new Map(stars.map((s) => [s.levelId, s.stars]));

    const withStars = sections.map((section) => ({
      ...section,
      levels: section.levels.map((level) => ({
        ...level,
        stars: starsByLevel.get(level.id) ?? 0,
      })),
    }));

    res.json(withStars);
  } catch (err) {
    next(err);
  }
}
