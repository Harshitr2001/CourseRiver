import 'package:courseriver/utils/validators.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

/// The layout every form shares: a readable width, even gaps and room for the keyboard.
class FormPage extends StatelessWidget {
  const FormPage({required this.formKey, required this.children, super.key});

  final GlobalKey<FormState> formKey;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Form(
            key: formKey,
            autovalidateMode: AutovalidateMode.onUserInteractionIfError,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class EmailField extends StatelessWidget {
  const EmailField(this.controller, {super.key});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: const InputDecoration(labelText: 'Email'),
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.email],
      autocorrect: false,
      validator: validateEmail,
    );
  }
}

class PasswordField extends StatefulWidget {
  const PasswordField(
    this.controller, {
    this.label = 'Password',
    this.isNew = false,
    this.validator,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final bool isNew;
  final FormFieldValidator<String>? validator;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _isHidden = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _isHidden,
      autofillHints: [widget.isNew ? AutofillHints.newPassword : AutofillHints.password],
      decoration: InputDecoration(
        labelText: widget.label,
        suffixIcon: IconButton(
          tooltip: _isHidden ? 'Show password' : 'Hide password',
          icon: Icon(_isHidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
          onPressed: () => setState(() => _isHidden = !_isHidden),
        ),
      ),
      validator:
          widget.validator ?? (widget.isNew ? validateNewPassword : requireText(widget.label)),
    );
  }
}

class CodeField extends StatelessWidget {
  const CodeField(this.controller, {super.key});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: const InputDecoration(labelText: '6-digit code', counterText: ''),
      keyboardType: TextInputType.number,
      autofillHints: const [AutofillHints.oneTimeCode],
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      maxLength: 6,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, letterSpacing: 10),
      validator: validateCode,
    );
  }
}

/// A button that shows a spinner and ignores taps while [onPressed] is running.
class SubmitButton extends StatefulWidget {
  const SubmitButton({required this.label, required this.onPressed, super.key});

  final String label;
  final Future<void> Function() onPressed;

  @override
  State<SubmitButton> createState() => _SubmitButtonState();
}

class _SubmitButtonState extends State<SubmitButton> {
  bool _isBusy = false;

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _isBusy = true);
    try {
      await widget.onPressed();
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: _isBusy ? null : _submit,
      child: _isBusy
          ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
          : Text(widget.label),
    );
  }
}

/// Opens the photo gallery. Large photos are made smaller before they are sent.
Future<XFile?> pickImage(BuildContext context) => context.read<ImagePicker>().pickImage(
  source: ImageSource.gallery,
  maxWidth: 1280,
  maxHeight: 1280,
  imageQuality: 85,
);
