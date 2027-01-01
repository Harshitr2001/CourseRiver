import express from 'express';
import helmet from 'helmet';
import { env } from './config/env.js';
import { loadUser } from './middleware/auth.js';
import { handleErrors, notFound } from './middleware/errors.js';
import { createAuthRouter } from './routes/auth.js';
import { categoriesRouter } from './routes/categories.js';
import { coursesRouter } from './routes/courses.js';
import { UPLOADS_DIR } from './services/images.js';

export function createApp() {
  const app = express();
  app.set('trust proxy', env.TRUST_PROXY);
  app.use(helmet());
  app.use('/uploads', express.static(UPLOADS_DIR, { index: false, maxAge: '1d' }));

  app.get('/api/health', (_req, res) => res.json({ status: 'ok' }));

  app.use('/api', express.json({ limit: '50kb' }), loadUser);
  app.use('/api/auth', createAuthRouter());
  app.use('/api/categories', categoriesRouter);
  app.use('/api/courses', coursesRouter);

  app.use(notFound);
  app.use(handleErrors);
  return app;
}
