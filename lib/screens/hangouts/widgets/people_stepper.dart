import 'package:flutter/material.dart';
import 'package:hangout_project/core/utils/custom_widgets/custom_text.dart';
import 'package:hangout_project/core/utils/themes/color_resource.dart';

class PeopleStepper extends StatelessWidget {
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const PeopleStepper({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepButton(
          icon: Icons.remove_rounded,
          tooltip: 'Fewer people',
          onTap: value > min ? () => onChanged(value - 1) : null,
        ),
        SizedBox(
          width: 48,
          child: CustomText(
            text: '$value',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            textAlign: TextAlign.center,
          ),
        ),
        _StepButton(
          icon: Icons.add_rounded,
          tooltip: 'More people',
          onTap: value < max ? () => onChanged(value + 1) : null,
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  const _StepButton({required this.icon, required this.tooltip, this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: enabled ? ColorResource.white : ColorResource.greyFill,
        shape: const CircleBorder(
          side: BorderSide(color: ColorResource.greyBorder),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              icon,
              size: 20,
              color: enabled
                  ? ColorResource.primaryText
                  : ColorResource.lightText,
            ),
          ),
        ),
      ),
    );
  }
}
