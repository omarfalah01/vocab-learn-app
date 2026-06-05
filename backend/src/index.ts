import 'dotenv/config';
import express from 'express';
import cors from 'cors';
import authRouter from './routes/auth';
import levelsRouter from './routes/levels';
import reviewRouter from './routes/review';
import progressRouter from './routes/progress';
import { errorHandler } from './middleware/errorHandler';

const app = express();
const PORT = parseInt(process.env.PORT ?? '3000', 10);

app.use(cors());
app.use(express.json());

app.use('/auth', authRouter);
app.use('/levels', levelsRouter);
app.use('/review', reviewRouter);
app.use('/progress', progressRouter);

app.get('/health', (_req, res) => res.json({ status: 'ok' }));

app.use(errorHandler);

app.listen(PORT, '0.0.0.0', () => {
  console.log(`API listening on port ${PORT}`);
});

export default app;
