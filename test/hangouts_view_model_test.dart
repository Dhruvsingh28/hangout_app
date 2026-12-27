import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hangout_project/core/config/app_providers.dart';
import 'package:hangout_project/screens/hangouts/hangouts_viewModel/hangouts_view_model.dart';
import 'package:hangout_project/screens/hangouts/model/hangout_draft.dart';
import 'package:hangout_project/screens/hangouts/model/hangout_exception.dart';
import 'package:hangout_project/screens/hangouts/model/hangout_model.dart';

import 'helpers.dart';

void main() {
  late FakeHangoutsRepository repository;
  late ProviderContainer container;

  Future<HangoutsViewModel> load(List<Hangout> hangouts) async {
    repository = FakeHangoutsRepository(hangouts);
    container = ProviderContainer.test(
      overrides: [
        hangoutsRepositoryProvider.overrideWithValue(repository),
        clockProvider.overrideWithValue(() => now),
        currentUserProvider.overrideWithValue(me),
      ],
    );
    container.listen(hangoutsViewModelProvider, (_, _) {});
    await container.read(hangoutsViewModelProvider.future);
    return container.read(hangoutsViewModelProvider.notifier);
  }

  Hangout shown(String id) {
    return container
        .read(hangoutsViewModelProvider)
        .requireValue
        .firstWhere((h) => h.id == id);
  }

  test('join updates spots left before the save has finished', () async {
    final viewModel = await load([hangout(maxPeople: 4)]);
    repository.hold = Completer<void>();

    final joining = viewModel.join('h1');

    expect(shown('h1').spotsLeft, 2);
    expect(shown('h1').hasJoined(me.id), isTrue);

    repository.hold!.complete();
    await joining;
    expect(shown('h1').spotsLeft, 2);
  });

  test('leave gives the spot back straight away', () async {
    final viewModel = await load([
      hangout(maxPeople: 2, going: ['u_host', me.id]),
    ]);
    repository.hold = Completer<void>();

    final leaving = viewModel.leave('h1');

    expect(shown('h1').spotsLeft, 1);
    expect(shown('h1').hasJoined(me.id), isFalse);

    repository.hold!.complete();
    await leaving;
  });

  test('a full hangout cannot be joined and nothing is saved', () async {
    final viewModel = await load([
      hangout(maxPeople: 2, going: ['u_host', 'u_a']),
    ]);

    await expectLater(
      viewModel.join('h1'),
      throwsA(
        isA<HangoutException>().having(
          (e) => e.error,
          'error',
          HangoutError.full,
        ),
      ),
    );

    expect(shown('h1').hasJoined(me.id), isFalse);
    expect(repository.saves, 0);
  });

  test('join is undone when the save is refused', () async {
    // Someone else took the last spot between our fetch and our tap.
    final viewModel = await load([hangout(maxPeople: 2)]);
    repository.failWith = const HangoutException(HangoutError.full);

    await expectLater(viewModel.join('h1'), throwsA(isA<HangoutException>()));

    expect(shown('h1').hasJoined(me.id), isFalse);
    expect(shown('h1').spotsLeft, 1);
  });

  test('a second tap while the first is saving is ignored', () async {
    final viewModel = await load([hangout(maxPeople: 4)]);
    repository.hold = Completer<void>();

    final first = viewModel.join('h1');
    final second = viewModel.leave('h1');

    repository.hold!.complete();
    await Future.wait([first, second]);

    expect(repository.saves, 1);
    expect(shown('h1').hasJoined(me.id), isTrue);
  });

  test('joining one hangout leaves the others alone', () async {
    final viewModel = await load([
      hangout(id: 'h1'),
      hangout(id: 'h2', startsIn: const Duration(hours: 1)),
    ]);

    await viewModel.join('h1');

    expect(shown('h1').hasJoined(me.id), isTrue);
    expect(shown('h2').hasJoined(me.id), isFalse);
  });

  test(
    'a new hangout has its host in it and is slotted in by start time',
    () async {
      final viewModel = await load([
        hangout(id: 'h1', startsIn: const Duration(minutes: 20)),
        hangout(id: 'h2', startsIn: const Duration(hours: 2)),
      ]);

      final created = await viewModel.create(
        HangoutDraft(
          title: 'Badminton',
          place: 'Court 2',
          startsAt: now.add(const Duration(hours: 1)),
          maxPeople: 4,
        ),
      );

      final ids = container
          .read(hangoutsViewModelProvider)
          .requireValue
          .map((h) => h.id);
      expect(ids, ['h1', created.id, 'h2']);
      expect(created.isHost(me.id), isTrue);
      expect(created.spotsLeft, 3);
    },
  );

  test(
    'the feed only shows hangouts starting within the next 6 hours',
    () async {
      await load([
        hangout(id: 'started', startsIn: const Duration(minutes: -5)),
        hangout(id: 'soon', startsIn: const Duration(minutes: 20)),
        hangout(id: 'tonight', startsIn: const Duration(hours: 6)),
        hangout(id: 'tomorrow', startsIn: const Duration(hours: 20)),
      ]);

      final feed = container.read(upcomingHangoutsProvider).requireValue;

      expect(feed.map((h) => h.id), ['soon', 'tonight']);
    },
  );
}
