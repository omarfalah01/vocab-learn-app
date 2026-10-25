import 'package:flutter/material.dart';

const kStarAsset = 'assets/images/star.png';
const kStarYellow = Color(0xFFFFC800);

/// Level star from [kStarAsset]. Earned stars are tinted gold; unearned are dimmed.
class LevelStarIcon extends StatelessWidget {
  final double size;
  final bool earned;

  const LevelStarIcon({
    super.key,
    required this.size,
    required this.earned,
  });

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final tint = earned
        ? kStarYellow
        : Theme.of(context).dividerColor.withValues(alpha: 0.35);

    // Tint + fade via the image color filter directly — avoids extra
    // ColorFiltered/Opacity layers, and cacheWidth decodes at display size.
    return Image.asset(
      kStarAsset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      color: tint,
      colorBlendMode: BlendMode.srcIn,
      cacheWidth: (size * dpr).round(),
    );
  }
}
