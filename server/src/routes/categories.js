import { Router } from 'express';
import { addCategory, listCategories } from '../controllers/categories.js';
import { requireAdmin } from '../middleware/auth.js';
import { readImage, requireImage } from '../middleware/upload.js';
import { validate } from '../middleware/validate.js';
import * as schemas from './schemas.js';

export const categoriesRouter = Router();

categoriesRouter.get('/', listCategories);
categoriesRouter.post('/', requireAdmin, readImage, requireImage, validate(schemas.category), addCategory);
