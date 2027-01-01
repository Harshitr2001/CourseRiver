import 'dart:async';

import 'package:courseriver/providers/course_provider.dart';
import 'package:courseriver/widgets/async_view.dart';
import 'package:courseriver/widgets/course_tiles.dart';
import 'package:courseriver/widgets/message_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const _typingPause = Duration(milliseconds: 300);

  final _controller = TextEditingController();
  Timer? _timer;
  String _query = '';

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _search() {
    _timer?.cancel();
    setState(() => _query = _controller.text.trim());
  }

  void _searchAfterPause(String _) {
    _timer?.cancel();
    _timer = Timer(_typingPause, _search);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourseProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Course River')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
            child: TextField(
              controller: _controller,
              maxLength: 100,
              onChanged: _searchAfterPause,
              onSubmitted: (_) => _search(),
              textInputAction: TextInputAction.search,
              autocorrect: false,
              decoration: const InputDecoration(
                hintText: 'Search by course or channel',
                prefixIcon: Icon(Icons.search),
                counterText: '',
              ),
            ),
          ),
          Expanded(
            child: _query.isEmpty
                ? const MessageView(
                    icon: Icons.travel_explore,
                    message: 'Type a course or channel name to find a course.',
                  )
                : AsyncView(
                    load: () => provider.search(_query),
                    reloadOn: (_query, provider.revision),
                    builder: (_, courses) =>
                        CourseList(courses: courses, emptyMessage: 'No courses match your search.'),
                  ),
          ),
        ],
      ),
    );
  }
}
