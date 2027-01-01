import mongoose from 'mongoose';
import { z } from 'zod';

const text = (label, max) =>
  z
    .string({ error: `${label} is required.` })
    .trim()
    .min(1, `${label} is required.`)
    .max(max, `${label} must be at most ${max} characters.`);

const objectId = (message) => z.string({ error: message }).refine(mongoose.isObjectIdOrHexString, message);

const email = z
  .string({ error: 'Email is required.' })
  .trim()
  .toLowerCase()
  .pipe(z.email('Enter a valid email address.'));

// bcrypt ignores everything after 72 bytes.
const newPassword = z
  .string({ error: 'Password is required.' })
  .min(6, 'The password must be at least 6 characters.')
  .refine((value) => Buffer.byteLength(value) <= 72, 'The password is too long.');

const otp = z.string({ error: 'Enter the code.' }).trim().regex(/^\d{6}$/, 'The code has 6 digits.');

const webUrl = z
  .string({ error: 'Course URL is required.' })
  .trim()
  .max(2000, 'The course URL is too long.')
  .pipe(z.url({ protocol: /^https?$/, error: 'Enter a course URL that starts with http:// or https://.' }));

export const emailOnly = z.object({ email });
export const signup = z.object({ name: text('Name', 60), email, password: newPassword });
export const login = z.object({
  email,
  password: z.string({ error: 'Password is required.' }).min(1, 'Password is required.'),
});
export const verifyEmail = z.object({ email, otp });
export const resetPassword = z.object({ email, otp, password: newPassword });

export const category = z.object({ categoryName: text('Category name', 40) });

export const course = z.object({
  courseName: text('Course name', 120),
  courseDescription: text('Course description', 1000),
  channelName: text('Channel name', 80),
  courseUrl: webUrl,
  category: objectId('Choose a category.'),
});

export const courseFilters = z.object({
  category: objectId('This category does not exist.').optional(),
  search: z.string().trim().max(100, 'The search is too long.').optional(),
});

export const rating = z.object({
  rating: z
    .number({ error: 'Choose a rating.' })
    .min(0.5, 'The lowest rating is half a star.')
    .max(5, 'The highest rating is 5 stars.')
    .multipleOf(0.5, 'Rate in half stars.'),
});

export const comment = z.object({ commentedText: text('Comment', 500) });
