import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../themes/color_resource.dart';
import 'custom_text.dart';

/// Labelled text field. Pass [errorText] to show a validation message under
/// the field and turn the border red.
class CustomTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hintText;
  final String? errorText;
  final IconData? icon;
  final bool readOnly;
  final bool isPassword;
  final TextInputType keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  const CustomTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.errorText,
    this.icon,
    this.readOnly = false,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.maxLength,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null;

    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(text: label, fontSize: 14, fontWeight: FontWeight.w700),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          readOnly: readOnly,
          obscureText: isPassword,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          textCapitalization: textCapitalization,
          maxLength: maxLength,
          inputFormatters: inputFormatters,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          style: GoogleFonts.manrope(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: readOnly
                ? ColorResource.secondaryText
                : ColorResource.primaryText,
          ),
          decoration: InputDecoration(
            counterText: '',
            hintText: hintText,
            hintStyle: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: ColorResource.lightText,
            ),
            prefixIcon: icon != null
                ? Icon(icon, color: ColorResource.secondaryText, size: 20)
                : null,
            filled: true,
            fillColor: readOnly ? ColorResource.greyFill : ColorResource.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            enabledBorder: border(
              hasError ? ColorResource.error : ColorResource.greyBorder,
            ),
            focusedBorder: border(
              hasError ? ColorResource.error : ColorResource.brandPrimary,
              1.5,
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          CustomText(
            text: errorText!,
            fontSize: 13,
            color: ColorResource.error,
          ),
        ],
      ],
    );
  }
}
