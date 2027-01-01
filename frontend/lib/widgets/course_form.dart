import 'package:courseriver/models/category.dart';
import 'package:courseriver/models/course.dart';
import 'package:courseriver/providers/course_provider.dart';
import 'package:courseriver/utils/feedback.dart';
import 'package:courseriver/utils/validators.dart';
import 'package:courseriver/widgets/async_view.dart';
import 'package:courseriver/widgets/form_fields.dart';
import 'package:courseriver/widgets/picked_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

/// The form for a course's details, used to request a course and to add one.
class CourseForm extends StatelessWidget {
  const CourseForm({required this.submitLabel, required this.onSubmit, super.key});

  final String submitLabel;

  /// Sends the course. The form clears itself when this finishes without an error.
  final Future<void> Function(CourseDraft draft, XFile image) onSubmit;

  @override
  Widget build(BuildContext context) {
    return AsyncView(
      load: context.read<CourseProvider>().categories,
      builder: (_, categories) =>
          _Fields(categories: categories, submitLabel: submitLabel, onSubmit: onSubmit),
    );
  }
}

class _Fields extends StatefulWidget {
  const _Fields({required this.categories, required this.submitLabel, required this.onSubmit});

  final List<Category> categories;
  final String submitLabel;
  final Future<void> Function(CourseDraft draft, XFile image) onSubmit;

  @override
  State<_Fields> createState() => _FieldsState();
}

class _FieldsState extends State<_Fields> with AutomaticKeepAliveClientMixin {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _channelName = TextEditingController();
  final _description = TextEditingController();
  final _url = TextEditingController();
  String? _categoryId;
  XFile? _image;
  bool _isImageMissing = false;

  /// Keeps a half-filled form when the admin looks at another tab.
  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    for (final controller in [_name, _channelName, _description, _url]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _chooseImage() async {
    final image = await pickImage(context);
    if (image == null || !mounted) return;
    setState(() {
      _image = image;
      _isImageMissing = false;
    });
  }

  Future<void> _submit() async {
    final isValid = _formKey.currentState!.validate();
    final image = _image;
    setState(() => _isImageMissing = image == null);
    if (!isValid || image == null) return;

    final draft = CourseDraft(
      name: _name.text.trim(),
      channelName: _channelName.text.trim(),
      description: _description.text.trim(),
      url: _url.text.trim(),
      categoryId: _categoryId!,
    );
    final isSent = await tryAction(context, () => widget.onSubmit(draft, image));
    if (isSent && mounted) _clear();
  }

  void _clear() {
    _categoryId = null;
    _formKey.currentState!.reset();
    for (final controller in [_name, _channelName, _description, _url]) {
      controller.clear();
    }
    setState(() => _image = null);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final image = _image;
    return FormPage(
      formKey: _formKey,
      children: [
        TextFormField(
          controller: _name,
          maxLength: 120,
          decoration: const InputDecoration(labelText: 'Course name', counterText: ''),
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          validator: requireText('Course name'),
        ),
        TextFormField(
          controller: _channelName,
          maxLength: 80,
          decoration: const InputDecoration(labelText: 'Channel name', counterText: ''),
          textInputAction: TextInputAction.next,
          validator: requireText('Channel name'),
        ),
        TextFormField(
          controller: _description,
          maxLength: 1000,
          minLines: 3,
          maxLines: 6,
          decoration: const InputDecoration(
            labelText: 'Course description',
            alignLabelWithHint: true,
            counterText: '',
          ),
          textCapitalization: TextCapitalization.sentences,
          validator: requireText('Course description'),
        ),
        TextFormField(
          controller: _url,
          decoration: const InputDecoration(labelText: 'Course URL'),
          keyboardType: TextInputType.url,
          autocorrect: false,
          validator: validateCourseUrl,
        ),
        DropdownButtonFormField<String>(
          decoration: const InputDecoration(labelText: 'Category'),
          style: Theme.of(context).textTheme.bodyLarge,
          items: [
            for (final category in widget.categories)
              DropdownMenuItem(value: category.id, child: Text(category.name)),
          ],
          onChanged: (id) => _categoryId = id,
          validator: (id) => id == null ? 'Choose a category.' : null,
        ),
        if (image != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(aspectRatio: 16 / 9, child: PickedImage(image)),
          ),
        OutlinedButton.icon(
          onPressed: _chooseImage,
          icon: const Icon(Icons.image_outlined),
          label: Text(image == null ? 'Choose a course image' : 'Choose another image'),
        ),
        if (_isImageMissing)
          Text(
            'Please add a course image.',
            style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.error),
          ),
        SubmitButton(label: widget.submitLabel, onPressed: _submit),
      ],
    );
  }
}
