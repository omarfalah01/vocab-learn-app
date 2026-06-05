import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

/// Renders Kurdish (Sorani) text right-to-left with Vazirmatn font.
///
/// Primary usage: word translation → teal accent colour, semi-bold
/// [isExample] usage: example sentence → lighter secondary colour
class KurdishText extends StatelessWidget {
  final String kurdishText;
  final TextStyle? style;
  final bool isExample;
  final TextAlign? textAlign;

  const KurdishText({
    super.key,
    required this.kurdishText,
    this.style,
    this.isExample = false,
    this.textAlign,
  });

  @override
  Widget build(BuildContext context) {
    if (kurdishText.isEmpty) return const SizedBox.shrink();

    final base = style ?? Theme.of(context).textTheme.bodyLarge ?? const TextStyle();

    final effectiveStyle = GoogleFonts.vazirmatn(
      textStyle: isExample
          ? base.copyWith(color: AppColors.textSecondary)
          : base.copyWith(color: AppColors.kurdish, fontWeight: FontWeight.w600),
    );

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Text(
        kurdishText,
        style: effectiveStyle,
        textAlign: textAlign ?? TextAlign.right,
      ),
    );
  }
}
