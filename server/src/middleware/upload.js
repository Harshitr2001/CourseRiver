import multer from 'multer';
import { HttpError } from '../utils/httpError.js';

/** Reads one optional file from the "image" field into memory. */
export const readImage = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 5 * 1024 * 1024, files: 1 },
}).single('image');

export function requireImage(req, _res, next) {
  if (!req.file) throw new HttpError(400, 'Please add an image.');
  next();
}
