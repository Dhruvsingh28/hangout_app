import 'package:flutter/material.dart';
import 'package:hangout_project/core/utils/custom_widgets/global_skeleton.dart';
import 'package:hangout_project/core/utils/themes/color_resource.dart';

import 'hangouts_feed_grid.dart';

class HangoutsFeedSkeleton extends StatelessWidget {
  const HangoutsFeedSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return HangoutsFeedGrid(
      physics: const NeverScrollableScrollPhysics(),
      header: const Padding(
        padding: EdgeInsets.only(bottom: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GlobalSkeleton(width: 180, height: 22),
            SizedBox(height: 10),
            GlobalSkeleton(width: 230, height: 14),
          ],
        ),
      ),
      itemCount: 6,
      itemBuilder: (_, _) => const _CardSkeleton(),
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ColorResource.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColorResource.greyBorder),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GlobalSkeleton(
                width: 92,
                height: 26,
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
              GlobalSkeleton(
                width: 96,
                height: 26,
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
            ],
          ),
          SizedBox(height: 14),
          GlobalSkeleton(width: 220, height: 18),
          SizedBox(height: 12),
          GlobalSkeleton(width: 170, height: 14),
          SizedBox(height: 8),
          GlobalSkeleton(width: 200, height: 14),
          SizedBox(height: 16),
          GlobalSkeleton(width: double.infinity, height: 6),
          SizedBox(height: 22),
          GlobalSkeleton(
            width: double.infinity,
            height: 44,
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ],
      ),
    );
  }
}
