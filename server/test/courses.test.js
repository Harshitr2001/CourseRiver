import assert from 'node:assert/strict';
import { test } from 'node:test';
import { PNG, api, createCategory, createCourse, createUser, useTestApp } from './helpers.js';
import { Comment } from '../src/models/comment.js';
import { Course } from '../src/models/course.js';

let admin;
let asha;
let rohan;
let category;

useTestApp(async () => {
  [admin, asha, rohan, category] = await Promise.all([
    createUser('Admin', { isAdmin: true }),
    createUser('Asha'),
    createUser('Rohan'),
    createCategory('Node.js'),
  ]);
});

const form = (overrides) => ({
  courseName: 'Express Guide',
  courseDescription: 'Routing and middleware',
  channelName: 'Test Channel',
  courseUrl: 'https://example.com/express',
  category: category.id,
  ...overrides,
});

test('admin routes refuse visitors and normal users', async () => {
  const course = await createCourse(category);
  const routes = [
    ['get', '/api/courses/requests'],
    ['post', '/api/courses'],
    ['put', `/api/courses/${course.id}/accept`],
    ['delete', `/api/courses/${course.id}`],
    ['post', '/api/categories'],
  ];
  for (const [method, path] of routes) {
    assert.equal((await api[method](path)).status, 401, `${method} ${path} as visitor`);
    assert.equal((await api[method](path).set(asha.auth)).status, 403, `${method} ${path} as user`);
  }
  assert.ok(await Course.exists({ _id: course._id }));
});

test('a requested course stays hidden until an admin accepts it', async () => {
  const sent = await api
    .post('/api/courses/requests')
    .set(asha.auth)
    .field(form({ courseName: 'Hidden Course', isAccepted: 'true', averageRating: '5' }))
    .attach('image', PNG, 'cover.png');
  assert.equal(sent.status, 201);
  const { id, isAccepted, averageRating } = sent.body.data;
  assert.equal(isAccepted, false);
  assert.equal(averageRating, 0);

  const search = () => api.get('/api/courses').query({ search: 'hidden' });
  assert.equal((await search()).body.data.length, 0);
  assert.equal((await api.get(`/api/courses/${id}`).set(asha.auth)).status, 404);
  assert.equal((await api.put(`/api/courses/${id}/rating`).set(asha.auth).send({ rating: 5 })).status, 404);

  const requests = await api.get('/api/courses/requests').set(admin.auth);
  assert.deepEqual(requests.body.data.map((course) => course.id), [id]);

  assert.equal((await api.put(`/api/courses/${id}/accept`).set(admin.auth)).status, 200);
  assert.equal((await search()).body.data.length, 1);
});

test('the average comes from one rating for each user', async () => {
  const course = await createCourse(category);
  const url = `/api/courses/${course.id}/rating`;
  const rate = (who, rating) => api.put(url).set(who.auth).send({ rating });

  assert.equal((await api.put(url).send({ rating: 5 })).status, 401);
  for (const bad of [0, 5.5, 4.2, '5', null]) assert.equal((await rate(asha, bad)).status, 400);

  await Promise.all([rate(asha, 5), rate(rohan, 2)]);
  const changed = await rate(asha, 4);
  assert.equal(changed.body.data.averageRating, 3);
  assert.equal(changed.body.data.ratingsCount, 2);
  assert.equal(changed.body.data.myRating, 4);
  assert.ok(!JSON.stringify(changed.body).includes(rohan.user.id), 'other raters are not shown');

  const mine = await api.get('/api/courses/rated').set(rohan.auth);
  assert.deepEqual(mine.body.data.map(({ id, myRating }) => [id, myRating]), [[course.id, 2]]);

  await api.delete(url).set(asha.auth);
  const cleared = await api.delete(url).set(rohan.auth);
  assert.equal(cleared.body.data.averageRating, 0);
  assert.equal(cleared.body.data.ratingsCount, 0);
});

test('home sections rank courses by real ratings', async () => {
  await Course.deleteMany();
  const old = new Date(Date.now() - 60 * 24 * 60 * 60_000);
  const rating = (who, value, ratedAt = new Date()) => ({ ratedBy: who.user._id, value, ratedAt });
  const rated = (courseName, ratings, averageRating) =>
    createCourse(category, { courseName, ratings, averageRating, ratingsCount: ratings.length });
  await rated('Best', [rating(asha, 5, old), rating(rohan, 5, old)], 5);
  await rated('Busy', [rating(asha, 3), rating(rohan, 3)], 3);
  await createCourse(category, { courseName: 'Unrated' });

  const names = async (section) => (await api.get(`/api/courses/${section}`)).body.data.map((c) => c.courseName);
  assert.deepEqual(await names('recent'), ['Unrated', 'Busy', 'Best']);
  assert.deepEqual(await names('highest-rated'), ['Best', 'Busy']);
  assert.deepEqual(await names('trending'), ['Busy']);
});

test('search treats special characters as plain text', async () => {
  await createCourse(category, { courseName: 'C++ (Advanced)' });
  const search = async (text) => (await api.get('/api/courses').query({ search: text })).body.data.length;
  assert.equal(await search('c++ ('), 1);
  assert.equal(await search('.*'), 0);
});

test('course forms reject unsafe links, missing categories and fake images', async () => {
  const add = (fields, file = PNG) =>
    api.post('/api/courses').set(admin.auth).field(form(fields)).attach('image', file, 'cover.png');
  assert.equal((await add({ courseUrl: 'javascript:alert(1)' })).status, 400);
  assert.equal((await add({ category: '64b000000000000000000000' })).status, 400);
  assert.equal((await add({}, Buffer.from('<svg onload="alert(1)"/>'))).status, 400);
  assert.equal((await add({})).status, 201);
});

test('comments use the name of the signed-in user and go with the course', async () => {
  const course = await createCourse(category);
  const url = `/api/courses/${course.id}`;
  assert.equal((await api.post(`${url}/comments`).send({ commentedText: 'Hi' })).status, 401);
  assert.equal((await api.post(`${url}/comments`).set(asha.auth).send({ commentedText: '  ' })).status, 400);

  await api.post(`${url}/comments`).set(asha.auth).send({ commentedText: 'Helpful', commentedBy: 'Admin' });
  const { comments } = (await api.get(url)).body.data;
  assert.deepEqual(comments.map((c) => [c.commentedBy, c.commentedText]), [['Asha', 'Helpful']]);

  assert.equal((await api.delete(url).set(admin.auth)).status, 204);
  assert.equal(await Comment.countDocuments({ commentedCourse: course._id }), 0);
  assert.equal((await api.get(url)).status, 404);
  assert.equal((await api.get('/api/courses/not-an-id')).status, 404);
});
