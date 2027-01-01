import 'package:courseriver/models/category.dart';
import 'package:courseriver/providers/course_provider.dart';
import 'package:courseriver/widgets/async_view.dart';
import 'package:courseriver/widgets/course_tiles.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen(this.category, {super.key});

  final Category category;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourseProvider>();
    return Scaffold(
      appBar: AppBar(title: Text('${category.name} courses')),
      body: AsyncView(
        load: () => provider.byCategory(category.id),
        reloadOn: provider.revision,
        builder: (_, courses) =>
            CourseList(courses: courses, emptyMessage: 'No ${category.name} courses yet.'),
      ),
    );
  }
}
