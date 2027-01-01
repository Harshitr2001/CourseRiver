import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

typedef Reply = (int status, Map<String, Object?> body);

/// Stands in for the CourseRiver server. Answers by "METHOD /path" and keeps every request.
class FakeServer {
  FakeServer([Map<String, Reply> replies = const {}])
    : replies = {
        'GET /categories': ok([
          {'id': 'cat1', 'categoryName': 'Flutter', 'categoryPic': '/uploads/flutter.jpg'},
        ]),
        'GET /courses/recent': ok([course()]),
        'GET /courses/highest-rated': ok(const []),
        'GET /courses/trending': ok(const []),
        'GET /courses/c1': ok({...course(), 'comments': const <Object>[]}),
        ...replies,
      };

  final Map<String, Reply> replies;
  final List<http.Request> requests = [];

  late final http.Client client = MockClient((request) async {
    requests.add(request);
    final key = '${request.method} ${request.url.path.replaceFirst('/api', '')}';
    final (status, body) = replies[key] ?? (404, {'error': 'No fake reply for $key'});
    return http.Response.bytes(utf8.encode(jsonEncode(body)), status);
  });

  http.Request last(String method) => requests.lastWhere((request) => request.method == method);
}

Reply ok(Object data) => (200, {'data': data});

Map<String, Object?> course({String name = 'Your First Flutter App', double? myRating}) => {
  'id': 'c1',
  'courseName': name,
  'courseDescription': 'Learn widgets and state.',
  'coursePic': '/uploads/course.jpg',
  'channelName': 'docs.flutter.dev',
  'courseUrl': 'https://docs.flutter.dev',
  'isAccepted': true,
  'averageRating': 4.5,
  'ratingsCount': 2,
  'myRating': myRating,
};

Map<String, Object?> user({bool isAdmin = false}) => {
  'id': 'u1',
  'name': 'Asha',
  'email': 'asha@example.com',
  'isAdmin': isAdmin,
  'image': null,
};
