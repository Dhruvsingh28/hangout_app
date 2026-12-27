import 'package:flutter/material.dart';
import 'package:hangout_project/core/utils/custom_widgets/custom_app_button.dart';
import 'package:hangout_project/core/utils/custom_widgets/custom_text.dart';
import 'package:hangout_project/core/utils/themes/color_resource.dart';

/// Full-area message for the feed's empty and error states. It scrolls, so
/// pull-to-refresh keeps working when there is no list to pull on.
class FeedMessage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const FeedMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(32, 32, 32, 96),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(
                          color: ColorResource.brandSoft,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          icon,
                          size: 30,
                          color: ColorResource.brandPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      CustomText(
                        text: title,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      CustomText(
                        text: subtitle,
                        fontSize: 14,
                        color: ColorResource.secondaryText,
                        textAlign: TextAlign.center,
                      ),
                      if (actionLabel != null) ...[
                        const SizedBox(height: 20),
                        CustomAppButton(
                          label: actionLabel!,
                          width: 180,
                          height: 44,
                          fontSize: 15,
                          onPressed: onAction,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
