import multer from 'multer';
import { HttpError } from '../utils/httpError.js';

export function notFound() {
  throw new HttpError(404, 'This address does not exist.');
}

function toHttpError(error) {
  if (error instanceof HttpError) return error;
  if (error instanceof multer.MulterError) {
    const tooLarge = error.code === 'LIMIT_FILE_SIZE';
    return new HttpError(400, tooLarge ? 'The image must be smaller than 5 MB.' : 'The image could not be read.');
  }
  // Errors from body parsing carry a 4xx status.
  if (error.status >= 400 && error.status < 500) return new HttpError(error.status, 'The request could not be read.');
  return null;
}

export function handleErrors(error, _req, res, next) {
  if (res.headersSent) return next(error);
  const known = toHttpError(error);
  if (!known) console.error(error);
  const { status, message, code } = known ?? new HttpError(500, 'Something went wrong. Please try again.');
  res.status(status).json({ error: message, ...(code && { code }) });
}
