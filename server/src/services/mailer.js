import nodemailer from 'nodemailer';
import { env } from '../config/env.js';

const subjects = {
  'verify-email': 'Verify your CourseRiver account',
  'reset-password': 'Reset your CourseRiver password',
};

const transport = env.EMAIL_USER
  ? nodemailer.createTransport({
      service: 'Gmail',
      auth: { user: env.EMAIL_USER, pass: env.EMAIL_PASSWORD },
    })
  : null;

export async function sendOtpEmail(email, purpose, code) {
  if (!transport) {
    // env.js requires email settings in production, so this only runs locally.
    console.log(`[local email] ${subjects[purpose]} (${email}): ${code}`);
    return;
  }
  await transport.sendMail({
    from: `CourseRiver <${env.EMAIL_USER}>`,
    to: email,
    subject: subjects[purpose],
    text: `Your CourseRiver code is ${code}. It works once and expires in 5 minutes.\n\nIf you did not ask for it, ignore this email.`,
  });
}
