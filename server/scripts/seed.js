import fs from 'node:fs/promises';
import path from 'node:path';
import bcrypt from 'bcryptjs';
import { connectDb, disconnectDb } from '../src/config/db.js';
import { env } from '../src/config/env.js';
import { Category } from '../src/models/category.js';
import { Comment } from '../src/models/comment.js';
import { Course } from '../src/models/course.js';
import { Otp } from '../src/models/otp.js';
import { User } from '../src/models/user.js';
import { UPLOADS_DIR } from '../src/services/images.js';
import { rateCourse } from '../src/services/ratings.js';
import { PASSWORD, categories, courses, requests, users } from './demoData.js';

const IMAGES_DIR = path.resolve(import.meta.dirname, '../seed/images');
const LOCAL_DATABASE = /^mongodb:\/\/(127\.0\.0\.1|localhost)(:\d+)?\/courseriver(_test)?(\?|$)/;

const imagePath = (file) => `/uploads/seed/${file}`;

async function seed() {
  await Promise.all([User, Category, Course, Comment, Otp].map((model) => model.deleteMany()));
  await fs.cp(IMAGES_DIR, path.join(UPLOADS_DIR, 'seed'), { recursive: true });

  const password = await bcrypt.hash(PASSWORD, 10);
  const savedUsers = await User.insertMany(users.map((user) => ({ ...user, password, verified: true })));
  const raters = savedUsers.filter(({ isAdmin }) => !isAdmin);

  const savedCategories = await Category.insertMany(
    Object.entries(categories).map(([categoryName, file]) => ({ categoryName, categoryPic: imagePath(file) })),
  );
  const categoryIds = new Map(savedCategories.map(({ categoryName, _id }) => [categoryName, _id]));
  const toDocument = ({ videoId, category, ratings: _ratings, comments: _comments, ...course }) => ({
    ...course,
    courseUrl: `https://www.youtube.com/watch?v=${videoId}`,
    coursePic: `https://i.ytimg.com/vi/${videoId}/maxresdefault.jpg`,
    category: categoryIds.get(category),
  });

  // Saved one by one, so "recently added" follows the order in demoData.js.
  for (const course of courses) {
    const { _id } = await Course.create({ ...toDocument(course), isAccepted: true });
    for (const [index, value] of course.ratings.entries()) {
      if (value) await rateCourse(_id, raters[index]._id, value);
    }
    for (const { by, text } of course.comments) {
      await Comment.create({ commentedText: text, commentedBy: by, commentedCourse: _id });
    }
  }
  for (const request of requests) await Course.create(toDocument(request));
}

if (env.isProduction || !LOCAL_DATABASE.test(env.MONGODB_URI)) {
  console.error('The seed deletes all data, so it only runs on a local "courseriver" database outside production.');
  process.exit(1);
}

await connectDb();
await seed();
await disconnectDb();

console.log('Demo data saved.');
console.log(`Logins (password ${PASSWORD}):`);
for (const { email, isAdmin } of users) console.log(`  ${email}${isAdmin ? '  (admin)' : ''}`);
