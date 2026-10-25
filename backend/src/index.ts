import 'dotenv/config';
import express from 'express';
import cors from 'cors';
import path from 'path';
import authRouter from './routes/auth';
import levelsRouter from './routes/levels';
import sectionsRouter from './routes/sections';
import reviewRouter from './routes/review';
import progressRouter from './routes/progress';
import adminRouter from './routes/admin';
import { errorHandler } from './middleware/errorHandler';

// A weak or missing JWT_SECRET makes every auth check above worthless: anyone
// who guesses it can mint a token claiming to be the admin. Fail loudly at
// startup rather than serving traffic with a forgeable secret.
const JWT_SECRET = process.env.JWT_SECRET;
if (!JWT_SECRET || JWT_SECRET.length < 32 || JWT_SECRET === 'change-me-to-a-long-random-string') {
  console.error(
    '\nFATAL: JWT_SECRET must be set to a unique random string of at least 32 characters.\n' +
      'Generate one with:\n' +
      '  node -e "console.log(require(\'crypto\').randomBytes(48).toString(\'hex\'))"\n'
  );
  process.exit(1);
}

const app = express();
const PORT = parseInt(process.env.PORT ?? '3000', 10);

// Railway and most hosts put a reverse proxy in front of the app. Without this,
// every request looks like it comes from the proxy and the login rate limiter
// would count all users as one IP. Trust exactly one hop, not a blanket `true`,
// so a client cannot forge X-Forwarded-For to dodge the limit.
app.set('trust proxy', 1);

// Serve local test videos (and other media) at GET /media/<filename>
// Default folder: backend/media — override with MEDIA_DIR in .env
const mediaDir = process.env.MEDIA_DIR ?? path.join(__dirname, '..', 'media');
app.use('/media', express.static(mediaDir));

app.use(cors());
app.use(express.json());

app.use('/auth', authRouter);
app.use('/sections', sectionsRouter);
app.use('/levels', levelsRouter);
app.use('/review', reviewRouter);
app.use('/progress', progressRouter);
app.use('/admin', adminRouter);

app.get('/health', (_req, res) => res.json({ status: 'ok' }));

app.use(errorHandler);

app.listen(PORT, '0.0.0.0', () => {
  console.log(`API listening on port ${PORT}`);
});

export default app;
