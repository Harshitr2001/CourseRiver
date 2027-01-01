class Category {
  const Category({required this.id, required this.name, required this.image});

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: json['id'] as String,
    name: json['categoryName'] as String,
    image: json['categoryPic'] as String,
  );

  final String id;
  final String name;
  final String image;
}
