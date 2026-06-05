import { Router } from 'express';
import { getDueReviews } from '../controllers/reviewController';
import { requireAuth } from '../middleware/auth';

const router = Router();

router.get('/due', requireAuth, getDueReviews);

export default router;
