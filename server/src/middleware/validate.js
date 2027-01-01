import { HttpError } from '../utils/httpError.js';

/** Checks req[source] against a schema and keeps the parsed result in req.valid. */
export const validate =
  (schema, source = 'body') =>
  (req, _res, next) => {
    const result = schema.safeParse(req[source] ?? {});
    if (!result.success) throw new HttpError(400, result.error.issues[0].message);
    req.valid = result.data;
    next();
  };
