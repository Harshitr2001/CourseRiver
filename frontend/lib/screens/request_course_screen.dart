import 'package:courseriver/providers/course_provider.dart';
import 'package:courseriver/utils/feedback.dart';
import 'package:courseriver/widgets/course_form.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RequestCourseScreen extends StatelessWidget {
  const RequestCourseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Request a course')),
      body: CourseForm(
        submitLabel: 'Send request',
        onSubmit: (draft, image) async {
          await context.read<CourseProvider>().request(draft, image);
          if (!context.mounted) return;
          showMessage(context, 'Request sent. The course appears once an admin accepts it.');
          Navigator.of(context).pop();
        },
      ),
    );
  }
}
