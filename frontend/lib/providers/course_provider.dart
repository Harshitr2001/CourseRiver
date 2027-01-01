import 'package:courseriver/models/category.dart';
import 'package:courseriver/models/course.dart';
import 'package:courseriver/services/api_client.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:image_picker/image_picker.dart';

typedef HomeCourses = ({
  List<Category> categories,
  List<Course> recent,
  List<Course> highestRated,
  List<Course> trending,
});

/// Loads and changes courses. Listeners reload when [revision] goes up.
class CourseProvider extends ChangeNotifier {
  CourseProvider(this._api);

  final ApiClient _api;

  int _revision = 0;
  int get revision => _revision;

  Future<HomeCourses> home() async {
    final (categories, recent, highestRated, trending) =
        await (
          this.categories(),
          _list('/courses/recent'),
          _list('/courses/highest-rated'),
          _list('/courses/trending'),
        ).wait.onError<ParallelWaitError<Object?, Object?>>(
          (_, _) => throw const ApiException("Can't load the courses. Please try again."),
        );
    return (categories: categories, recent: recent, highestRated: highestRated, trending: trending);
  }

  Future<List<Category>> categories() async => [
    for (final json in _items(await _api.get('/categories'))) Category.fromJson(json),
  ];

  Future<List<Course>> all() => _list('/courses');

  Future<List<Course>> search(String text) => _list('/courses', {'search': text});

  Future<List<Course>> byCategory(String id) => _list('/courses', {'category': id});

  Future<List<Course>> ratedByMe() => _list('/courses/rated');

  Future<List<Course>> requests() => _list('/courses/requests');

  Future<Course> details(String id) async {
    final body = await _api.get('/courses/$id');
    return Course.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> add(CourseDraft draft, XFile image) =>
      _change(_api.postForm('/courses', draft.toFields(), image: image));

  Future<void> request(CourseDraft draft, XFile image) =>
      _change(_api.postForm('/courses/requests', draft.toFields(), image: image));

  Future<void> accept(String id) => _change(_api.put('/courses/$id/accept'));

  Future<void> delete(String id) => _change(_api.delete('/courses/$id'));

  Future<void> rate(String id, double rating) =>
      _change(_api.put('/courses/$id/rating', {'rating': rating}));

  Future<void> removeRating(String id) => _change(_api.delete('/courses/$id/rating'));

  Future<void> comment(String id, String text) =>
      _change(_api.post('/courses/$id/comments', {'commentedText': text}));

  Future<void> _change(Future<void> request) async {
    await request;
    _revision++;
    notifyListeners();
  }

  Future<List<Course>> _list(String path, [Map<String, String>? query]) async => [
    for (final json in _items(await _api.get(path, query))) Course.fromJson(json),
  ];

  List<Map<String, dynamic>> _items(Map<String, dynamic> body) =>
      (body['data'] as List<dynamic>).cast<Map<String, dynamic>>();
}
