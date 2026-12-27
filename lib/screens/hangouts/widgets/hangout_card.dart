import 'package:flutter/material.dart';
import 'package:hangout_project/core/utils/custom_widgets/custom_app_button.dart';
import 'package:hangout_project/core/utils/custom_widgets/custom_text.dart';
import 'package:hangout_project/core/utils/helper_functions/time_utils.dart';
import 'package:hangout_project/core/utils/themes/color_resource.dart';

import '../model/hangout_model.dart';

class HangoutCard extends StatelessWidget {
  final Hangout hangout;
  final DateTime now;
  final String currentUserId;
  final VoidCallback onJoin;
  final VoidCallback onLeave;

  const HangoutCard({
    super.key,
    required this.hangout,
    required this.now,
    required this.currentUserId,
    required this.onJoin,
    required this.onLeave,
  });

  @override
  Widget build(BuildContext context) {
    final isGoing = hangout.hasJoined(currentUserId);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ColorResource.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isGoing
              ? ColorResource.brandPrimary.withValues(alpha: 0.4)
              : ColorResource.greyBorder,
        ),
        boxShadow: const [
          BoxShadow(
            color: ColorResource.shadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      // In a grid row the card is stretched to its neighbour's height;
      // spaceBetween then keeps every action pinned to the bottom edge.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildDetails(),
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: _buildAction(isGoing),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetails() {
    final host = hangout.isHost(currentUserId) ? 'you' : hangout.hostName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              _Tag(
                icon: Icons.bolt_rounded,
                label: TimeUtils.startsIn(hangout.startsAt.difference(now)),
                background: ColorResource.brandSoft,
                foreground: ColorResource.brandDark,
              ),
              _SpotsTag(hangout: hangout),
            ],
          ),
        ),
        const SizedBox(height: 12),
        CustomText(
          text: hangout.title,
          fontSize: 17,
          fontWeight: FontWeight.w700,
          height: 1.3,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        _MetaRow(icon: Icons.place_outlined, text: hangout.place),
        const SizedBox(height: 4),
        _MetaRow(
          icon: Icons.schedule_rounded,
          text: '${TimeUtils.clock(hangout.startsAt)} · Hosted by $host',
        ),
        const SizedBox(height: 14),
        _GoingBar(hangout: hangout),
      ],
    );
  }

  Widget _buildAction(bool isGoing) {
    if (hangout.isHost(currentUserId)) {
      return const _Status(
        icon: Icons.star_rounded,
        color: ColorResource.brandPrimary,
        text: "You're hosting",
      );
    }

    if (isGoing) {
      return Row(
        children: [
          const Expanded(
            child: _Status(
              icon: Icons.check_circle_rounded,
              color: ColorResource.success,
              text: "You're in",
            ),
          ),
          const SizedBox(width: 12),
          CustomAppButton(
            label: 'Leave',
            width: 104,
            height: 40,
            fontSize: 14,
            isOutlined: true,
            textColor: ColorResource.secondaryText,
            borderColor: ColorResource.greyBorder,
            onPressed: onLeave,
          ),
        ],
      );
    }

    return CustomAppButton(
      label: hangout.isFull ? 'Full' : 'Join',
      height: 44,
      fontSize: 15,
      onPressed: hangout.isFull ? null : onJoin,
    );
  }
}

class _SpotsTag extends StatelessWidget {
  final Hangout hangout;

  const _SpotsTag({required this.hangout});

  @override
  Widget build(BuildContext context) {
    final spots = hangout.spotsLeft;

    if (spots == 0) {
      return const _Tag(
        label: 'Full',
        background: ColorResource.greyFill,
        foreground: ColorResource.secondaryText,
      );
    }
    if (spots == 1) {
      return const _Tag(
        label: 'Last spot',
        background: ColorResource.warningSoft,
        foreground: ColorResource.warning,
      );
    }
    return _Tag(
      label: '$spots spots left',
      background: ColorResource.successSoft,
      foreground: ColorResource.success,
    );
  }
}

class _Tag extends StatelessWidget {
  final IconData? icon;
  final String label;
  final Color background;
  final Color foreground;

  const _Tag({
    this.icon,
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: foreground),
            const SizedBox(width: 3),
          ],
          CustomText(
            text: label,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: foreground,
            height: 1.2,
          ),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: ColorResource.secondaryText),
        const SizedBox(width: 6),
        Expanded(
          child: CustomText(
            text: text,
            fontSize: 14,
            color: ColorResource.secondaryText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// "3 of 5 going" with a bar that eases to its new width on join/leave.
class _GoingBar extends StatelessWidget {
  final Hangout hangout;

  const _GoingBar({required this.hangout});

  @override
  Widget build(BuildContext context) {
    final filled = (hangout.goingCount / hangout.maxPeople).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween<double>(end: filled),
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          builder: (context, value, _) {
            return Container(
              height: 6,
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: ColorResource.greyFill,
                borderRadius: BorderRadius.circular(3),
              ),
              child: FractionallySizedBox(
                widthFactor: value,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: hangout.isFull
                        ? ColorResource.lightText
                        : ColorResource.brandPrimary,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 6),
        CustomText(
          text: '${hangout.goingCount} of ${hangout.maxPeople} going',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: ColorResource.secondaryText,
        ),
      ],
    );
  }
}

class _Status extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _Status({required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Flexible(
          child: CustomText(
            text: text,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
