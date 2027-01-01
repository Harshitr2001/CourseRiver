import { User } from '../models/user.js';
import { readToken } from '../services/tokens.js';
import { HttpError } from '../utils/httpError.js';

/** Sets req.user when a valid token is sent. Routes open to visitors use only this. */
export async function loadUser(req, _res, next) {
  const [scheme, token] = (req.get('authorization') ?? '').split(' ');
  const payload = scheme === 'Bearer' && token ? readToken(token) : null;
  if (payload) {
    req.user = await User.findOne({ _id: payload.sub, tokenVersion: payload.version, verified: true });
  }
  next();
}

export function requireUser(req, _res, next) {
  if (!req.user) throw new HttpError(401, 'Please log in to continue.');
  next();
}

export function requireAdmin(req, _res, next) {
  if (!req.user) throw new HttpError(401, 'Please log in to continue.');
  if (!req.user.isAdmin) throw new HttpError(403, 'Only admins can do this.');
  next();
}
