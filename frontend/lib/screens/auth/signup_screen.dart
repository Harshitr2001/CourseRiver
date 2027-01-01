import 'dart:async';

import 'package:courseriver/providers/session_provider.dart';
import 'package:courseriver/screens/auth/login_screen.dart';
import 'package:courseriver/screens/auth/verify_email_screen.dart';
import 'package:courseriver/utils/feedback.dart';
import 'package:courseriver/utils/validators.dart';
import 'package:courseriver/widgets/form_fields.dart';
import 'package:courseriver/widgets/picked_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  XFile? _image;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _chooseImage() async {
    final image = await pickImage(context);
    if (image != null && mounted) setState(() => _image = image);
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;
    final session = context.read<SessionProvider>();
    final email = _email.text.trim();
    await tryAction(context, () async {
      final message = await session.signup(
        name: _name.text.trim(),
        email: email,
        password: _password.text,
        image: _image,
      );
      if (!mounted) return;
      showMessage(context, message);
      unawaited(
        Navigator.of(
          context,
        ).pushReplacement(MaterialPageRoute<void>(builder: (_) => VerifyEmailScreen(email: email))),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final image = _image;
    return Scaffold(
      appBar: AppBar(title: const Text('Course River')),
      body: FormPage(
        formKey: _formKey,
        children: [
          Text(
            'Sign up',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          if (image != null)
            Center(
              child: ClipOval(child: SizedBox.square(dimension: 112, child: PickedImage(image))),
            ),
          TextFormField(
            controller: _name,
            maxLength: 60,
            decoration: const InputDecoration(labelText: 'Name', counterText: ''),
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
            validator: requireText('Name'),
          ),
          EmailField(_email),
          PasswordField(_password, isNew: true),
          OutlinedButton.icon(
            onPressed: _chooseImage,
            icon: const Icon(Icons.add_a_photo_outlined),
            label: Text(image == null ? 'Add a picture (optional)' : 'Choose another picture'),
          ),
          SubmitButton(label: 'Sign up', onPressed: _signup),
          TextButton(
            onPressed: () => Navigator.of(
              context,
            ).pushReplacement(MaterialPageRoute<void>(builder: (_) => const LoginScreen())),
            child: const Text('Already have an account? Log in'),
          ),
        ],
      ),
    );
  }
}
