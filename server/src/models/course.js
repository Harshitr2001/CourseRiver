import mongoose from 'mongoose';

const { ObjectId } = mongoose.Schema.Types;

const ratingSchema = new mongoose.Schema(
  {
    ratedBy: { type: ObjectId, ref: 'User', required: true },
    value: { type: Number, required: true, min: 0.5, max: 5 },
    ratedAt: { type: Date, required: true },
  },
  { _id: false },
);

const courseSchema = new mongoose.Schema(
  {
    courseName: { type: String, required: true, trim: true },
    courseDescription: { type: String, required: true, trim: true },
    coursePic: { type: String, required: true },
    channelName: { type: String, required: true, trim: true },
    courseUrl: { type: String, required: true },
    category: { type: ObjectId, ref: 'Category', required: true },
    isAccepted: { type: Boolean, default: false },
    ratings: [ratingSchema],
    averageRating: { type: Number, default: 0 },
    ratingsCount: { type: Number, default: 0 },
  },
  { timestamps: true },
);

courseSchema.index({ isAccepted: 1, createdAt: -1 });
courseSchema.index({ isAccepted: 1, averageRating: -1, ratingsCount: -1 });
courseSchema.index({ category: 1 });
courseSchema.index({ 'ratings.ratedBy': 1 });

export const Course = mongoose.model('Courses', courseSchema);
