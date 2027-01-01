// Runs the real app against a local server with the demo data. See the README.
import 'package:courseriver/config.dart';
import 'package:courseriver/main.dart';
import 'package:courseriver/widgets/rating.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:integration_test/integration_test.dart';

/// Returns a demo picture, because a test cannot tap inside the phone's photo picker.
class _FakeImagePicker extends ImagePicker {
  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    final bytes = await http.readBytes(Uri.parse('$baseUrl/uploads/seed/flutter.jpg'));
    return XFile.fromData(bytes, name: 'cover.jpg');
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a user requests a course, and an admin accepts and deletes it', (tester) async {
    Future<void> waitFor(Finder finder) async {
      final end = DateTime.now().add(const Duration(seconds: 15));
      while (finder.evaluate().isEmpty) {
        if (DateTime.now().isAfter(end)) fail('Did not appear: $finder');
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();
    }

    Future<void> tap(Finder finder) async {
      await waitFor(finder);
      await tester.ensureVisible(finder.first);
      await tester.pumpAndSettle();
      await tester.tap(finder.first);
      await tester.pumpAndSettle();
    }

    Future<void> enter(String label, String text) =>
        tester.enterText(find.widgetWithText(TextFormField, label), text);

    Future<void> logIn(String email) async {
      await tap(find.widgetWithText(TextButton, 'Log in'));
      await enter('Email', email);
      await enter('Password', 'demo-pass-123');
      await tap(find.widgetWithText(FilledButton, 'Log in'));
      await waitFor(find.byTooltip('Profile'));
    }

    Future<void> openFromDrawer(String label) async {
      await tap(find.byTooltip('Open navigation menu'));
      await tap(find.text(label));
    }

    final courseName = 'Test Course ${DateTime.now().millisecondsSinceEpoch}';

    await tester.pumpWidget(
      CourseRiverApp(httpClient: http.Client(), imagePicker: _FakeImagePicker()),
    );
    await waitFor(find.text('Recently added'));

    await logIn('asha@courseriver.local');
    await openFromDrawer('Request a course');
    await waitFor(find.widgetWithText(TextFormField, 'Course name'));
    await enter('Course name', courseName);
    await enter('Channel name', 'Test Channel');
    await enter('Course description', 'Made by the integration test.');
    await enter('Course URL', 'https://example.com/course');
    await tap(find.byType(DropdownButtonFormField<String>));
    await tap(find.text('Flutter').last);
    await tap(find.text('Choose a course image'));
    await tap(find.text('Send request'));
    await waitFor(find.text('Recently added'));
    expect(find.text(courseName), findsNothing);
    await openFromDrawer('Log out');

    await logIn('admin@courseriver.local');
    await openFromDrawer('Admin panel');
    await tap(find.text('Requests'));
    await tap(find.byTooltip('Accept $courseName'));
    await tap(find.text('Current'));
    await tap(find.text(courseName));

    await waitFor(find.byType(StarInput));
    await tester.ensureVisible(find.byType(StarInput));
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getTopRight(find.byType(StarInput)) + const Offset(-6, 24));
    await tester.pumpAndSettle();
    await tap(find.text('Save rating'));
    await waitFor(find.text('You gave this course 5.0 stars'));
    await tester.enterText(find.byType(TextField), 'Works end to end.');
    await tap(find.text('Post comment'));
    await waitFor(find.text('Works end to end.'));

    await tester.pageBack();
    await tap(find.byTooltip('Delete $courseName'));
    await tap(find.text('Delete'));
    await waitFor(find.text('The Complete Dart & Flutter Course'));
    expect(find.text(courseName), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await openFromDrawer('Log out');
    await waitFor(find.widgetWithText(TextButton, 'Log in'));
  });
}
