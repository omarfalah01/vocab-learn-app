import { prisma } from './prisma';

type VocabPair = { english: string; kurdish?: string };

/** Add a word to the user's practice queue (due now). Skips words already tracked. */
export async function queueWordForPractice(userId: number, wordId: number): Promise<void> {
  const existing = await prisma.userProgress.findUnique({
    where: { userId_wordId: { userId, wordId } },
  });
  if (existing) return;

  await prisma.userProgress.create({
    data: {
      userId,
      wordId,
      status: 'learning',
      interval: 1,
      repetitions: 0,
      easeFactor: 2.5,
      nextReview: new Date(),
    },
  });
}

function addVocabPair(pairs: VocabPair[], english: string, kurdish?: string): void {
  const e = english.trim();
  if (!e || e.length < 2) return;
  const k = kurdish?.trim();
  pairs.push({ english: e, kurdish: k && k !== e ? k : undefined });
}

/** Collect english/kurdish pairs from any exercise JSON shape. */
function extractVocabFromExerciseData(
  data: Record<string, unknown> | null,
  linkedKurdish?: string | null,
): VocabPair[] {
  if (!data) return [];
  const pairs: VocabPair[] = [];

  const translation =
    typeof data.translation === 'string' ? data.translation : linkedKurdish ?? undefined;

  if (typeof data.word === 'string') {
    addVocabPair(pairs, data.word, translation);
  }

  for (const key of ['answer', 'parts', 'words'] as const) {
    const list = data[key];
    if (!Array.isArray(list)) continue;
    for (const item of list) {
      if (typeof item === 'string') addVocabPair(pairs, item);
    }
  }

  return pairs;
}

export const MEANING_EXERCISE_TYPES = ['watch', 'listen_word'] as const;

/** Duplicate only when both English and Kurdish match (English compared case-insensitively). */
export function meaningPairKey(english: string, kurdish: string): string {
  return `${english.trim().toLowerCase()}\0${kurdish.trim()}`;
}

async function upsertWordForLevel(
  levelId: number,
  english: string,
  kurdish?: string,
): Promise<number> {
  const normalized = english.trim();
  const kurdishText = kurdish?.trim();
  let word = await prisma.word.findFirst({
    where: { levelId, englishText: { equals: normalized, mode: 'insensitive' } },
  });

  if (!word) {
    const fallbackKurdish =
      kurdishText ||
      (
        await prisma.word.findFirst({
          where: { englishText: { equals: normalized, mode: 'insensitive' } },
          select: { kurdishText: true },
        })
      )?.kurdishText ||
      normalized;

    word = await prisma.word.create({
      data: {
        levelId,
        englishText: normalized,
        kurdishText: fallbackKurdish,
      },
    });
    return word.id;
  }

  if (kurdishText && word.kurdishText !== kurdishText) {
    word = await prisma.word.update({
      where: { id: word.id },
      data: { kurdishText },
    });
  }

  return word.id;
}

/** One DB row per English+Kurdish pair within a level (same pair reuses the row). */
async function findOrCreateWordForMeaningPair(
  levelId: number,
  english: string,
  kurdish: string,
): Promise<number> {
  const eng = english.trim();
  const kur = kurdish.trim();

  const existing = await prisma.word.findFirst({
    where: {
      levelId,
      englishText: { equals: eng, mode: 'insensitive' },
      kurdishText: kur,
    },
  });
  if (existing) return existing.id;

  const word = await prisma.word.create({
    data: { levelId, englishText: eng, kurdishText: kur },
  });
  return word.id;
}

/** Pull vocabulary from exercises and the words table for a level. */
export async function syncWordsFromExercises(levelId: number): Promise<number[]> {
  const exercises = await prisma.exercise.findMany({
    where: { levelId },
    include: { word: true },
  });
  const wordIds: number[] = [];

  for (const ex of exercises) {
    if (ex.wordId) {
      wordIds.push(ex.wordId);
    }

    const pairs = extractVocabFromExerciseData(
      ex.data as Record<string, unknown> | null,
      ex.word?.kurdishText,
    );

    for (const pair of pairs) {
      const id = await upsertWordForLevel(levelId, pair.english, pair.kurdish);
      wordIds.push(id);
    }
  }

  return [...new Set(wordIds)];
}

/** Queue all vocabulary from a level the user just finished. */
export async function queueLevelWordsForPractice(userId: number, levelId: number): Promise<void> {
  const tableWords = await prisma.word.findMany({ where: { levelId }, select: { id: true } });
  const exerciseWordIds = await syncWordsFromExercises(levelId);
  const allIds = [...new Set([...tableWords.map((w) => w.id), ...exerciseWordIds])];

  for (const wordId of allIds) {
    await queueWordForPractice(userId, wordId);
  }
}

/**
 * Levels the user has already passed.
 * `currentLevelId` is the next level to play (same rule as the home path).
 */
export async function completedLevelIdsForUser(userId: number): Promise<number[]> {
  const user = await prisma.user.findUnique({
    where: { id: userId },
    select: { currentLevelId: true },
  });

  const allLevels = await prisma.level.findMany({
    orderBy: [{ section: { sortOrder: 'asc' } }, { sortOrder: 'asc' }],
    include: { section: true },
  });

  if (!user?.currentLevelId) {
    return allLevels.map((l) => l.id);
  }

  const current = allLevels.find((l) => l.id === user.currentLevelId);
  if (!current) return [];

  const completed: number[] = [];
  for (const level of allLevels) {
    if (level.section.sortOrder < current.section.sortOrder) {
      completed.push(level.id);
    } else if (
      level.section.sortOrder === current.section.sortOrder &&
      level.sortOrder < current.sortOrder
    ) {
      completed.push(level.id);
    }
  }
  return completed;
}

/** Backfill practice queue for levels the user completed before this feature existed. */
export async function ensureCompletedLevelWordsQueued(userId: number): Promise<void> {
  const levelIds = await completedLevelIdsForUser(userId);
  for (const levelId of levelIds) {
    await queueLevelWordsForPractice(userId, levelId);
  }
}

export type MeaningVocab = {
  wordId: number;
  english: string;
  kurdish: string;
  levelId: number;
};

/**
 * Meaning puzzle vocabulary from `watch` and `listen_word` on completed levels.
 * Skips a row only when English AND Kurdish are both the same (e.g. watch + listen_word
 * teaching the same pair). Different English or different Kurdish → separate question.
 */
export async function collectMeaningVocabulary(userId: number): Promise<MeaningVocab[]> {
  const levelIds = await completedLevelIdsForUser(userId);
  if (!levelIds.length) return [];

  const exercises = await prisma.exercise.findMany({
    where: {
      levelId: { in: levelIds },
      type: { in: [...MEANING_EXERCISE_TYPES] },
    },
    orderBy: [{ levelId: 'asc' }, { sortOrder: 'asc' }, { id: 'asc' }],
  });

  const byPair = new Map<string, MeaningVocab>();

  for (const ex of exercises) {
    const data = ex.data as Record<string, unknown> | null;
    if (!data) continue;

    const english = typeof data.word === 'string' ? data.word.trim() : '';
    const kurdish = typeof data.translation === 'string' ? data.translation.trim() : '';
    if (!english || !kurdish) continue;

    const key = meaningPairKey(english, kurdish);
    if (byPair.has(key)) continue;

    const wordId = await findOrCreateWordForMeaningPair(ex.levelId, english, kurdish);
    await queueWordForPractice(userId, wordId);
    byPair.set(key, { wordId, english, kurdish, levelId: ex.levelId });
  }

  return [...byPair.values()];
}
