import 'package:flutter_test/flutter_test.dart';
import 'package:hangout_project/screens/hangouts/model/hangout_draft.dart';
import 'package:hangout_project/screens/hangouts/model/hangout_exception.dart';
import 'package:hangout_project/screens/hangouts/model/hangout_model.dart';

import 'helpers.dart';

Matcher throwsHangoutError(HangoutError error) {
  return throwsA(
    isA<HangoutException>().having((e) => e.error, 'error', error),
  );
}

void main() {
  group('joining', () {
    test('takes one spot', () {
      final before = hangout(maxPeople: 4, going: ['u_host', 'u_a']);

      final after = before.join('u_me', now: now);

      expect(before.spotsLeft, 2);
      expect(after.spotsLeft, 1);
      expect(after.hasJoined('u_me'), isTrue);
    });

    test('the last spot makes the hangout full', () {
      final after = hangout(
        maxPeople: 2,
        going: ['u_host'],
      ).join('u_me', now: now);

      expect(after.spotsLeft, 0);
      expect(after.isFull, isTrue);
    });

    test('is refused when the hangout is full', () {
      final full = hangout(maxPeople: 2, going: ['u_host', 'u_a']);

      expect(
        () => full.join('u_me', now: now),
        throwsHangoutError(HangoutError.full),
      );
    });

    test('is refused for someone who is already in', () {
      final joined = hangout(going: ['u_host', 'u_me']);

      expect(
        () => joined.join('u_me', now: now),
        throwsHangoutError(HangoutError.alreadyJoined),
      );
    });

    test('is refused once the hangout has started', () {
      final started = hangout(startsIn: Duration.zero);

      expect(
        () => started.join('u_me', now: now),
        throwsHangoutError(HangoutError.alreadyStarted),
      );
    });

    test('does not change the original', () {
      final before = hangout(going: ['u_host']);

      before.join('u_me', now: now);

      expect(before.attendeeIds, ['u_host']);
    });
  });

  group('leaving', () {
    test('gives the spot back', () {
      final full = hangout(maxPeople: 2, going: ['u_host', 'u_me']);

      final after = full.leave('u_me');

      expect(after.spotsLeft, 1);
      expect(after.hasJoined('u_me'), isFalse);
    });

    test('is refused for the host', () {
      expect(
        () => hangout().leave('u_host'),
        throwsHangoutError(HangoutError.hostCannotLeave),
      );
    });

    test('is refused for someone who never joined', () {
      expect(
        () => hangout().leave('u_me'),
        throwsHangoutError(HangoutError.notJoined),
      );
    });
  });

  test('spots left never goes below zero', () {
    final overbooked = hangout(maxPeople: 2, going: ['u_host', 'u_a', 'u_b']);

    expect(overbooked.spotsLeft, 0);
    expect(overbooked.isFull, isTrue);
  });

  test('survives a round trip through JSON', () {
    final original = hangout(maxPeople: 5, going: ['u_host', 'u_a']);

    final copy = Hangout.fromJson(original.toJson());

    expect(copy.id, original.id);
    expect(copy.startsAt, original.startsAt);
    expect(copy.maxPeople, 5);
    expect(copy.attendeeIds, ['u_host', 'u_a']);
  });

  group('draft', () {
    HangoutDraft draft({
      String title = 'Chai break',
      String place = 'Nescafe',
      Duration startsIn = const Duration(minutes: 30),
      int maxPeople = 4,
    }) {
      return HangoutDraft(
        title: title,
        place: place,
        startsAt: now.add(startsIn),
        maxPeople: maxPeople,
      );
    }

    test('accepts a sensible hangout', () {
      expect(draft().isValid(now), isTrue);
    });

    test('ignores surrounding spaces and rejects a blank title', () {
      expect(draft(title: '  Chai break ').title, 'Chai break');
      expect(draft(title: '   ').titleError, isNotNull);
    });

    test('rejects a start time in the past or beyond the feed window', () {
      expect(
        draft(startsIn: const Duration(minutes: -1)).startError(now),
        isNotNull,
      );
      expect(
        draft(startsIn: const Duration(hours: 7)).startError(now),
        isNotNull,
      );
      expect(draft(startsIn: const Duration(hours: 6)).startError(now), isNull);
    });

    test('needs at least the host and one more person', () {
      expect(draft(maxPeople: 1).peopleError, isNotNull);
      expect(draft(maxPeople: 2).peopleError, isNull);
    });
  });
}
