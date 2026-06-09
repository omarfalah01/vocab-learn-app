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

const app = express();
const PORT = parseInt(process.env.PORT ?? '3000', 10);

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
