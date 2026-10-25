import { Request, Response, NextFunction } from 'express';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { z } from 'zod';
import { prisma } from '../lib/prisma';

const registerSchema = z.object({
  name: z.string().min(1).max(100),
  email: z.string().email(),
  password: z.string().min(6),
});

const loginSchema = z.object({
  email: z.string().email(),
  password: z.string().min(1),
});

function signToken(userId: number, email: string): string {
  return jwt.sign(
    { userId, email },
    process.env.JWT_SECRET!,
    { expiresIn: process.env.JWT_EXPIRES_IN ?? '7d' } as jwt.SignOptions
  );
}

export async function register(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const { name, email, password } = registerSchema.parse(req.body);

    const existing = await prisma.user.findUnique({ where: { email } });
    if (existing) {
      res.status(409).json({ error: 'Email already in use' });
      return;
    }

    const passwordHash = await bcrypt.hash(password, 12);
    const firstLevel = await prisma.level.findFirst({
      orderBy: [{ section: { sortOrder: 'asc' } }, { sortOrder: 'asc' }],
    });

    const user = await prisma.user.create({
      data: { name, email, passwordHash, isAdmin: false, currentLevelId: firstLevel?.id },
      select: { id: true, name: true, email: true, isAdmin: true, xp: true, streak: true, currentLevelId: true },
    });

    res.status(201).json({ token: signToken(user.id, user.email), user });
  } catch (err) {
    next(err);
  }
}

export async function login(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const { email, password } = loginSchema.parse(req.body);

    const user = await prisma.user.findUnique({ where: { email } });
    if (!user) {
      res.status(401).json({ error: 'Invalid credentials' });
      return;
    }

    const valid = await bcrypt.compare(password, user.passwordHash);
    if (!valid) {
      res.status(401).json({ error: 'Invalid credentials' });
      return;
    }

    const { passwordHash: _, ...safeUser } = user;
    res.json({ token: signToken(user.id, user.email), user: safeUser });
  } catch (err) {
    next(err);
  }
}

export async function me(req: Request & { userId?: number }, res: Response, next: NextFunction): Promise<void> {
  try {
    const user = await prisma.user.findUniqueOrThrow({
      where: { id: req.userId! },
      select: {
        id: true, name: true, email: true, isAdmin: true, xp: true, streak: true,
        currentLevelId: true, lastActiveDate: true, createdAt: true,
        currentLevel: { select: { code: true, name: true } },
      },
    });
    res.json(user);
  } catch (err) {
    next(err);
  }
}
