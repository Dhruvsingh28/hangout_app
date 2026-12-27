import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../themes/color_resource.dart';

class CustomText extends StatelessWidget {
  final String text;
  final double fontSize;
  final FontWeight fontWeight;
  final Color color;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextStyle? customStyle;
  final double? height;
  final double? letterSpacing;

  const CustomText({
    super.key,
    required this.text,
    this.fontSize = 16,
    this.fontWeight = FontWeight.w400,
    this.color = ColorResource.primaryText,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.customStyle,
    this.height,
    this.letterSpacing,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      style:
          customStyle ??
          GoogleFonts.manrope(
            fontSize: fontSize,
            fontWeight: fontWeight,
            color: color,
            height: height ?? 1.4,
            letterSpacing: letterSpacing ?? -0.2,
          ),
    );
  }
}
