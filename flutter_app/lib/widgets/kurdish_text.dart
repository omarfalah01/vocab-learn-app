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

  // Created once — building a GoogleFonts style on every rebuild is wasteful
  // in hot paths (match tiles, chat bubbles, lesson cards).
  static final TextStyle _kurdishFont =
      GoogleFonts.vazirmatn(fontWeight: FontWeight.w600);
  static final TextStyle _exampleFont = GoogleFonts.vazirmatn();

  @override
  Widget build(BuildContext context) {
    if (kurdishText.isEmpty) return const SizedBox.shrink();

    final base = style ?? Theme.of(context).textTheme.bodyLarge ?? const TextStyle();

    final effectiveStyle = isExample
        ? base.merge(_exampleFont).copyWith(color: AppColors.textSecondary)
        : base.merge(_kurdishFont).copyWith(
            color: AppColors.kurdish, fontWeight: FontWeight.w600);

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
