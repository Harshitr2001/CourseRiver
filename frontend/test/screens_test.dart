import 'dart:convert';

import 'package:courseriver/main.dart';
import 'package:courseriver/widgets/rating.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'fake_server.dart';

void main() {
  /// Starts the app on a phone-sized screen and waits for the splash screen to pass.
  Future<void> startApp(
    WidgetTester tester,
    FakeServer server, {
    Map<String, Object?>? savedUser,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    if (savedUser != null) server.replies['GET /auth/me'] = (200, {'user': savedUser});
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.withData({
      if (savedUser != null) ...{
        'session_token': 'saved-token',
        'session_user': jsonEncode(savedUser),
      },
    });

    await tester.pumpWidget(CourseRiverApp(httpClient: server.client));
    await tester.pumpAndSettle(const Duration(seconds: 1));
  }

  testWidgets('a visitor can browse but not rate', (tester) async {
    await startApp(tester, FakeServer());

    expect(find.text('Courses by tech stack'), findsOneWidget);
    expect(find.text('No course has been rated yet.'), findsOneWidget);

    await tester.tap(find.text('Your First Flutter App'));
    await tester.pumpAndSettle();
    expect(find.text('Log in to rate this course or leave a comment.'), findsOneWidget);
    expect(find.byType(StarInput), findsNothing);
  });

  testWidgets('only admins see the admin panel', (tester) async {
    for (final isAdmin in [false, true]) {
      await tester.pumpWidget(const SizedBox());
      await startApp(tester, FakeServer(), savedUser: user(isAdmin: isAdmin));
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      expect(find.text('Request a course'), findsOneWidget);
      expect(find.text('Admin panel'), isAdmin ? findsOneWidget : findsNothing);
    }
  });

  testWidgets('a session the server refuses is ended', (tester) async {
    final server = FakeServer();
    await startApp(tester, server, savedUser: user());
    expect(find.byTooltip('Profile'), findsOneWidget);

    server.replies['GET /courses/c1'] = (401, {'error': 'Please log in to continue.'});
    await tester.tap(find.text('Your First Flutter App'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Log in'), findsOneWidget);
  });

  testWidgets('a user rates a course in half stars', (tester) async {
    final server = FakeServer({'PUT /courses/c1/rating': ok(course())});
    await startApp(tester, server, savedUser: user());
    await tester.tap(find.text('Your First Flutter App'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(StarInput));

    // The left half of the fourth star.
    await tester.tapAt(tester.getTopLeft(find.byType(StarInput)) + const Offset(3 * 48 + 12, 24));
    await tester.pumpAndSettle();
    server.replies['GET /courses/c1'] = ok(course(myRating: 3.5));
    await tester.ensureVisible(find.text('Save rating'));
    await tester.tap(find.text('Save rating'));
    await tester.pumpAndSettle();

    expect(jsonDecode(server.last('PUT').body), {'rating': 3.5});
    expect(find.text('You gave this course 3.5 stars'), findsOneWidget);
  });

  testWidgets('a failed load can be retried', (tester) async {
    final server = FakeServer();
    final recent = server.replies['GET /courses/recent']!;
    server.replies['GET /courses/recent'] = (500, {'error': 'Broken'});
    await startApp(tester, server);
    expect(find.text('Your First Flutter App'), findsNothing);

    server.replies['GET /courses/recent'] = recent;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Your First Flutter App'), findsOneWidget);
  });

  testWidgets('search waits for a pause in typing and can find nothing', (tester) async {
    final server = FakeServer({
      'GET /courses': ok([course(name: 'JavaScript Guide')]),
    });
    await startApp(tester, server);
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'ja');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(find.byType(TextField), 'java');
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('JavaScript Guide'), findsOneWidget);
    final searches = server.requests.where((request) => request.url.path == '/api/courses');
    expect(searches.map((request) => request.url.queryParameters['search']), ['java']);

    server.replies['GET /courses'] = ok(const []);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('No courses match your search.'), findsOneWidget);
  });

  testWidgets('logging in to an unverified account asks for the code', (tester) async {
    final server = FakeServer({
      'POST /auth/login': (403, {'error': 'Please verify.', 'code': 'EMAIL_NOT_VERIFIED'}),
    });
    await startApp(tester, server);
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'new@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret-pass');
    await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Verify your account'), findsOneWidget);
  });
}
