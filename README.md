# CourseRiver

A Flutter app that helps people who are new to a tech stack choose a course. Users who have taken a
course rate it and leave comments, so the next person can see which one is worth their time.

![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.12-0175C2?logo=dart&logoColor=white)
![Node.js](https://img.shields.io/badge/Node.js-20+-5FA04E?logo=nodedotjs&logoColor=white)
![Express](https://img.shields.io/badge/Express-5-000000?logo=express&logoColor=white)
![MongoDB](https://img.shields.io/badge/MongoDB-Mongoose_9-47A248?logo=mongodb&logoColor=white)

The [demo video of the first version](https://www.youtube.com/watch?v=ItlXZoG2WlI) is currently not available on YouTube.

## Features

- Browse courses by tech stack, or see the newest, highest rated and trending ones
- Search by course or channel name
- Open a course, read its comments and go to the course itself
- Sign up with a picture, verify your email with a code, and reset a forgotten password
- Rate a course in half stars, change or remove your rating, and see every course you have rated
- Request a course that is missing from the app
- In-app admin panel: accept or reject requests, add courses and delete them

## Screenshots

| Home | Course | Search | Rated by you |
| --- | --- | --- | --- |
| <img src="screenshots/home.png" alt="Home screen with course lists" width="200"> | <img src="screenshots/course.png" alt="Course page with a rating card" width="200"> | <img src="screenshots/search.png" alt="Search results" width="200"> | <img src="screenshots/rated.png" alt="Courses the user has rated" width="200"> |

| Sign up | Admin menu | Current courses | Requests |
| --- | --- | --- | --- |
| <img src="screenshots/signup.png" alt="Sign-up form" width="200"> | <img src="screenshots/menu.png" alt="Side menu for an admin" width="200"> | <img src="screenshots/admin-courses.png" alt="Admin list of current courses" width="200"> | <img src="screenshots/admin-requests.png" alt="Admin list of course requests" width="200"> |

The courses are real free guides. The ratings, comments and people are demo data.

## Tech stack

**App:** Flutter, Provider for state, `http` for requests.
**Server:** Node.js, Express 5, MongoDB with Mongoose, Zod for validation, JSON Web Tokens for logins,
Nodemailer for codes, and Cloudinary for images when its keys are set.

## Run it locally

You need Node.js 20.19 or newer, MongoDB running on port 27017, Flutter 3.44 or newer, and an iOS
simulator, Android emulator or phone. No external account is needed.

**1. Get the code**

```bash
git clone https://github.com/Harshitr2001/CourseRiver.git
cd CourseRiver
```

**2. Start the server**

```bash
cd server
npm install
cp .env.example .env
node -e "console.log(require('crypto').randomBytes(48).toString('hex'))"   # paste as JWT_SECRET in .env
npm run seed
npm start
```

The server runs on http://localhost:4201. Open http://localhost:4201/api/health to check it.
`npm run seed` replaces everything in the local `courseriver` database with demo data.

**3. Start the app**, in a second terminal

```bash
cd CourseRiver/frontend
flutter pub get
flutter run
```

The app finds the local server by itself on the iOS simulator and the Android emulator. On a real
phone, use your computer's address on the network:

```bash
flutter run --dart-define=BASE_URL=http://192.168.1.20:4201
```

**4. Log in** with one of the demo accounts. The password for each is `demo-pass-123`.

| Email | Role |
| --- | --- |
| `asha@courseriver.local` | User with ratings |
| `rohan@courseriver.local` | User with ratings |
| `meera@courseriver.local` | User with ratings |
| `admin@courseriver.local` | Admin, sees the admin panel in the side menu |

If you sign up or reset a password, the 6-digit code is printed in the server's terminal.

## Environment variables

These go in `server/.env`. The server stops at startup with a clear message when one is missing or wrong.

| Name | Needed | Purpose |
| --- | --- | --- |
| `MONGODB_URI` | Always | Database address |
| `JWT_SECRET` | Always | Signs logins and codes. At least 32 characters |
| `JWT_EXPIRES_IN` | Optional | How long a login lasts. Default `7d` |
| `NODE_ENV` | Production | Set to `production` on a live server |
| `PORT` | Optional | Default `4201` |
| `TRUST_PROXY` | Behind a proxy | Number of proxies in front of the server. Default `0` |
| `EMAIL_USER`, `EMAIL_PASSWORD` | Production | Gmail address and app password. Empty prints codes in the terminal |
| `UPLOADS_DIR` | Optional | Local image folder. Default `uploads` |
| `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET` | Production | Image storage. Empty uses the local folder |

The app has one setting, `BASE_URL`, passed with `--dart-define`. Release builds need it.

## Project layout

```text
frontend/
  lib/
    models/       courses, categories and users
    services/     the API client and the saved login
    providers/    session and course state
    screens/      one file for each page, with auth/ and admin/
    widgets/      shared cards, forms, stars and loading states
  test/               unit and widget tests with a fake server
  integration_test/   a full run against the local server
server/
  src/
    config/       environment and database
    routes/       addresses and input rules
    controllers/  what each request does
    services/     codes, email, images, ratings and tokens
    middleware/   login checks, rate limits, uploads and errors
    models/       MongoDB schemas
  scripts/        demo data
  test/           API tests
```

## Commands

| Where | Command | What it does |
| --- | --- | --- |
| `server` | `npm run dev` | Starts the server and restarts it on changes |
| `server` | `npm test` | Tests logins, codes, admin rights, ratings and requests in `courseriver_test` |
| `server` | `npm run lint` | Lints the server |
| `frontend` | `flutter analyze` | Checks the Dart code |
| `frontend` | `flutter test` | Runs the unit and widget tests |
| `frontend` | `flutter test integration_test -d <device>` | Runs the app against the seeded local server |
| `frontend` | `flutter build apk --dart-define=BASE_URL=https://<server>` | Builds an Android app |

## Admin accounts

No screen or request can make someone an admin. Change it in the database, for example with `mongosh`:

```js
db.users.updateOne({ email: 'you@example.com' }, { $set: { isAdmin: true } });
```

## Known limits

- Course lists are not split into pages.
- New tech stacks can only be added through the API (`POST /api/categories`), not in the app.
- Comments cannot be edited or deleted on their own.
- Images of deleted courses stay in storage.
- Rate limits are kept in memory, so each server process counts on its own.
- Play Store updates need the original signing key, which is not in this repository.
