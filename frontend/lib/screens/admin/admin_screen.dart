import 'package:courseriver/models/course.dart';
import 'package:courseriver/providers/course_provider.dart';
import 'package:courseriver/utils/feedback.dart';
import 'package:courseriver/widgets/async_view.dart';
import 'package:courseriver/widgets/course_form.dart';
import 'package:courseriver/widgets/course_tiles.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// The admin panel: current courses, requests waiting for a decision, and a form to add one.
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin panel'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Current'),
              Tab(text: 'Requests'),
              Tab(text: 'Add'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            const _CurrentCourses(),
            const _CourseRequests(),
            CourseForm(
              submitLabel: 'Add course',
              onSubmit: (draft, image) async {
                await context.read<CourseProvider>().add(draft, image);
                if (context.mounted) showMessage(context, 'Course added.');
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrentCourses extends StatelessWidget {
  const _CurrentCourses();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourseProvider>();
    return AsyncView(
      load: provider.all,
      reloadOn: provider.revision,
      builder: (_, courses) => CourseList(
        courses: courses,
        emptyMessage: 'No courses yet.',
        itemBuilder: (course) => CourseTile(
          course,
          actions: [
            IconButton(
              tooltip: 'Delete ${course.name}',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmAndDelete(
                context,
                course,
                question: 'Delete this course?',
                details: '"${course.name}" goes away for everyone, with its ratings and comments.',
                button: 'Delete',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CourseRequests extends StatelessWidget {
  const _CourseRequests();

  Future<void> _accept(BuildContext context, Course course) async {
    final isAccepted = await tryAction(
      context,
      () => context.read<CourseProvider>().accept(course.id),
    );
    if (isAccepted && context.mounted) showMessage(context, '${course.name} is now in the app.');
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourseProvider>();
    return AsyncView(
      load: provider.requests,
      reloadOn: provider.revision,
      builder: (_, courses) => CourseList(
        courses: courses,
        emptyMessage: 'No requests are waiting.',
        itemBuilder: (course) => CourseTile(
          course,
          footer: const Text('Waiting for a decision', style: TextStyle(fontSize: 13)),
          actions: [
            IconButton(
              tooltip: 'Accept ${course.name}',
              icon: const Icon(Icons.check),
              onPressed: () => _accept(context, course),
            ),
            IconButton(
              tooltip: 'Reject ${course.name}',
              icon: const Icon(Icons.close),
              onPressed: () => _confirmAndDelete(
                context,
                course,
                question: 'Reject this request?',
                details: 'The request for "${course.name}" is deleted.',
                button: 'Reject',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _confirmAndDelete(
  BuildContext context,
  Course course, {
  required String question,
  required String details,
  required String button,
}) async {
  final isConfirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(question),
      content: Text(details),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
          child: Text(button),
        ),
      ],
    ),
  );
  if (isConfirmed != true || !context.mounted) return;
  await tryAction(context, () => context.read<CourseProvider>().delete(course.id));
}
