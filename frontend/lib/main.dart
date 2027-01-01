import 'package:courseriver/config.dart';
import 'package:courseriver/providers/course_provider.dart';
import 'package:courseriver/providers/session_provider.dart';
import 'package:courseriver/screens/splash_screen.dart';
import 'package:courseriver/services/api_client.dart';
import 'package:courseriver/services/session_store.dart';
import 'package:courseriver/theme.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(CourseRiverApp(httpClient: http.Client()));
}

class CourseRiverApp extends StatelessWidget {
  const CourseRiverApp({required this.httpClient, this.imagePicker, super.key});

  final http.Client httpClient;

  /// Replaced in tests, which cannot open the phone's photo picker.
  final ImagePicker? imagePicker;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => imagePicker ?? ImagePicker()),
        Provider(create: (_) => ApiClient(httpClient, baseUrl: baseUrl)),
        ChangeNotifierProvider(
          create: (context) => SessionProvider(context.read(), SessionStore()),
        ),
        ChangeNotifierProvider(create: (context) => CourseProvider(context.read())),
      ],
      child: MaterialApp(
        title: 'CourseRiver',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const SplashScreen(),
      ),
    );
  }
}
