import jwt from 'jsonwebtoken';
import { env } from '../config/env.js';

export const createToken = (user) =>
  jwt.sign({ version: user.tokenVersion }, env.JWT_SECRET, {
    subject: user.id,
    expiresIn: env.JWT_EXPIRES_IN,
  });

/** Returns the token's payload, or null when it is invalid or expired. */
export function readToken(token) {
  try {
    return jwt.verify(token, env.JWT_SECRET, { algorithms: ['HS256'] });
  } catch {
    return null;
  }
}
