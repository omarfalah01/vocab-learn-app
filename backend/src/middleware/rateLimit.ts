import { Request, Response, NextFunction } from 'express';

/**
 * Small in-memory rate limiter for the login route.
 *
 * A fixed admin credential is exactly the kind of target that gets brute
 * forced, so unlimited guessing is the weakest link no matter how strong the
 * password is. This caps attempts per IP + email pair, meaning one attacker
 * cannot lock out a real user by hammering their address from elsewhere.
 *
 * State lives in this process, so it resets on restart and is not shared across
 * instances. That is fine for one server; behind a load balancer or multiple
 * replicas, move this to Redis so the count is global.
 */

interface Attempt {
  count: number;
  firstAttempt: number;
  blockedUntil: number;
}

const attempts = new Map<string, Attempt>();

const WINDOW_MS = 15 * 60 * 1000; // 15 minutes
const MAX_ATTEMPTS = 8;
const BLOCK_MS = 15 * 60 * 1000;

// Drop stale entries hourly so the map cannot grow without bound.
const SWEEP_MS = 60 * 60 * 1000;
const sweeper = setInterval(() => {
  const now = Date.now();
  for (const [key, a] of attempts) {
    if (now - a.firstAttempt > WINDOW_MS && now > a.blockedUntil) attempts.delete(key);
  }
}, SWEEP_MS);
sweeper.unref?.(); // never hold the process open

function keyFor(req: Request): string {
  const email = typeof req.body?.email === 'string' ? req.body.email.toLowerCase() : '';
  return `${req.ip}|${email}`;
}

export function loginRateLimit(req: Request, res: Response, next: NextFunction): void {
  const key = keyFor(req);
  const now = Date.now();
  const record = attempts.get(key);

  if (record && now < record.blockedUntil) {
    const retryAfter = Math.ceil((record.blockedUntil - now) / 1000);
    res.setHeader('Retry-After', String(retryAfter));
    res.status(429).json({
      error: `Too many failed attempts. Try again in ${Math.ceil(retryAfter / 60)} minute(s).`,
    });
    return;
  }

  // Start a fresh window once the old one has elapsed.
  if (!record || now - record.firstAttempt > WINDOW_MS) {
    attempts.set(key, { count: 0, firstAttempt: now, blockedUntil: 0 });
  }

  // Let the route run, then count the attempt only if it failed. A correct
  // password clears the record, so normal users never accumulate a block.
  res.on('finish', () => {
    const current = attempts.get(key);
    if (!current) return;

    if (res.statusCode === 200) {
      attempts.delete(key);
      return;
    }

    if (res.statusCode === 401) {
      current.count += 1;
      if (current.count >= MAX_ATTEMPTS) {
        current.blockedUntil = Date.now() + BLOCK_MS;
      }
    }
  });

  next();
}
