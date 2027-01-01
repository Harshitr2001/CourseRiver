import 'package:courseriver/providers/session_provider.dart';
import 'package:courseriver/screens/auth/reset_password_screen.dart';
import 'package:courseriver/screens/auth/signup_screen.dart';
import 'package:courseriver/screens/auth/verify_email_screen.dart';
import 'package:courseriver/services/api_client.dart';
import 'package:courseriver/utils/feedback.dart';
import 'package:courseriver/widgets/form_fields.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final session = context.read<SessionProvider>();
    final email = _email.text.trim();
    try {
      await session.login(email, _password.text);
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (error) {
      if (!mounted) return;
      showMessage(context, error.message, isError: true);
      if (error.code == 'EMAIL_NOT_VERIFIED') _open(VerifyEmailScreen(email: email));
    }
  }

  void _open(Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Course River')),
      body: FormPage(
        formKey: _formKey,
        children: [
          Text(
            'Log in',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          EmailField(_email),
          PasswordField(_password),
          SubmitButton(label: 'Log in', onPressed: _login),
          TextButton(
            onPressed: () => _open(const ResetPasswordScreen()),
            child: const Text('Forgot your password?'),
          ),
          TextButton(
            onPressed: () => Navigator.of(
              context,
            ).pushReplacement(MaterialPageRoute<void>(builder: (_) => const SignupScreen())),
            child: const Text('New here? Sign up'),
          ),
        ],
      ),
    );
  }
}
