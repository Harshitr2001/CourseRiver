import { createApp } from './app.js';
import { connectDb, disconnectDb } from './config/db.js';
import { env } from './config/env.js';

const app = createApp();

try {
  await connectDb();
} catch (error) {
  console.error(`Could not connect to MongoDB: ${error.message}`);
  process.exit(1);
}

const server = app.listen(env.PORT, (error) => {
  if (error) {
    console.error(`Could not start the server: ${error.message}`);
    process.exit(1);
  }
  console.log(`CourseRiver API is running on http://localhost:${env.PORT}`);
});

function stop() {
  server.close(async () => {
    await disconnectDb();
    process.exit(0);
  });
  server.closeIdleConnections();
}

process.on('SIGINT', stop);
process.on('SIGTERM', stop);
