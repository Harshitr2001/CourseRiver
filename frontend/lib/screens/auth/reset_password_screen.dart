import 'package:courseriver/providers/session_provider.dart';
import 'package:courseriver/utils/feedback.dart';
import 'package:courseriver/utils/validators.dart';
import 'package:courseriver/widgets/form_fields.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Asks for the email first, then for the code sent to it and a new password.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _repeatedPassword = TextEditingController();
  bool _isCodeSent = false;

  @override
  void dispose() {
    for (final controller in [_email, _code, _password, _repeatedPassword]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (validateEmail(_email.text) case final error?) {
      showMessage(context, error, isError: true);
      return;
    }
    final session = context.read<SessionProvider>();
    await tryAction(context, () async {
      final message = await session.sendResetCode(_email.text.trim());
      if (!mounted) return;
      showMessage(context, message);
      setState(() => _isCodeSent = true);
    });
  }

  Future<void> _reset() async {
    if (!_formKey.currentState!.validate()) return;
    final session = context.read<SessionProvider>();
    await tryAction(context, () async {
      final message = await session.resetPassword(_email.text.trim(), _code.text, _password.text);
      if (!mounted) return;
      showMessage(context, message);
      Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Course River')),
      body: FormPage(
        formKey: _formKey,
        children: [
          Text(
            'Reset password',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          EmailField(_email),
          if (!_isCodeSent)
            SubmitButton(label: 'Send code', onPressed: _sendCode)
          else ...[
            CodeField(_code),
            PasswordField(_password, label: 'New password', isNew: true),
            PasswordField(
              _repeatedPassword,
              label: 'Repeat the new password',
              isNew: true,
              validator: (value) =>
                  value == _password.text ? null : 'The two passwords are not the same.',
            ),
            SubmitButton(label: 'Change password', onPressed: _reset),
            TextButton(onPressed: _sendCode, child: const Text('Send a new code')),
          ],
        ],
      ),
    );
  }
}
