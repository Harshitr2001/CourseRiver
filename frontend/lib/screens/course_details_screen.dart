import 'package:courseriver/models/course.dart';
import 'package:courseriver/providers/course_provider.dart';
import 'package:courseriver/providers/session_provider.dart';
import 'package:courseriver/screens/auth/login_screen.dart';
import 'package:courseriver/theme.dart';
import 'package:courseriver/utils/feedback.dart';
import 'package:courseriver/widgets/app_image.dart';
import 'package:courseriver/widgets/async_view.dart';
import 'package:courseriver/widgets/form_fields.dart';
import 'package:courseriver/widgets/rating.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class CourseDetailsScreen extends StatelessWidget {
  const CourseDetailsScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context) {
    final userId = context.select((SessionProvider session) => session.user?.id);
    final provider = context.watch<CourseProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Course')),
      body: AsyncView(
        load: () => provider.details(id),
        reloadOn: (userId, provider.revision),
        builder: (_, course) => ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            AspectRatio(aspectRatio: 16 / 9, child: AppImage(course.image)),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 24,
                children: [
                  _About(course),
                  if (course.isAccepted) ...[
                    if (userId == null) const _LoginPrompt() else _MyRating(course),
                    _Comments(course, canComment: userId != null),
                  ] else
                    const Text('This course is waiting for a decision.'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _About extends StatelessWidget {
  const _About(this.course);

  final Course course;

  Future<void> _open(BuildContext context) async {
    final url = Uri.parse(course.url);
    final isOpen = await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    ).onError((_, _) => false);
    if (!isOpen && context.mounted) {
      showMessage(context, 'This link could not be opened.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(course.name, style: Theme.of(context).textTheme.headlineSmall),
        Text(course.channelName, style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: 8),
        RatingLabel(average: course.averageRating, count: course.ratingsCount),
        const SizedBox(height: 16),
        Text(course.description, style: const TextStyle(fontSize: 15, height: 1.6)),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () => _open(context),
          icon: const Icon(Icons.open_in_new, size: 20),
          label: const Text('Open course'),
        ),
        const SizedBox(height: 6),
        Text(
          course.url,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
      ],
    );
  }
}

class _LoginPrompt extends StatelessWidget {
  const _LoginPrompt();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          spacing: 12,
          children: [
            const Text(
              'Log in to rate this course or leave a comment.',
              textAlign: TextAlign.center,
            ),
            OutlinedButton(
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute<void>(builder: (_) => const LoginScreen())),
              child: const Text('Log in'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MyRating extends StatefulWidget {
  const _MyRating(this.course);

  final Course course;

  @override
  State<_MyRating> createState() => _MyRatingState();
}

class _MyRatingState extends State<_MyRating> {
  /// The stars picked but not saved yet.
  double? _picked;
  bool _isEditing = false;

  Future<void> _save() async {
    final provider = context.read<CourseProvider>();
    final isSaved = await tryAction(context, () => provider.rate(widget.course.id, _picked!));
    if (!isSaved || !mounted) return;
    _stopEditing();
    showMessage(context, 'Your rating is saved.');
  }

  Future<void> _remove() async {
    final provider = context.read<CourseProvider>();
    final isRemoved = await tryAction(context, () => provider.removeRating(widget.course.id));
    if (isRemoved && mounted) _stopEditing();
  }

  void _stopEditing() => setState(() {
    _picked = null;
    _isEditing = false;
  });

  @override
  Widget build(BuildContext context) {
    final saved = widget.course.myRating;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          spacing: 12,
          children: saved != null && !_isEditing
              ? [
                  Text('You gave this course $saved stars'),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      FilledButton(
                        onPressed: () => setState(() => _isEditing = true),
                        child: const Text('Rate again'),
                      ),
                      OutlinedButton(onPressed: _remove, child: const Text('Remove rating')),
                    ],
                  ),
                ]
              : [
                  Text('Rate this course', style: Theme.of(context).textTheme.titleMedium),
                  StarInput(
                    value: _picked ?? saved ?? 0,
                    onChanged: (rating) => setState(() => _picked = rating),
                  ),
                  if (_picked != null) SubmitButton(label: 'Save rating', onPressed: _save),
                ],
        ),
      ),
    );
  }
}

class _Comments extends StatefulWidget {
  const _Comments(this.course, {required this.canComment});

  final Course course;
  final bool canComment;

  @override
  State<_Comments> createState() => _CommentsState();
}

class _CommentsState extends State<_Comments> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final provider = context.read<CourseProvider>();
    final isSent = await tryAction(context, () => provider.comment(widget.course.id, text));
    if (isSent && mounted) _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final comments = widget.course.comments;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text('Comments', style: Theme.of(context).textTheme.titleLarge),
        if (widget.canComment) ...[
          TextField(
            controller: _controller,
            maxLength: 500,
            minLines: 1,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Share what you think of this course',
              counterText: '',
            ),
          ),
          SubmitButton(label: 'Post comment', onPressed: _send),
        ],
        if (comments.isEmpty) const Text('No comments yet.'),
        for (final comment in comments) _CommentCard(comment),
      ],
    );
  }
}

class _CommentCard extends StatelessWidget {
  const _CommentCard(this.comment);

  final Comment comment;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            ExcludeSemantics(child: UserAvatar(name: comment.author, radius: 16)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(comment.author, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(comment.text, style: const TextStyle(height: 1.5)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
