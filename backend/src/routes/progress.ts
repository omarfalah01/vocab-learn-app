import { Router } from 'express';
import { recordProgress } from '../controllers/progressController';
import { requireAuth } from '../middleware/auth';

const router = Router();

router.post('/', requireAuth, recordProgress);

export default router;
