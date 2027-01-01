import 'package:courseriver/models/course.dart';
import 'package:courseriver/screens/course_details_screen.dart';
import 'package:courseriver/theme.dart';
import 'package:courseriver/widgets/app_image.dart';
import 'package:courseriver/widgets/message_view.dart';
import 'package:courseriver/widgets/rating.dart';
import 'package:flutter/material.dart';

void openCourse(BuildContext context, Course course) {
  Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => CourseDetailsScreen(id: course.id)));
}

/// A course in one of the sideways lists on the home page.
class CourseCard extends StatelessWidget {
  const CourseCard(this.course, {super.key});

  static const width = 220.0;

  final Course course;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        child: InkWell(
          onTap: () => openCourse(context, course),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: width, height: width * 9 / 16, child: AppImage(course.image)),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CourseText(course, maxLines: 1),
                    const SizedBox(height: 4),
                    RatingLabel(average: course.averageRating, count: course.ratingsCount),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A course in an up-and-down list.
class CourseTile extends StatelessWidget {
  const CourseTile(this.course, {this.footer, this.actions = const [], super.key});

  final Course course;

  /// Shown under the channel name instead of the rating.
  final Widget? footer;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () => openCourse(context, course),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(width: 104, height: 64, child: AppImage(course.image)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CourseText(course, maxLines: 2),
                    const SizedBox(height: 2),
                    footer ??
                        RatingLabel(average: course.averageRating, count: course.ratingsCount),
                  ],
                ),
              ),
              ...actions,
            ],
          ),
        ),
      ),
    );
  }
}

class _CourseText extends StatelessWidget {
  const _CourseText(this.course, {required this.maxLines});

  final Course course;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          course.name,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 15, height: 1.3, fontWeight: FontWeight.w600),
        ),
        Text(
          course.channelName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13, color: AppColors.muted),
        ),
      ],
    );
  }
}

/// A list of courses, or [emptyMessage] when there are none.
class CourseList extends StatelessWidget {
  const CourseList({
    required this.courses,
    required this.emptyMessage,
    this.itemBuilder = CourseTile.new,
    super.key,
  });

  final List<Course> courses;
  final String emptyMessage;
  final Widget Function(Course course) itemBuilder;

  @override
  Widget build(BuildContext context) {
    if (courses.isEmpty) return MessageView(icon: Icons.menu_book_outlined, message: emptyMessage);
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: courses.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, index) => itemBuilder(courses[index]),
    );
  }
}
