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
    final image = Image.asset(
      kStarAsset,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );

    return ColorFiltered(
      colorFilter: ColorFilter.mode(
        earned ? kStarYellow : Theme.of(context).dividerColor,
        BlendMode.srcIn,
      ),
      child: Opacity(opacity: earned ? 1 : 0.35, child: image),
    );
  }
}
