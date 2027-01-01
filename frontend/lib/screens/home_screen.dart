import 'package:courseriver/models/category.dart';
import 'package:courseriver/models/course.dart';
import 'package:courseriver/providers/course_provider.dart';
import 'package:courseriver/providers/session_provider.dart';
import 'package:courseriver/screens/auth/login_screen.dart';
import 'package:courseriver/screens/category_screen.dart';
import 'package:courseriver/screens/profile_screen.dart';
import 'package:courseriver/widgets/app_drawer.dart';
import 'package:courseriver/widgets/app_image.dart';
import 'package:courseriver/widgets/async_view.dart';
import 'package:courseriver/widgets/course_tiles.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<SessionProvider>().user;
    final courses = context.watch<CourseProvider>();

    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Course River'),
        actions: [
          if (user == null)
            TextButton(
              onPressed: () => open(const LoginScreen()),
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: const Text('Log in'),
            )
          else
            IconButton(
              tooltip: 'Profile',
              onPressed: () => open(const ProfileScreen()),
              icon: UserAvatar(name: user.name, image: user.image, radius: 15),
            ),
          const SizedBox(width: 4),
        ],
      ),
      drawer: const AppDrawer(),
      body: AsyncView(
        load: courses.home,
        reloadOn: courses.revision,
        builder: (_, home) => ListView(
          padding: const EdgeInsets.symmetric(vertical: 20),
          children: [
            _Section(
              title: 'Courses by tech stack',
              emptyMessage: 'No categories yet.',
              children: [for (final category in home.categories) _CategoryCircle(category)],
            ),
            for (final (title, emptyMessage, list) in [
              ('Recently added', 'No courses yet.', home.recent),
              ('Highest rated', 'No course has been rated yet.', home.highestRated),
              ('Trending', 'No course was rated in the last 30 days.', home.trending),
            ])
              _Section(title: title, emptyMessage: emptyMessage, children: _cards(list)),
          ],
        ),
      ),
    );
  }

  List<Widget> _cards(List<Course> courses) => [for (final course in courses) CourseCard(course)];
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.emptyMessage, required this.children});

  final String title;
  final String emptyMessage;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    const sidePadding = EdgeInsets.symmetric(horizontal: 16);
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Padding(
            padding: sidePadding,
            child: Semantics(
              header: true,
              child: Text(title, style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
          if (children.isEmpty)
            Padding(padding: sidePadding, child: Text(emptyMessage))
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: sidePadding,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 14,
                children: children,
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryCircle extends StatelessWidget {
  const _CategoryCircle(this.category);

  final Category category;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => CategoryScreen(category))),
      child: SizedBox(
        width: 92,
        child: Column(
          spacing: 8,
          children: [
            ClipOval(child: SizedBox.square(dimension: 84, child: AppImage(category.image))),
            Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
