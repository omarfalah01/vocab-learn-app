import { Router } from 'express';
import { getLevels, getLevelWords, getLevelExercises, completeLevel } from '../controllers/levelsController';
import { requireAuth } from '../middleware/auth';

const router = Router();

router.get('/', requireAuth, getLevels);
router.post('/:id/complete', requireAuth, completeLevel);
router.get('/:id/words', requireAuth, getLevelWords);
router.get('/:id/exercises', requireAuth, getLevelExercises);

export default router;
