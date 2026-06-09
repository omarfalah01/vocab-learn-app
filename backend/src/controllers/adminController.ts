import { Response, NextFunction } from 'express';
import { z } from 'zod';
import { AuthRequest } from '../types/index';
import { prisma } from '../lib/prisma';

const sectionSchema = z.object({
  slug: z.string().min(1).max(80),
  title: z.string().min(1).max(200),
  sortOrder: z.number().int().default(0),
});

const levelSchema = z.object({
  sectionId: z.number().int().positive(),
  code: z.string().min(1).max(20),
  name: z.string().min(1).max(120),
  sortOrder: z.number().int().default(0),
});

const wordSchema = z.object({
  levelId: z.number().int().positive(),
  englishText: z.string().min(1),
  kurdishText: z.string().min(1),
  phonetic: z.string().optional().nullable(),
  partOfSpeech: z.string().optional().nullable(),
  englishExample: z.string().optional().nullable(),
  kurdishExample: z.string().optional().nullable(),
  mediaType: z.enum(['video', 'image', 'none']).default('none'),
  videoUrl: z.string().optional().nullable(),
  audioUrl: z.string().optional().nullable(),
});

const exerciseSchema = z.object({
  levelId: z.number().int().positive(),
  wordId: z.number().int().positive().optional().nullable(),
  type: z.string().min(1).max(40),
  sortOrder: z.number().int().default(0),
  data: z.record(z.unknown()),
});

const puzzleTypes = ['unscramble', 'meaning', 'translation', 'true-false'] as const;

const puzzleSchema = z.object({
  levelId: z.number().int().positive(),
  wordId: z.number().int().positive(),
  type: z.enum(puzzleTypes),
  sortOrder: z.number().int().default(0),
  data: z.record(z.unknown()).optional(),
});

const puzzleUpdateSchema = z.object({
  wordId: z.number().int().positive().optional(),
  type: z.enum(puzzleTypes).optional(),
  sortOrder: z.number().int().optional(),
  data: z.record(z.unknown()).optional(),
});

export async function createSection(req: AuthRequest, res: Response, next: NextFunction): Promise<void> {
  try {
    const body = sectionSchema.parse(req.body);
    const section = await prisma.section.create({ data: body });
    res.status(201).json(section);
  } catch (err) {
    next(err);
  }
}

export async function createLevel(req: AuthRequest, res: Response, next: NextFunction): Promise<void> {
  try {
    const body = levelSchema.parse(req.body);
    const section = await prisma.section.findUnique({ where: { id: body.sectionId } });
    if (!section) {
      res.status(404).json({ error: 'Section not found' });
      return;
    }
    const level = await prisma.level.create({ data: body });
    res.status(201).json(level);
  } catch (err) {
    next(err);
  }
}

export async function createWord(req: AuthRequest, res: Response, next: NextFunction): Promise<void> {
  try {
    const body = wordSchema.parse(req.body);
    const level = await prisma.level.findUnique({ where: { id: body.levelId } });
    if (!level) {
      res.status(404).json({ error: 'Level not found' });
      return;
    }
    const word = await prisma.word.create({
      data: {
        ...body,
        phonetic: body.phonetic || null,
        partOfSpeech: body.partOfSpeech || null,
        englishExample: body.englishExample || null,
        kurdishExample: body.kurdishExample || null,
        videoUrl: body.videoUrl || null,
        audioUrl: body.audioUrl || null,
      },
    });
    res.status(201).json(word);
  } catch (err) {
    next(err);
  }
}

export async function createExercise(req: AuthRequest, res: Response, next: NextFunction): Promise<void> {
  try {
    const body = exerciseSchema.parse(req.body);
    const level = await prisma.level.findUnique({ where: { id: body.levelId } });
    if (!level) {
      res.status(404).json({ error: 'Level not found' });
      return;
    }
    if (body.wordId) {
      const word = await prisma.word.findUnique({ where: { id: body.wordId } });
      if (!word) {
        res.status(404).json({ error: 'Word not found' });
        return;
      }
    }
    const exercise = await prisma.exercise.create({
      data: {
        levelId: body.levelId,
        wordId: body.wordId ?? null,
        type: body.type,
        sortOrder: body.sortOrder,
        data: body.data,
      },
    });
    res.status(201).json(exercise);
  } catch (err) {
    next(err);
  }
}

const exerciseUpdateSchema = z.object({
  wordId: z.number().int().positive().nullable().optional(),
  type: z.string().min(1).max(40).optional(),
  sortOrder: z.number().int().optional(),
  data: z.record(z.unknown()).optional(),
});

export async function updateExercise(req: AuthRequest, res: Response, next: NextFunction): Promise<void> {
  try {
    const id = parseInt(req.params.id, 10);
    if (isNaN(id)) {
      res.status(400).json({ error: 'Invalid exercise id' });
      return;
    }

    const body = exerciseUpdateSchema.parse(req.body);
    const existing = await prisma.exercise.findUnique({ where: { id } });
    if (!existing) {
      res.status(404).json({ error: 'Exercise not found' });
      return;
    }

    if (body.wordId) {
      const word = await prisma.word.findUnique({ where: { id: body.wordId } });
      if (!word) {
        res.status(404).json({ error: 'Word not found' });
        return;
      }
    }

    const exercise = await prisma.exercise.update({
      where: { id },
      data: {
        ...(body.type !== undefined ? { type: body.type } : {}),
        ...(body.sortOrder !== undefined ? { sortOrder: body.sortOrder } : {}),
        ...(body.data !== undefined ? { data: body.data } : {}),
        ...(body.wordId !== undefined ? { wordId: body.wordId } : {}),
      },
    });
    res.json(exercise);
  } catch (err) {
    next(err);
  }
}

export async function deleteExercise(req: AuthRequest, res: Response, next: NextFunction): Promise<void> {
  try {
    const id = parseInt(req.params.id, 10);
    if (isNaN(id)) {
      res.status(400).json({ error: 'Invalid exercise id' });
      return;
    }

    const existing = await prisma.exercise.findUnique({ where: { id } });
    if (!existing) {
      res.status(404).json({ error: 'Exercise not found' });
      return;
    }

    await prisma.exercise.delete({ where: { id } });
    res.status(204).send();
  } catch (err) {
    next(err);
  }
}
