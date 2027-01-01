import fs from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { after, before, mock } from 'node:test';

const uploadsDir = await fs.mkdtemp(path.join(os.tmpdir(), 'courseriver-test-'));

// Set before the app is imported. These win over values in .env.
Object.assign(process.env, {
  NODE_ENV: 'test',
  MONGODB_URI: process.env.TEST_MONGODB_URI ?? 'mongodb://127.0.0.1:27017/courseriver_test',
  JWT_SECRET: 'a-secret-that-is-only-used-by-the-tests',
  UPLOADS_DIR: uploadsDir,
  EMAIL_USER: '',
  EMAIL_PASSWORD: '',
  CLOUDINARY_CLOUD_NAME: '',
  CLOUDINARY_API_KEY: '',
  CLOUDINARY_API_SECRET: '',
});

const { default: bcrypt } = await import('bcryptjs');
const { default: mongoose } = await import('mongoose');
const { default: supertest } = await import('supertest');
const { createApp } = await import('../src/app.js');
const { connectDb, disconnectDb } = await import('../src/config/db.js');
const { Category } = await import('../src/models/category.js');
const { Course } = await import('../src/models/course.js');
const { User } = await import('../src/models/user.js');
const { createToken } = await import('../src/services/tokens.js');

export const PNG = Buffer.from(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
  'base64',
);

export const api = supertest(createApp());

/** Prepares an empty test database and returns the codes "emailed" during the tests. */
export function useTestApp(prepare) {
  const sentCodes = [];
  before(async () => {
    await connectDb();
    if (!mongoose.connection.name.endsWith('_test')) throw new Error('Tests need a database ending in _test');
    await Promise.all(Object.values(mongoose.models).map((model) => model.deleteMany()));
    mock.method(console, 'log', (line) => sentCodes.push(/: (\d{6})$/.exec(line)?.[1]));
    await prepare?.();
  });
  after(async () => {
    mock.restoreAll();
    await mongoose.connection.dropDatabase();
    await disconnectDb();
    await fs.rm(uploadsDir, { recursive: true, force: true });
  });
  return sentCodes;
}

export async function createUser(name, { isAdmin = false } = {}) {
  const user = await User.create({
    name,
    email: `${name.toLowerCase()}@example.com`,
    password: await bcrypt.hash('old-password', 4),
    verified: true,
    isAdmin,
  });
  return { user, auth: { Authorization: `Bearer ${createToken(user)}` } };
}

export const createCategory = (categoryName) => Category.create({ categoryName, categoryPic: '/uploads/test.png' });

export const createCourse = (category, fields = {}) =>
  Course.create({
    courseName: 'Node Basics',
    courseDescription: 'A first look at Node.js',
    coursePic: '/uploads/test.png',
    channelName: 'Test Channel',
    courseUrl: 'https://example.com/node',
    category: category._id,
    isAccepted: true,
    ...fields,
  });
