import { Router } from 'express';
import {
  createSection,
  createLevel,
  createWord,
  createExercise,
  updateExercise,
  deleteExercise,
} from '../controllers/adminController';
import { requireAuth } from '../middleware/auth';

const router = Router();

router.post('/sections', requireAuth, createSection);
router.post('/levels', requireAuth, createLevel);
router.post('/words', requireAuth, createWord);
router.post('/exercises', requireAuth, createExercise);
router.put('/exercises/:id', requireAuth, updateExercise);
router.delete('/exercises/:id', requireAuth, deleteExercise);

export default router;
