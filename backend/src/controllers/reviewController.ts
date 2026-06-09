import { Response, NextFunction } from 'express';
import { AuthRequest } from '../types/index';
import { prisma } from '../lib/prisma';
import { ensureCompletedLevelWordsQueued, collectMeaningVocabulary } from '../lib/practiceQueue';

export async function getDueReviews(req: AuthRequest, res: Response, next: NextFunction): Promise<void> {
  try {
    const limit = Math.min(parseInt((req.query.limit as string) ?? '100', 10), 200);
    const puzzle = (req.query.puzzle as string | undefined)?.toLowerCase();
    const userId = req.userId!;

    if (puzzle === 'meaning' || puzzle === 'translation') {
      const vocab = await collectMeaningVocabulary(userId);
      if (!vocab.length) {
        res.json([]);
        return;
      }

      const items = [];
      for (const entry of vocab) {
        const word = await prisma.word.findUnique({ where: { id: entry.wordId } });
        if (!word) continue;

        const progress = await prisma.userProgress.findUnique({
          where: { userId_wordId: { userId, wordId: entry.wordId } },
        });
        if (!progress) continue;

        // Always show the exact pair from the exercise, not a merged DB row.
        items.push({
          progress,
          word: {
            ...word,
            englishText: entry.english,
            kurdishText: entry.kurdish,
          },
        });
        if (items.length >= limit) break;
      }

      res.json(items);
      return;
    }

    await ensureCompletedLevelWordsQueued(userId);

    const due = await prisma.userProgress.findMany({
      where: {
        userId,
        status: { in: ['learning', 'review', 'new'] },
      },
      include: { word: true },
      orderBy: [{ nextReview: 'asc' }, { id: 'asc' }],
      take: limit,
    });

    res.json(due.map((p) => ({ progress: p, word: p.word })));
  } catch (err) {
    next(err);
  }
}
