import { Response, NextFunction } from 'express';
import { AuthRequest } from '../types/index';
import { prisma } from '../lib/prisma';

export async function getLevels(_req: AuthRequest, res: Response, next: NextFunction): Promise<void> {
  try {
    const levels = await prisma.level.findMany({
      orderBy: { sortOrder: 'asc' },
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
