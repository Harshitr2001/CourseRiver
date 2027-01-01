import 'dart:async';

import 'package:courseriver/providers/session_provider.dart';
import 'package:courseriver/screens/auth/login_screen.dart';
import 'package:courseriver/utils/feedback.dart';
import 'package:courseriver/widgets/form_fields.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({required this.email, super.key});

  final String email;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;
    final session = context.read<SessionProvider>();
    await tryAction(context, () async {
      final message = await session.verifyEmail(widget.email, _code.text);
      if (!mounted) return;
      showMessage(context, message);
      final navigator = Navigator.of(context)..popUntil((route) => route.isFirst);
      unawaited(navigator.push(MaterialPageRoute<void>(builder: (_) => const LoginScreen())));
    });
  }

  Future<void> _resend() async {
    final session = context.read<SessionProvider>();
    await tryAction(context, () async {
      final message = await session.resendCode(widget.email);
      if (mounted) showMessage(context, message);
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
            'Verify your account',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text('Enter the code we sent to ${widget.email}.', textAlign: TextAlign.center),
          CodeField(_code),
          SubmitButton(label: 'Verify', onPressed: _verify),
          TextButton(onPressed: _resend, child: const Text('Send a new code')),
        ],
      ),
    );
  }
}
