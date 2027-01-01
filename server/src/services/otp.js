import crypto from 'node:crypto';
import { env } from '../config/env.js';
import { Otp } from '../models/otp.js';
import { HttpError } from '../utils/httpError.js';
import { isDuplicateKeyError } from '../utils/duplicateKey.js';

const LIFETIME_MS = 5 * 60_000;
const RESEND_WAIT_MS = 60_000;
const MAX_ATTEMPTS = 5;

const hashCode = (email, purpose, code) =>
  crypto.createHmac('sha256', env.JWT_SECRET).update(`${purpose}:${email}:${code}`).digest('hex');

/** Creates a six-digit code. Only its hash is stored. */
export async function createOtp(email, purpose) {
  const code = crypto.randomInt(0, 1_000_000).toString().padStart(6, '0');
  const now = Date.now();
  try {
    // A code sent less than a minute ago does not match, so the upsert hits the unique index.
    await Otp.updateOne(
      { email, purpose, sentAt: { $lte: new Date(now - RESEND_WAIT_MS) } },
      {
        codeHash: hashCode(email, purpose, code),
        attempts: 0,
        sentAt: new Date(now),
        expiresAt: new Date(now + LIFETIME_MS),
      },
      { upsert: true },
    );
  } catch (error) {
    if (!isDuplicateKeyError(error)) throw error;
    throw new HttpError(429, 'A code was just sent. Wait a minute before asking for another.');
  }
  return code;
}

/** Uses up a code, or throws when it is wrong, expired or tried too often. */
export async function consumeOtp(email, purpose, code) {
  const invalid = new HttpError(400, 'This code is wrong or has expired.');

  const otp = await Otp.findOneAndUpdate(
    { email, purpose, expiresAt: { $gt: new Date() }, attempts: { $lt: MAX_ATTEMPTS } },
    { $inc: { attempts: 1 } },
  );
  if (!otp) throw invalid;

  const expected = Buffer.from(otp.codeHash, 'hex');
  const actual = Buffer.from(hashCode(email, purpose, code), 'hex');
  if (!crypto.timingSafeEqual(expected, actual)) throw invalid;

  const { deletedCount } = await Otp.deleteOne({ _id: otp._id, codeHash: otp.codeHash });
  if (deletedCount !== 1) throw invalid;
}

export const discardOtp = (email, purpose) => Otp.deleteOne({ email, purpose });
