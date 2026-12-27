import 'package:flutter/material.dart';

import '../themes/color_resource.dart';
import 'custom_text.dart';

class CustomAppButton extends StatelessWidget {
  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final Color? textColor;
  final Color? borderColor;
  final Color? buttonColor;

  /// Fills the available width when null.
  final double? width;
  final double height;
  final double borderRadius;
  final double fontSize;
  final FontWeight fontWeight;
  final bool isOutlined;
  final IconData? icon;
  final bool isLoading;

  const CustomAppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.textColor,
    this.borderColor,
    this.buttonColor,
    this.width,
    this.height = 48,
    this.borderRadius = 12,
    this.fontSize = 16,
    this.fontWeight = FontWeight.w700,
    this.isOutlined = false,
    this.icon,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveButtonColor = buttonColor ?? ColorResource.brandPrimary;
    final enabled = onPressed != null || isLoading;
    final effectiveTextColor = !enabled
        ? ColorResource.secondaryText
        : isOutlined
        ? (textColor ?? ColorResource.brandPrimary)
        : (textColor ?? ColorResource.onBrandText);

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: isOutlined
              ? Colors.transparent
              : effectiveButtonColor,
          // Loading keeps the full colour behind the spinner; a disabled
          // button drops to a neutral fill.
          disabledBackgroundColor: isOutlined
              ? Colors.transparent
              : (isLoading ? effectiveButtonColor : ColorResource.greyFill),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          side: isOutlined
              ? BorderSide(
                  color: borderColor ?? effectiveButtonColor,
                  width: 1.5,
                )
              : BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          elevation: 0,
        ),
        child: isLoading
            ? SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: effectiveTextColor,
                  strokeWidth: 2,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: effectiveTextColor, size: 18),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: CustomText(
                      text: label,
                      fontSize: fontSize,
                      fontWeight: fontWeight,
                      color: effectiveTextColor,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
