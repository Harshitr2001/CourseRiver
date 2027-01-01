import { ipKeyGenerator, rateLimit } from 'express-rate-limit';

const WINDOW_MS = 15 * 60_000;
const message = { error: 'Too many attempts. Please try again in 15 minutes.' };
const emailOf = (req) => String(req.body?.email ?? '').trim().toLowerCase();

const limit = (options) =>
  rateLimit({ windowMs: WINDOW_MS, standardHeaders: 'draft-8', legacyHeaders: false, message, ...options });

/** Created for each app, so the counters are not shared between tests. */
export const createRateLimits = () => ({
  allAuth: limit({ limit: 100 }),
  failedLogins: limit({
    limit: 10,
    skipSuccessfulRequests: true,
    keyGenerator: (req) => `${ipKeyGenerator(req.ip)}|${emailOf(req)}`,
  }),
  // Counted by email alone, so guessing a code from many addresses does not help.
  failedCodes: limit({ limit: 15, skipSuccessfulRequests: true, keyGenerator: emailOf }),
});
