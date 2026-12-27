import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hangout_project/core/config/app_providers.dart';

import '../hangouts_repo/hangouts_repository.dart';
import '../hangouts_repo/local_hangouts_repository.dart';
import '../model/hangout_draft.dart';
import '../model/hangout_exception.dart';
import '../model/hangout_model.dart';
import '../model/hangout_rules.dart';

final hangoutsRepositoryProvider = Provider<HangoutsRepository>((ref) {
  return LocalHangoutsRepository(
    ref.watch(sharedPreferencesProvider),
    clock: ref.watch(clockProvider),
  );
});

final hangoutsViewModelProvider =
    AsyncNotifierProvider<HangoutsViewModel, List<Hangout>>(
      HangoutsViewModel.new,
    );

/// The current time, refreshed every 30 seconds while something is listening.
/// Keeps the "in 12 min" labels honest and lets hangouts drop off the feed
/// when they start, without anyone pulling to refresh.
final nowProvider = NotifierProvider.autoDispose<NowTicker, DateTime>(
  NowTicker.new,
);

/// What the feed shows: not started yet, and starting within the feed window.
final upcomingHangoutsProvider =
    Provider.autoDispose<AsyncValue<List<Hangout>>>((ref) {
      final now = ref.watch(nowProvider);
      final windowEnd = now.add(HangoutRules.feedWindow);

      return ref.watch(hangoutsViewModelProvider).whenData((hangouts) {
        return [
          for (final hangout in hangouts)
            if (!hangout.hasStarted(now) &&
                !hangout.startsAt.isAfter(windowEnd))
              hangout,
        ];
      });
    });

class HangoutsViewModel extends AsyncNotifier<List<Hangout>> {
  /// Hangouts with a join/leave still being saved. A second tap on the same
  /// card is ignored until the first one settles.
  final Set<String> _saving = {};

  HangoutsRepository get _repository => ref.read(hangoutsRepositoryProvider);
  String get _userId => ref.read(currentUserProvider).id;

  @override
  Future<List<Hangout>> build() {
    return ref.watch(hangoutsRepositoryProvider).fetchHangouts();
  }

  Future<void> refresh() async {
    final result = await AsyncValue.guard(_repository.fetchHangouts);
    if (ref.mounted) state = result;
  }

  Future<void> join(String hangoutId) {
    final now = ref.read(clockProvider)();
    return _change(
      hangoutId,
      apply: (hangout) => hangout.join(_userId, now: now),
      save: () => _repository.joinHangout(hangoutId, _userId),
    );
  }

  Future<void> leave(String hangoutId) {
    return _change(
      hangoutId,
      apply: (hangout) => hangout.leave(_userId),
      save: () => _repository.leaveHangout(hangoutId, _userId),
    );
  }

  Future<Hangout> create(HangoutDraft draft) async {
    final host = ref.read(currentUserProvider);
    final created = await _repository.createHangout(draft, host);
    if (ref.mounted) {
      state = AsyncData([...?state.value, created]..sort(Hangout.byStartTime));
    }
    return created;
  }

  /// Updates the list first and saves second, so the spots count moves the
  /// moment the button is tapped. If the rules reject the change nothing is
  /// touched; if the save fails the hangout goes back to how it was. Either
  /// way the error is rethrown for the screen to show.
  Future<void> _change(
    String hangoutId, {
    required Hangout Function(Hangout hangout) apply,
    required Future<Hangout> Function() save,
  }) async {
    final hangouts = state.value;
    if (hangouts == null || _saving.contains(hangoutId)) return;

    final index = hangouts.indexWhere((h) => h.id == hangoutId);
    if (index == -1) throw const HangoutException(HangoutError.notFound);

    final before = hangouts[index];
    final after = apply(before);

    _saving.add(hangoutId);
    _put(after);
    try {
      final saved = await save();
      if (ref.mounted) _put(saved);
    } catch (_) {
      if (ref.mounted) _put(before);
      rethrow;
    } finally {
      _saving.remove(hangoutId);
    }
  }

  void _put(Hangout hangout) {
    state = AsyncData([
      for (final existing in state.value ?? const <Hangout>[])
        existing.id == hangout.id ? hangout : existing,
    ]);
  }
}

class NowTicker extends Notifier<DateTime> {
  static const Duration interval = Duration(seconds: 30);

  @override
  DateTime build() {
    final clock = ref.watch(clockProvider);
    final timer = Timer.periodic(interval, (_) => state = clock());
    ref.onDispose(timer.cancel);
    return clock();
  }
}
