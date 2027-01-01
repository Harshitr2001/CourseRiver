import mongoose from 'mongoose';

const commentSchema = new mongoose.Schema(
  {
    commentedText: { type: String, required: true, trim: true },
    commentedBy: { type: String, required: true },
    commentedCourse: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Courses',
      required: true,
      index: true,
    },
  },
  { timestamps: true },
);

export const Comment = mongoose.model('Comments', commentSchema);
