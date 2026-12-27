import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hangout_project/core/config/app_providers.dart';
import 'package:hangout_project/core/utils/custom_widgets/custom_app_bar.dart';
import 'package:hangout_project/core/utils/custom_widgets/custom_text.dart';
import 'package:hangout_project/core/utils/custom_widgets/global_toast.dart';
import 'package:hangout_project/core/utils/custom_widgets/navigation_helper.dart';
import 'package:hangout_project/core/utils/themes/color_resource.dart';

import '../hangouts_viewModel/hangouts_view_model.dart';
import '../model/hangout_exception.dart';
import '../model/hangout_model.dart';
import '../model/hangout_rules.dart';
import '../widgets/feed_message.dart';
import '../widgets/hangout_card.dart';
import '../widgets/hangouts_feed_grid.dart';
import '../widgets/hangouts_feed_skeleton.dart';
import 'create_hangout_view.dart';

class HangoutsView extends ConsumerWidget {
  const HangoutsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(upcomingHangoutsProvider);

    return Scaffold(
      backgroundColor: ColorResource.scaffoldBg,
      appBar: const CustomAppBar(
        title: 'Hangouts',
        isBack: false,
        centerTitle: false,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreate(context),
        icon: const Icon(Icons.add_rounded),
        label: const CustomText(
          text: 'Start a hangout',
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: ColorResource.onBrandText,
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: feed.when(
          loading: () => const HangoutsFeedSkeleton(),
          error: (_, _) => FeedMessage(
            icon: Icons.cloud_off_rounded,
            title: "Couldn't load hangouts",
            subtitle: 'Something went wrong on our side. Give it another go.',
            actionLabel: 'Try again',
            onAction: () => ref.invalidate(hangoutsViewModelProvider),
          ),
          data: (hangouts) => RefreshIndicator(
            color: ColorResource.brandPrimary,
            onRefresh: () =>
                ref.read(hangoutsViewModelProvider.notifier).refresh(),
            child: hangouts.isEmpty
                ? FeedMessage(
                    icon: Icons.local_cafe_outlined,
                    title: 'Nothing happening right now',
                    subtitle: 'Be the one who starts something. It takes a few seconds.',
                    actionLabel: 'Start a hangout',
                    onAction: () => _openCreate(context),
                  )
                : _buildFeed(ref, hangouts),
          ),
        ),
      ),
    );
  }

  Widget _buildFeed(WidgetRef ref, List<Hangout> hangouts) {
    final now = ref.watch(nowProvider);
    final userId = ref.watch(currentUserProvider).id;
    final viewModel = ref.read(hangoutsViewModelProvider.notifier);

    return HangoutsFeedGrid(
      physics: const AlwaysScrollableScrollPhysics(),
      header: _FeedHeader(count: hangouts.length),
      itemCount: hangouts.length,
      itemBuilder: (context, index) {
        final hangout = hangouts[index];
        return HangoutCard(
          key: ValueKey(hangout.id),
          hangout: hangout,
          now: now,
          currentUserId: userId,
          onJoin: () => _run(() => viewModel.join(hangout.id)),
          onLeave: () => _run(() => viewModel.leave(hangout.id)),
        );
      },
    );
  }

  /// The card has already changed by the time this awaits; all that is left
  /// is to say why if the change didn't stick.
  Future<void> _run(Future<void> Function() action) async {
    HapticFeedback.selectionClick();
    try {
      await action();
    } on HangoutException catch (e) {
      GlobalToast.show(message: e.message, type: ToastType.warning);
    } catch (_) {
      GlobalToast.somethingWentWrong();
    }
  }

  void _openCreate(BuildContext context) {
    navSlideFromBottom(context, const CreateHangoutView());
  }
}

class _FeedHeader extends StatelessWidget {
  final int count;

  const _FeedHeader({required this.count});

  @override
  Widget build(BuildContext context) {
    final hours = HangoutRules.feedWindow.inHours;
    final hangouts = count == 1 ? '1 hangout' : '$count hangouts';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CustomText(
            text: 'Happening soon',
            fontSize: 22,
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
          const SizedBox(height: 4),
          CustomText(
            text: '$hangouts on campus in the next $hours hours',
            fontSize: 14,
            color: ColorResource.secondaryText,
          ),
        ],
      ),
    );
  }
}
