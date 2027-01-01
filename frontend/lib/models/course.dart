class Course {
  const Course({
    required this.id,
    required this.name,
    required this.description,
    required this.image,
    required this.channelName,
    required this.url,
    required this.isAccepted,
    required this.averageRating,
    required this.ratingsCount,
    this.myRating,
    this.comments = const [],
  });

  factory Course.fromJson(Map<String, dynamic> json) => Course(
    id: json['id'] as String,
    name: json['courseName'] as String,
    description: json['courseDescription'] as String,
    image: json['coursePic'] as String,
    channelName: json['channelName'] as String,
    url: json['courseUrl'] as String,
    isAccepted: json['isAccepted'] as bool,
    averageRating: (json['averageRating'] as num).toDouble(),
    ratingsCount: json['ratingsCount'] as int,
    myRating: (json['myRating'] as num?)?.toDouble(),
    comments: [
      for (final comment in json['comments'] as List<dynamic>? ?? const [])
        Comment.fromJson(comment as Map<String, dynamic>),
    ],
  );

  final String id;
  final String name;
  final String description;
  final String image;
  final String channelName;
  final String url;
  final bool isAccepted;
  final double averageRating;
  final int ratingsCount;

  /// The signed-in user's rating, or null when they have not rated the course.
  final double? myRating;

  /// Only filled in when a single course is loaded.
  final List<Comment> comments;
}

class Comment {
  const Comment({required this.id, required this.text, required this.author});

  factory Comment.fromJson(Map<String, dynamic> json) => Comment(
    id: json['id'] as String,
    text: json['commentedText'] as String,
    author: json['commentedBy'] as String,
  );

  final String id;
  final String text;
  final String author;
}

/// What a user fills in to add or request a course.
class CourseDraft {
  const CourseDraft({
    required this.name,
    required this.channelName,
    required this.description,
    required this.url,
    required this.categoryId,
  });

  final String name;
  final String channelName;
  final String description;
  final String url;
  final String categoryId;

  Map<String, String> toFields() => {
    'courseName': name,
    'channelName': channelName,
    'courseDescription': description,
    'courseUrl': url,
    'category': categoryId,
  };
}
