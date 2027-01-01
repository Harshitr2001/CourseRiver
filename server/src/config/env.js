import 'dotenv/config';
import { z } from 'zod';

const optionalText = z
  .string()
  .trim()
  .optional()
  .transform((value) => value || undefined);

const schema = z
  .object({
    NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
    PORT: z.coerce.number().int().positive().default(4201),
    MONGODB_URI: z
      .string()
      .regex(/^mongodb(\+srv)?:\/\//, 'must start with mongodb:// or mongodb+srv://'),
    JWT_SECRET: z.string().min(32, 'must be at least 32 characters'),
    JWT_EXPIRES_IN: z
      .string()
      .regex(/^\d+[smhd]$/, 'must look like 7d or 12h')
      .default('7d'),
    TRUST_PROXY: z.coerce.number().int().min(0).default(0),
    UPLOADS_DIR: z.string().trim().default('uploads'),
    EMAIL_USER: optionalText,
    EMAIL_PASSWORD: optionalText,
    CLOUDINARY_CLOUD_NAME: optionalText,
    CLOUDINARY_API_KEY: optionalText,
    CLOUDINARY_API_SECRET: optionalText,
  })
  .superRefine((values, ctx) => {
    const requireTogether = (keys) => {
      const missing = keys.filter((key) => !values[key]);
      const mustBeSet = values.NODE_ENV === 'production' || missing.length < keys.length;
      if (!mustBeSet) return;
      for (const key of missing) ctx.addIssue({ code: 'custom', path: [key], message: 'is required' });
    };
    requireTogether(['EMAIL_USER', 'EMAIL_PASSWORD']);
    requireTogether(['CLOUDINARY_CLOUD_NAME', 'CLOUDINARY_API_KEY', 'CLOUDINARY_API_SECRET']);
  });

const result = schema.safeParse(process.env);

if (!result.success) {
  const problems = result.error.issues.map(({ path, message }) => `  ${path.join('.')}: ${message}`);
  console.error(`Invalid environment settings. Check server/.env:\n${problems.join('\n')}`);
  process.exit(1);
}

export const env = {
  ...result.data,
  isProduction: result.data.NODE_ENV === 'production',
};
