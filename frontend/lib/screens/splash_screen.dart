import 'package:courseriver/providers/session_provider.dart';
import 'package:courseriver/screens/main_screen.dart';
import 'package:courseriver/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Shows the brand while the saved login is read.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _shortest = Duration(seconds: 1);
  static const _longest = Duration(seconds: 3);

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    // A slow server must not keep the user here: the login check can finish later.
    final session = context.read<SessionProvider>().restore().timeout(_longest, onTimeout: () {});
    await (session, Future<void>.delayed(_shortest)).wait;
    if (!mounted) return;
    await Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute<void>(builder: (_) => const MainScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Course River',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 38),
            ),
            Text(
              'Now Learn The Best !!',
              style: TextStyle(color: AppColors.lightTeal, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}
