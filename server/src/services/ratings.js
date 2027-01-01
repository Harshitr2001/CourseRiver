import { Course } from '../models/course.js';

/**
 * Replaces one user's rating and recounts the average in a single database update,
 * so two people rating at the same moment cannot overwrite each other.
 */
function updateRatings(courseId, userId, added) {
  const others = {
    $filter: { input: { $ifNull: ['$ratings', []] }, cond: { $ne: ['$$this.ratedBy', userId] } },
  };
  return Course.findOneAndUpdate(
    { _id: courseId, isAccepted: true },
    [
      { $set: { ratings: { $concatArrays: [others, added] } } },
      {
        $set: {
          averageRating: { $ifNull: [{ $avg: '$ratings.value' }, 0] },
          ratingsCount: { $size: '$ratings' },
        },
      },
    ],
    { returnDocument: 'after', updatePipeline: true },
  );
}

export const rateCourse = (courseId, userId, value) =>
  updateRatings(courseId, userId, [{ ratedBy: userId, value, ratedAt: new Date() }]);

export const removeRating = (courseId, userId) => updateRatings(courseId, userId, []);
