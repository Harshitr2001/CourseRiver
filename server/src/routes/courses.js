import { Router } from 'express';
import mongoose from 'mongoose';
import * as courses from '../controllers/courses.js';
import { requireAdmin, requireUser } from '../middleware/auth.js';
import { readImage, requireImage } from '../middleware/upload.js';
import { validate } from '../middleware/validate.js';
import { HttpError } from '../utils/httpError.js';
import * as schemas from './schemas.js';

export const coursesRouter = Router();

coursesRouter.param('id', (_req, _res, next, id) => {
  if (!mongoose.isObjectIdOrHexString(id)) throw new HttpError(404, 'This course was not found.');
  next();
});

const courseForm = [readImage, requireImage, validate(schemas.course)];

coursesRouter.get('/', validate(schemas.courseFilters, 'query'), courses.listCourses);
coursesRouter.get('/recent', courses.listRecent);
coursesRouter.get('/highest-rated', courses.listHighestRated);
coursesRouter.get('/trending', courses.listTrending);
coursesRouter.get('/rated', requireUser, courses.listRatedByMe);

coursesRouter.get('/requests', requireAdmin, courses.listRequests);
coursesRouter.post('/requests', requireUser, courseForm, courses.requestCourse);
coursesRouter.post('/', requireAdmin, courseForm, courses.addCourse);

coursesRouter.get('/:id', courses.getCourse);
coursesRouter.delete('/:id', requireAdmin, courses.deleteCourse);
coursesRouter.put('/:id/accept', requireAdmin, courses.acceptCourse);
coursesRouter.put('/:id/rating', requireUser, validate(schemas.rating), courses.setRating);
coursesRouter.delete('/:id/rating', requireUser, courses.clearRating);
coursesRouter.post('/:id/comments', requireUser, validate(schemas.comment), courses.addComment);
