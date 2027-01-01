import bcrypt from 'bcryptjs';
import { User } from '../models/user.js';
import { saveImage } from '../services/images.js';
import { sendOtpEmail } from '../services/mailer.js';
import { consumeOtp, createOtp, discardOtp } from '../services/otp.js';
import { createToken } from '../services/tokens.js';
import { HttpError } from '../utils/httpError.js';
import { isDuplicateKeyError } from '../utils/duplicateKey.js';

const HASH_ROUNDS = 10;
// Compared against when the email is unknown, so both cases take the same time.
const UNKNOWN_USER_HASH = bcrypt.hashSync('no such user', HASH_ROUNDS);

const toUser = ({ id, name, email, image, isAdmin }) => ({ id, name, email, image: image ?? null, isAdmin });

async function deliverCode(email, purpose, code) {
  try {
    await sendOtpEmail(email, purpose, code);
  } catch (error) {
    console.error(`Could not send the ${purpose} email: ${error.message}`);
    await discardOtp(email, purpose);
    throw new HttpError(502, 'The email could not be sent. Please try again.');
  }
}

/** Sends a code without telling the caller whether the account exists. */
async function sendCodeQuietly(email, purpose) {
  try {
    await deliverCode(email, purpose, await createOtp(email, purpose));
  } catch (error) {
    if (!(error instanceof HttpError)) console.error(error);
  }
}

export async function signup(req, res) {
  const { name, email, password } = req.valid;
  const taken = new HttpError(409, 'An account with this email already exists.');
  if (await User.exists({ email, verified: true })) throw taken;

  const image = req.file ? await saveImage(req.file) : undefined;
  // Created before the details are saved: while an earlier code is fresh this throws,
  // so nobody can swap the password under a code that is already in the owner's inbox.
  const code = await createOtp(email, 'verify-email');
  const passwordHash = await bcrypt.hash(password, HASH_ROUNDS);
  try {
    // Signing up again before verifying replaces the earlier, unproven details.
    await User.updateOne(
      { email, verified: { $ne: true } },
      { name, password: passwordHash, ...(image && { image }) },
      { upsert: true },
    );
  } catch (error) {
    throw isDuplicateKeyError(error) ? taken : error;
  }
  await deliverCode(email, 'verify-email', code);
  res.status(201).json({ message: 'We sent a code to your email.' });
}

export async function resendCode(req, res) {
  const { email } = req.valid;
  if (await User.exists({ email, verified: false })) sendCodeQuietly(email, 'verify-email');
  res.json({ message: 'If this account needs verifying, a code is on its way.' });
}

export async function verifyEmail(req, res) {
  const { email, otp } = req.valid;
  await consumeOtp(email, 'verify-email', otp);
  await User.updateOne({ email }, { verified: true });
  res.json({ message: 'Your account is verified. You can log in now.' });
}

export async function login(req, res) {
  const { email, password } = req.valid;
  const user = await User.findOne({ email }).select('+password');
  const matches = await bcrypt.compare(password, user?.password ?? UNKNOWN_USER_HASH);
  if (!user || !matches) throw new HttpError(401, 'Wrong email or password.');
  if (!user.verified) throw new HttpError(403, 'Please verify your email first.', 'EMAIL_NOT_VERIFIED');
  res.json({ token: createToken(user), user: toUser(user) });
}

export async function forgotPassword(req, res) {
  const { email } = req.valid;
  if (await User.exists({ email })) sendCodeQuietly(email, 'reset-password');
  res.json({ message: 'If this email has an account, a code is on its way.' });
}

export async function resetPassword(req, res) {
  const { email, otp, password } = req.valid;
  await consumeOtp(email, 'reset-password', otp);
  // The code also proves that the user owns the email address.
  await User.updateOne(
    { email },
    { password: await bcrypt.hash(password, HASH_ROUNDS), verified: true, $inc: { tokenVersion: 1 } },
  );
  res.json({ message: 'Your password is changed. You can log in now.' });
}

export function me(req, res) {
  res.json({ user: toUser(req.user) });
}
