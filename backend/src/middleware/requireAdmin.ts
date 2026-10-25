import { Response, NextFunction } from 'express';
import { AuthRequest } from '../types/index';
import { prisma } from '../lib/prisma';

/**
 * Gate for the /admin content routes. Runs after `requireAuth`, which has
 * already verified the JWT and set `req.userId`.
 *
 * The admin flag is read from the database on every request rather than trusted
 * from the JWT. Tokens live for 7 days, so a token minted before access was
 * revoked would otherwise keep working until it expired — this way, clearing
 * `isAdmin` locks the account out on the very next request.
 */
export async function requireAdmin(
  req: AuthRequest,
  res: Response,
  next: NextFunction
): Promise<void> {
  try {
    if (!req.userId) {
      res.status(401).json({ error: 'Not authenticated' });
      return;
    }

    const user = await prisma.user.findUnique({
      where: { id: req.userId },
      select: { isAdmin: true },
    });

    if (!user?.isAdmin) {
      // Deliberately vague: a non-admin should not learn whether the route
      // exists or which accounts hold admin rights.
      res.status(403).json({ error: 'Forbidden' });
      return;
    }

    next();
  } catch (err) {
    next(err);
  }
}
