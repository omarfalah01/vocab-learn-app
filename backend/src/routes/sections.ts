import { Router } from 'express';
import { getSections } from '../controllers/sectionsController';
import { requireAuth } from '../middleware/auth';

const router = Router();

router.get('/', requireAuth, getSections);

export default router;
