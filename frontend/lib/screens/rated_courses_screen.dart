import 'package:courseriver/providers/course_provider.dart';
import 'package:courseriver/providers/session_provider.dart';
import 'package:courseriver/screens/auth/login_screen.dart';
import 'package:courseriver/widgets/async_view.dart';
import 'package:courseriver/widgets/course_tiles.dart';
import 'package:courseriver/widgets/message_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RatedCoursesScreen extends StatelessWidget {
  const RatedCoursesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.select((SessionProvider session) => session.user?.id);
    final provider = context.watch<CourseProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Courses rated by you')),
      body: userId == null
          ? MessageView(
              icon: Icons.favorite_border,
              message: 'Log in to see the courses you have rated.',
              action: FilledButton(
                onPressed: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute<void>(builder: (_) => const LoginScreen())),
                child: const Text('Log in'),
              ),
            )
          : AsyncView(
              key: ValueKey(userId),
              load: provider.ratedByMe,
              reloadOn: provider.revision,
              builder: (_, courses) => CourseList(
                courses: courses,
                emptyMessage: 'You have not rated any courses yet.',
                itemBuilder: (course) =>
                    CourseTile(course, footer: Text('You gave it ${course.myRating} stars')),
              ),
            ),
    );
  }
}
