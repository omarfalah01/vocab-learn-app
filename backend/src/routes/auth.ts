import { Router } from 'express';
import { register, login, me } from '../controllers/authController';
import { requireAuth } from '../middleware/auth';
import { loginRateLimit } from '../middleware/rateLimit';

const router = Router();

router.post('/register', register);
router.post('/login', loginRateLimit, login);
router.get('/me', requireAuth, me);

export default router;
