import 'package:flutter/material.dart';
import 'package:hangout_project/core/utils/custom_widgets/custom_text.dart';
import 'package:hangout_project/core/utils/themes/color_resource.dart';

/// Single-select pill used for the start time presets.
class OptionChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  const OptionChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = selected
        ? ColorResource.onBrandText
        : ColorResource.primaryText;
    final radius = BorderRadius.circular(24);

    return Material(
      color: selected ? ColorResource.brandPrimary : ColorResource.white,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: selected
              ? ColorResource.brandPrimary
              : ColorResource.greyBorder,
        ),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: foreground),
                const SizedBox(width: 6),
              ],
              CustomText(
                text: label,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: foreground,
                height: 1.2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
