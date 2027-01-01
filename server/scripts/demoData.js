export const PASSWORD = 'demo-pass-123';

export const users = [
  { name: 'Demo Admin', email: 'admin@courseriver.local', isAdmin: true },
  { name: 'Asha', email: 'asha@courseriver.local' },
  { name: 'Rohan', email: 'rohan@courseriver.local' },
  { name: 'Meera', email: 'meera@courseriver.local' },
];

export const categories = {
  Flutter: 'flutter.jpg',
  React: 'react.jpg',
  'Node.js': 'nodejs.jpg',
  JavaScript: 'javascript.jpg',
  Python: 'python.jpg',
  Django: 'django.jpg',
  MERN: 'mern.jpg',
  'React Native': 'react-native.jpg',
  Kotlin: 'kotlin.jpg',
  Java: 'java.jpg',
  Angular: 'angular.jpg',
  'Vue.js': 'vue.jpg',
  'C++': 'cpp.jpg',
};

/**
 * Real YouTube courses. The app loads their pictures from YouTube.
 * The ratings (by Asha, Rohan and Meera, in that order) and the comments are invented.
 */
export const courses = [
  {
    courseName: 'Java Full Course for Beginners',
    channelName: 'Programming with Mosh',
    category: 'Java',
    videoId: 'eIrMbAQSU34',
    courseDescription:
      'Go from installing Java to writing your first programs, with a free cheat sheet. About 2.5 hours.',
    ratings: [null, 4, 4.5],
    comments: [],
  },
  {
    courseName: 'React Native Tutorial for Beginners',
    channelName: 'Programming with Mosh',
    category: 'React Native',
    videoId: '0-S5a0eXPoc',
    courseDescription:
      'Use your web development skills to build an app for iOS and Android. About 2 hours.',
    ratings: [4, null, null],
    comments: [],
  },
  {
    courseName: 'Vue.js Course for Beginners',
    channelName: 'freeCodeCamp.org',
    category: 'Vue.js',
    videoId: 'FXpIoQ_rT_c',
    courseDescription:
      'Learn Vue 3 and build a product cart, first in the browser and then with the CLI. Taught by Gwen Faraday. About 3.5 hours.',
    ratings: [null, 4.5, null],
    comments: [],
  },
  {
    courseName: 'Angular Crash Course',
    channelName: 'Traversy Media',
    category: 'Angular',
    videoId: '3dHNOWTI7H8',
    courseDescription:
      'Learn the basics of Angular by building a project: the CLI, components, inputs and events. About 2 hours.',
    ratings: [4, null, null],
    comments: [],
  },
  {
    courseName: 'C++ Tutorial for Beginners',
    channelName: 'freeCodeCamp.org',
    category: 'C++',
    videoId: 'vLnPwxZdW4Y',
    courseDescription:
      'An introduction to the core ideas of C++, from setup and variables to strings, numbers and user input. About 4 hours.',
    ratings: [null, 4, 4],
    comments: [],
  },
  {
    courseName: 'Kotlin Crash Course',
    channelName: 'Traversy Media',
    category: 'Kotlin',
    videoId: '5flXf8nuq60',
    courseDescription:
      'Variables, operators, conditions, null values, lists and loops, for people new to Kotlin. About 1.5 hours.',
    ratings: [null, null, 4],
    comments: [],
  },
  {
    courseName: 'Django Tutorial in Hindi',
    channelName: 'CodeWithHarry',
    category: 'Django',
    videoId: 'JxzZxdht-XY',
    courseDescription:
      'Learn Django in Hindi in a single video of about 3 hours, with source code.',
    ratings: [4.5, null, null],
    comments: [],
  },
  {
    courseName: 'Angular for Beginners',
    channelName: 'freeCodeCamp.org',
    category: 'Angular',
    videoId: '3qBXWUpoPHo',
    courseDescription:
      'Start with TypeScript, then learn binding, dependency injection, forms and routing. Taught by Santosh Yadav. About 17.5 hours.',
    ratings: [null, 4.5, 4],
    comments: [],
  },
  {
    courseName: 'Java Tutorial for Beginners',
    channelName: 'Apna College',
    category: 'Java',
    videoId: 'UmnCZ7-9yDY',
    courseDescription:
      'Variables, strings, arrays, operators and taking input, with notes to download. About 2 hours.',
    ratings: [4.5, 4.5, null],
    comments: [
      { by: 'Rohan', text: 'The notes make it easy to revise later.' },
    ],
  },
  {
    courseName: 'Learn the MERN Stack',
    channelName: 'freeCodeCamp.org',
    category: 'MERN',
    videoId: '7CqJlxBYj-M',
    courseDescription:
      'Build an exercise tracker with MongoDB, Express, React and Node.js. Taught by Beau Carnes. About 2 hours.',
    ratings: [4, 4.5, null],
    comments: [
      { by: 'Asha', text: 'Building one app from start to end made the stack click for me.' },
    ],
  },
  {
    courseName: 'Kotlin Course for Beginners',
    channelName: 'freeCodeCamp.org',
    category: 'Kotlin',
    videoId: 'F9UC9DY-vIU',
    courseDescription:
      'The type system, control flow, functions and classes, starting from your first project. Taught by Nate Ebel. About 2.5 hours.',
    ratings: [null, 4.5, 4.5],
    comments: [],
  },
  {
    courseName: 'Node.js Tutorial in Hindi',
    channelName: 'CodeWithHarry',
    category: 'Node.js',
    videoId: 'BLl32FvcdVM',
    courseDescription:
      'The fs and os modules, CommonJS and ES6 modules, an HTTP server and Express, in Hindi. About 2 hours.',
    ratings: [4.5, null, 4],
    comments: [],
  },
  {
    courseName: 'Django Full Course for Beginners',
    channelName: 'freeCodeCamp.org',
    category: 'Django',
    videoId: 'F5mRW0jo-U4',
    courseDescription:
      'Set up a virtual environment, create a project and build a web app with Django. About 4 hours.',
    ratings: [null, 4.5, 5],
    comments: [],
  },
  {
    courseName: 'C++ Full Course',
    channelName: 'Bro Code',
    category: 'C++',
    videoId: '-TkoO8Z07hI',
    courseDescription:
      'Made for people who have never written code: data types, namespaces, operators and more. 6 hours.',
    ratings: [null, 5, 4.5],
    comments: [],
  },
  {
    courseName: 'React JS Full Course in Hindi',
    channelName: 'CodeWithHarry',
    category: 'React',
    videoId: 'RGKi6LSPDLU',
    courseDescription:
      'JSX, props, state, hooks and React Router, with a to-do list project, in Hindi. About 2 hours.',
    ratings: [4.5, null, 5],
    comments: [
      { by: 'Meera', text: 'I had my own to-do app running the same day.' },
    ],
  },
  {
    courseName: 'React Native Course for Beginners',
    channelName: 'JS Mastery',
    category: 'React Native',
    videoId: 'ZBCUegTZF7M',
    courseDescription:
      'A crash course in the basics, then a full-stack mobile app built with Expo and Appwrite. About 4.5 hours.',
    ratings: [null, 5, 4.5],
    comments: [],
  },
  {
    courseName: 'Learn JavaScript for Beginners',
    channelName: 'freeCodeCamp.org',
    category: 'JavaScript',
    videoId: 'PkZNo7MFNFg',
    courseDescription:
      '134 short parts that follow the JavaScript lessons on freecodecamp.org. About 3.5 hours.',
    ratings: [4.5, 5, 4.5],
    comments: [
      { by: 'Meera', text: 'Short parts, so it is easy to stop and continue the next day.' },
      { by: 'Rohan', text: 'I did the exercises on the website next to the video.' },
    ],
  },
  {
    courseName: 'Node.js and Express.js Full Course',
    channelName: 'freeCodeCamp.org',
    category: 'Node.js',
    videoId: 'Oe421EPjeBE',
    courseDescription:
      'Learn the basics of Node and Express, then build a REST API and other projects. Taught by John Smilga. About 8.5 hours.',
    ratings: [5, 4.5, null],
    comments: [
      { by: 'Asha', text: 'The REST API part is what I needed for work.' },
    ],
  },
  {
    courseName: 'Python Full Course for Beginners',
    channelName: 'Programming with Mosh',
    category: 'Python',
    videoId: '_uQrJ0TkZlc',
    courseDescription:
      'Python for beginners who want to move on to AI, machine learning or web development. About 6 hours.',
    ratings: [4.5, 5, null],
    comments: [
      { by: 'Rohan', text: 'A good first course if you have never written code.' },
    ],
  },
  {
    courseName: 'Python Tutorial in Hindi',
    channelName: 'CodeWithHarry',
    category: 'Python',
    videoId: 'UrsmFxEIp5k',
    courseDescription:
      'From variables to object-oriented programming, with practice sets and projects such as a voice assistant. About 11 hours.',
    ratings: [5, null, 5],
    comments: [
      { by: 'Asha', text: 'The practice sets after each chapter helped me the most.' },
    ],
  },
  {
    courseName: 'React Full Course',
    channelName: 'Bro Code',
    category: 'React',
    videoId: 'CgkZ7MvWUAA',
    courseDescription:
      'A first look at React: card components, styles, props, conditional rendering, lists and hooks. About 5 hours.',
    ratings: [5, 4.5, 5],
    comments: [
      { by: 'Asha', text: 'Small examples, and each one teaches a single idea.' },
    ],
  },
  {
    courseName: 'The Complete Dart & Flutter Course',
    channelName: 'Rivaan Ranawat',
    category: 'Flutter',
    videoId: 'CzRQ9mnmh44',
    courseDescription:
      'Learn Dart first, then build Flutter apps for phones, web and desktop. About 21 hours.',
    ratings: [null, 5, 5],
    comments: [
      { by: 'Meera', text: 'Starting with Dart made Flutter much easier to follow.' },
      { by: 'Rohan', text: 'Long, but you end up with real apps.' },
    ],
  },
];

export const requests = [
  {
    courseName: 'Dart Programming Tutorial',
    channelName: 'freeCodeCamp.org',
    category: 'Flutter',
    videoId: 'Ej_Pcr4uC2Q',
    courseDescription:
      'Learn the language behind Flutter in one video. Taught by Mahmud Ahsan. About 1.5 hours.',
  },
  {
    courseName: 'Learn TypeScript',
    channelName: 'freeCodeCamp.org',
    category: 'JavaScript',
    videoId: '30LWjhZzg50',
    courseDescription:
      'Add types to JavaScript and catch mistakes before the code runs. Taught by Hitesh Choudhary. About 5 hours.',
  },
];
