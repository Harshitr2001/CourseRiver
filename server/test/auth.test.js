import assert from 'node:assert/strict';
import { test } from 'node:test';
import { PNG, api, createUser, useTestApp } from './helpers.js';
import { Otp } from '../src/models/otp.js';
import { User } from '../src/models/user.js';

const sentCodes = useTestApp();
const wrongCode = (code) => (code === '000000' ? '111111' : '000000');

const signup = (email, password = 'first-password') =>
  api.post('/api/auth/signup').field({ name: 'New User', email, password });

test('signing up, verifying and logging in', async () => {
  const email = 'new@example.com';
  const created = await signup(email).attach('image', PNG, 'me.png');
  assert.equal(created.status, 201);
  const code = sentCodes.at(-1);
  assert.ok(!JSON.stringify(created.body).includes(code), 'the code is not in the response');

  const early = await api.post('/api/auth/login').send({ email, password: 'first-password' });
  assert.equal(early.status, 403);
  assert.equal(early.body.code, 'EMAIL_NOT_VERIFIED');

  assert.equal((await api.post('/api/auth/verify-email').send({ email, otp: code })).status, 200);
  assert.equal((await api.post('/api/auth/verify-email').send({ email, otp: code })).status, 400, 'works once');

  const login = await api.post('/api/auth/login').send({ email: 'New@Example.com', password: 'first-password' });
  assert.equal(login.status, 200);
  assert.deepEqual(Object.keys(login.body.user).sort(), ['email', 'id', 'image', 'isAdmin', 'name']);
  assert.match(login.body.user.image, /^\/uploads\/.+\.png$/);

  const me = await api.get('/api/auth/me').set('Authorization', `Bearer ${login.body.token}`);
  assert.equal(me.body.user.email, email);
});

test('signup cannot make an admin or take over a verified account', async () => {
  const { user } = await createUser('Owner');
  assert.equal((await signup(user.email, 'attacker-pass')).status, 409);

  await signup('sneaky@example.com').field('isAdmin', 'true');
  assert.equal((await User.findOne({ email: 'sneaky@example.com' })).isAdmin, false);
});

test('only the hash of a code is stored', async () => {
  await signup('hash@example.com');
  const otp = await Otp.findOne({ email: 'hash@example.com' });
  assert.ok(!JSON.stringify(otp).includes(sentCodes.at(-1)));
});

test('a code stops working after five wrong tries', async () => {
  const email = 'guess@example.com';
  await signup(email);
  const code = sentCodes.at(-1);
  for (let i = 0; i < 5; i += 1) {
    const res = await api.post('/api/auth/verify-email').send({ email, otp: wrongCode(code) });
    assert.equal(res.status, 400);
  }
  assert.equal((await api.post('/api/auth/verify-email').send({ email, otp: code })).status, 400);
});

test('an expired code is refused', async () => {
  const email = 'late@example.com';
  await signup(email);
  await Otp.updateOne({ email }, { expiresAt: new Date(Date.now() - 1000) });
  const res = await api.post('/api/auth/verify-email').send({ email, otp: sentCodes.at(-1) });
  assert.equal(res.status, 400);
});

test('a second signup within a minute is refused and changes nothing', async () => {
  const email = 'again@example.com';
  assert.equal((await signup(email)).status, 201);
  const otp = sentCodes.at(-1);
  assert.equal((await signup(email, 'attacker-pass')).status, 429);

  await api.post('/api/auth/verify-email').send({ email, otp });
  assert.equal((await api.post('/api/auth/login').send({ email, password: 'attacker-pass' })).status, 401);
  assert.equal((await api.post('/api/auth/login').send({ email, password: 'first-password' })).status, 200);
});

test('resetting a password ends old sessions', async () => {
  const { user, auth } = await createUser('Reset');
  const { email } = user;

  const unknown = await api.post('/api/auth/forgot-password').send({ email: 'nobody@example.com' });
  const count = sentCodes.length;
  const known = await api.post('/api/auth/forgot-password').send({ email });
  assert.deepEqual(known.body, unknown.body, 'the answer does not reveal who has an account');
  while (sentCodes.length === count) await new Promise((resolve) => setTimeout(resolve, 5));
  const otp = sentCodes.at(-1);

  const asVerify = await api.post('/api/auth/verify-email').send({ email, otp });
  assert.equal(asVerify.status, 400, 'a reset code is not a verify code');

  const reset = await api.post('/api/auth/reset-password').send({ email, otp, password: 'new-password' });
  assert.equal(reset.status, 200);
  assert.equal((await api.get('/api/auth/me').set(auth)).status, 401);
  assert.equal((await api.post('/api/auth/login').send({ email, password: 'old-password' })).status, 401);
  assert.equal((await api.post('/api/auth/login').send({ email, password: 'new-password' })).status, 200);
});

test('repeated failed logins are blocked', async () => {
  const { user } = await createUser('Limited');
  const attempt = () => api.post('/api/auth/login').send({ email: user.email, password: 'wrong' });
  for (let i = 0; i < 10; i += 1) assert.equal((await attempt()).status, 401);
  assert.equal((await attempt()).status, 429);
});
