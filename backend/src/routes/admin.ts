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
import { requireAdmin } from '../middleware/requireAdmin';

const router = Router();

// Every route below is admin-only: requireAuth proves who you are,
// requireAdmin proves you are allowed in. Applied router-wide so a new route
// added later cannot accidentally ship unguarded.
router.use(requireAuth, requireAdmin);

router.post('/sections', createSection);
router.post('/levels', createLevel);
router.post('/words', createWord);
router.post('/exercises', createExercise);
router.put('/exercises/:id', updateExercise);
router.delete('/exercises/:id', deleteExercise);

export default router;
