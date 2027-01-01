import { Router } from 'express';
import * as auth from '../controllers/auth.js';
import { requireUser } from '../middleware/auth.js';
import { createRateLimits } from '../middleware/rateLimits.js';
import { readImage } from '../middleware/upload.js';
import { validate } from '../middleware/validate.js';
import * as schemas from './schemas.js';

export function createAuthRouter() {
  const router = Router();
  const limits = createRateLimits();

  router.get('/me', requireUser, auth.me);

  router.use(limits.allAuth);
  router.post('/signup', readImage, validate(schemas.signup), auth.signup);
  router.post('/login', limits.failedLogins, validate(schemas.login), auth.login);
  router.post('/resend-code', validate(schemas.emailOnly), auth.resendCode);
  router.post('/verify-email', limits.failedCodes, validate(schemas.verifyEmail), auth.verifyEmail);
  router.post('/forgot-password', validate(schemas.emailOnly), auth.forgotPassword);
  router.post('/reset-password', limits.failedCodes, validate(schemas.resetPassword), auth.resetPassword);

  return router;
}
