import 'package:courseriver/config.dart';
import 'package:courseriver/theme.dart';
import 'package:flutter/material.dart';

/// A picture from the server, with a plain tile while it loads or when it fails.
class AppImage extends StatelessWidget {
  const AppImage(this.image, {super.key});

  final String image;

  @override
  Widget build(BuildContext context) {
    const placeholder = ColoredBox(
      color: AppColors.border,
      child: Center(child: Icon(Icons.image_outlined, color: AppColors.muted)),
    );
    return Image.network(
      imageAddress(image),
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      loadingBuilder: (_, child, progress) => progress == null ? child : placeholder,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}

/// A user's picture, or the first letter of their name.
class UserAvatar extends StatelessWidget {
  const UserAvatar({required this.name, this.image, this.radius = 20, super.key});

  final String name;
  final String? image;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final image = this.image;
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.teal,
      foregroundImage: image == null ? null : NetworkImage(imageAddress(image)),
      onForegroundImageError: image == null ? null : (_, _) {},
      child: Text(
        name.characters.first.toUpperCase(),
        style: TextStyle(fontSize: radius * 0.9, color: Colors.white, fontWeight: FontWeight.w600),
      ),
    );
  }
}
