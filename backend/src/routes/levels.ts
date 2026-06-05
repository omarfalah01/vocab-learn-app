import { Router } from 'express';
import { getLevels, getLevelWords } from '../controllers/levelsController';
import { requireAuth } from '../middleware/auth';

const router = Router();

router.get('/', requireAuth, getLevels);
router.get('/:id/words', requireAuth, getLevelWords);

export default router;
