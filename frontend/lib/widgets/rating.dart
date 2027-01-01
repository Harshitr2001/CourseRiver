import 'package:courseriver/theme.dart';
import 'package:flutter/material.dart';

/// "4.5 (3 ratings)" next to a star, or "No ratings yet".
class RatingLabel extends StatelessWidget {
  const RatingLabel({required this.average, required this.count, this.short = false, super.key});

  final double average;
  final int count;

  /// Leaves out the word "ratings" where space is tight.
  final bool short;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 13, color: AppColors.muted);
    if (count == 0) return const Text('No ratings yet', style: style);

    final ratings = count == 1 ? '1 rating' : '$count ratings';
    return Semantics(
      label: '${average.toStringAsFixed(1)} out of 5 stars, $ratings',
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          children: [
            const WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Icon(Icons.star_rounded, size: 18, color: AppColors.star),
            ),
            TextSpan(
              text: ' ${average.toStringAsFixed(1)} ',
              style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink),
            ),
            TextSpan(text: short ? '($count)' : '($ratings)'),
          ],
        ),
        style: style,
        maxLines: 1,
      ),
    );
  }
}

/// Five stars to tap or drag across, in half-star steps.
class StarInput extends StatelessWidget {
  const StarInput({required this.value, required this.onChanged, super.key});

  static const _starSize = 48.0;
  static const _stars = 5;

  final double value;
  final ValueChanged<double> onChanged;

  void _select(double rating) => onChanged(rating.clamp(0.5, _stars.toDouble()));

  void _selectAt(Offset position) => _select((position.dx / _starSize * 2).ceil() / 2);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      slider: true,
      label: 'Your rating',
      value: '$value stars',
      increasedValue: '${(value + 0.5).clamp(0.5, _stars)} stars',
      decreasedValue: '${(value - 0.5).clamp(0.5, _stars)} stars',
      onIncrease: () => _select(value + 0.5),
      onDecrease: () => _select(value - 0.5),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (details) => _selectAt(details.localPosition),
        onHorizontalDragUpdate: (details) => _selectAt(details.localPosition),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var star = 1; star <= _stars; star++)
              Icon(
                value >= star
                    ? Icons.star_rounded
                    : value >= star - 0.5
                    ? Icons.star_half_rounded
                    : Icons.star_outline_rounded,
                size: _starSize,
                color: AppColors.star,
              ),
          ],
        ),
      ),
    );
  }
}
