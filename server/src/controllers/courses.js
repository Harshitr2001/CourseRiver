import { Category } from '../models/category.js';
import { Comment } from '../models/comment.js';
import { Course } from '../models/course.js';
import { saveImage } from '../services/images.js';
import { rateCourse, removeRating } from '../services/ratings.js';
import { HttpError } from '../utils/httpError.js';

const SECTION_SIZE = 10;
const TRENDING_DAYS = 30;

const notFound = () => new HttpError(404, 'This course was not found.');

function toCourse(course, user) {
  const mine = user && course.ratings.find(({ ratedBy }) => ratedBy.equals(user._id));
  return {
    id: course.id,
    courseName: course.courseName,
    courseDescription: course.courseDescription,
    coursePic: course.coursePic,
    channelName: course.channelName,
    courseUrl: course.courseUrl,
    category: course.category,
    isAccepted: course.isAccepted,
    averageRating: course.averageRating,
    ratingsCount: course.ratingsCount,
    myRating: mine?.value ?? null,
  };
}

const sendCourses = (req, res, courses) => res.json({ data: courses.map((course) => toCourse(course, req.user)) });

const escapeRegex = (text) => text.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

export async function listCourses(req, res) {
  const { category, search } = req.valid;
  const filter = { isAccepted: true };
  if (category) filter.category = category;
  if (search) {
    const pattern = new RegExp(escapeRegex(search), 'i');
    filter.$or = [{ courseName: pattern }, { channelName: pattern }];
  }
  sendCourses(req, res, await Course.find(filter).sort('-createdAt -_id'));
}

export async function listRecent(req, res) {
  sendCourses(req, res, await Course.find({ isAccepted: true }).sort('-createdAt -_id').limit(SECTION_SIZE));
}

export async function listHighestRated(req, res) {
  const courses = await Course.find({ isAccepted: true, ratingsCount: { $gt: 0 } })
    .sort('-averageRating -ratingsCount')
    .limit(SECTION_SIZE);
  sendCourses(req, res, courses);
}

/** The courses with the most ratings in the last 30 days. */
export async function listTrending(req, res) {
  const since = new Date(Date.now() - TRENDING_DAYS * 24 * 60 * 60_000);
  const ranked = await Course.aggregate([
    { $match: { isAccepted: true, 'ratings.ratedAt': { $gte: since } } },
    {
      $project: {
        recentRatings: {
          $size: { $filter: { input: '$ratings', cond: { $gte: ['$$this.ratedAt', since] } } },
        },
      },
    },
    { $sort: { recentRatings: -1, _id: -1 } },
    { $limit: SECTION_SIZE },
  ]);
  const courses = await Course.find({ _id: { $in: ranked.map(({ _id }) => _id) } });
  const byId = new Map(courses.map((course) => [course.id, course]));
  sendCourses(req, res, ranked.map(({ _id }) => byId.get(String(_id))).filter(Boolean));
}

export async function listRatedByMe(req, res) {
  sendCourses(req, res, await Course.find({ 'ratings.ratedBy': req.user._id }).sort('-createdAt -_id'));
}

export async function listRequests(req, res) {
  sendCourses(req, res, await Course.find({ isAccepted: false }).sort('createdAt'));
}

export async function getCourse(req, res) {
  const course = await Course.findById(req.params.id);
  if (!course || (!course.isAccepted && !req.user?.isAdmin)) throw notFound();
  const comments = await Comment.find({ commentedCourse: course._id }).sort('-createdAt -_id');
  res.json({
    data: {
      ...toCourse(course, req.user),
      comments: comments.map(({ id, commentedText, commentedBy, createdAt }) => ({
        id,
        commentedText,
        commentedBy,
        createdAt,
      })),
    },
  });
}

/** Admins add courses directly. Everyone else's wait for an admin. */
const createCourse = (isAccepted) => async (req, res) => {
  if (!(await Category.exists({ _id: req.valid.category }))) throw new HttpError(400, 'Choose a category.');
  const course = await Course.create({ ...req.valid, coursePic: await saveImage(req.file), isAccepted });
  res.status(201).json({ data: toCourse(course, req.user) });
};

export const addCourse = createCourse(true);
export const requestCourse = createCourse(false);

export async function acceptCourse(req, res) {
  const course = await Course.findOneAndUpdate(
    { _id: req.params.id, isAccepted: false },
    { isAccepted: true },
    { returnDocument: 'after' },
  );
  if (!course) throw new HttpError(404, 'This request was not found.');
  res.json({ data: toCourse(course, req.user) });
}

export async function deleteCourse(req, res) {
  const course = await Course.findByIdAndDelete(req.params.id);
  if (!course) throw notFound();
  await Comment.deleteMany({ commentedCourse: course._id });
  res.status(204).end();
}

export async function setRating(req, res) {
  const course = await rateCourse(req.params.id, req.user._id, req.valid.rating);
  if (!course) throw notFound();
  res.json({ data: toCourse(course, req.user) });
}

export async function clearRating(req, res) {
  const course = await removeRating(req.params.id, req.user._id);
  if (!course) throw notFound();
  res.json({ data: toCourse(course, req.user) });
}

export async function addComment(req, res) {
  if (!(await Course.exists({ _id: req.params.id, isAccepted: true }))) throw notFound();
  const comment = await Comment.create({
    commentedText: req.valid.commentedText,
    commentedBy: req.user.name,
    commentedCourse: req.params.id,
  });
  const { id, commentedText, commentedBy, createdAt } = comment;
  res.status(201).json({ data: { id, commentedText, commentedBy, createdAt } });
}
