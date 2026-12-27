import 'package:flutter_test/flutter_test.dart';
import 'package:hangout_project/screens/hangouts/hangouts_repo/local_hangouts_repository.dart';
import 'package:hangout_project/screens/hangouts/model/hangout_draft.dart';
import 'package:hangout_project/screens/hangouts/model/hangout_exception.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  late SharedPreferences prefs;

  LocalHangoutsRepository repository({DateTime? at}) {
    return LocalHangoutsRepository(
      prefs,
      clock: () => at ?? now,
      latency: Duration.zero,
    );
  }

  final chai = HangoutDraft(
    title: 'Chai',
    place: 'Nescafe',
    startsAt: now.add(const Duration(minutes: 30)),
    maxPeople: 2,
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  test('first launch loads the demo hangouts, soonest first', () async {
    final hangouts = await repository().fetchHangouts();

    expect(hangouts, isNotEmpty);
    expect(hangouts.every((h) => h.startsAt.isAfter(now)), isTrue);
    for (var i = 1; i < hangouts.length; i++) {
      expect(hangouts[i].startsAt.isBefore(hangouts[i - 1].startsAt), isFalse);
    }
  });

  test('a join is still there after the app restarts', () async {
    final first = (await repository().fetchHangouts()).firstWhere(
      (h) => !h.isFull,
    );

    await repository().joinHangout(first.id, me.id);

    // A new repository over the same storage stands in for a relaunch.
    final reloaded = (await repository().fetchHangouts()).firstWhere(
      (h) => h.id == first.id,
    );
    expect(reloaded.hasJoined(me.id), isTrue);
    expect(reloaded.spotsLeft, first.spotsLeft - 1);
  });

  test('the saved copy decides who gets the last spot', () async {
    final created = await repository().createHangout(chai, me);

    await repository().joinHangout(created.id, 'u_first');

    await expectLater(
      repository().joinHangout(created.id, 'u_second'),
      throwsA(
        isA<HangoutException>().having(
          (e) => e.error,
          'error',
          HangoutError.full,
        ),
      ),
    );
    final saved = (await repository().fetchHangouts()).firstWhere(
      (h) => h.id == created.id,
    );
    expect(saved.attendeeIds, [me.id, 'u_first']);
  });

  test('leaving frees the spot for the next person', () async {
    final created = await repository().createHangout(chai, me);
    await repository().joinHangout(created.id, 'u_first');

    await repository().leaveHangout(created.id, 'u_first');
    final saved = await repository().joinHangout(created.id, 'u_second');

    expect(saved.attendeeIds, [me.id, 'u_second']);
  });

  test('hangouts that have started drop out of the feed', () async {
    final created = await repository().createHangout(chai, me);

    final later = now.add(const Duration(hours: 1));
    final hangouts = await repository(at: later).fetchHangouts();

    expect(hangouts.any((h) => h.id == created.id), isFalse);
  });

  test('joining a hangout that no longer exists is reported', () async {
    await expectLater(
      repository().joinHangout('missing', me.id),
      throwsA(
        isA<HangoutException>().having(
          (e) => e.error,
          'error',
          HangoutError.notFound,
        ),
      ),
    );
  });
}
