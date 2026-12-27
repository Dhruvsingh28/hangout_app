import 'dart:async';

import 'package:hangout_project/core/config/app_user.dart';
import 'package:hangout_project/screens/hangouts/hangouts_repo/hangouts_repository.dart';
import 'package:hangout_project/screens/hangouts/model/hangout_draft.dart';
import 'package:hangout_project/screens/hangouts/model/hangout_model.dart';

final now = DateTime(2026, 1, 12, 16);

const me = AppUser(id: 'u_me', name: 'Dhruv');

Hangout hangout({
  String id = 'h1',
  int maxPeople = 4,
  List<String> going = const ['u_host'],
  Duration startsIn = const Duration(minutes: 30),
}) {
  return Hangout(
    id: id,
    title: 'Chai',
    place: 'Nescafe',
    startsAt: now.add(startsIn),
    maxPeople: maxPeople,
    hostId: 'u_host',
    hostName: 'Ishita',
    attendeeIds: going,
  );
}

/// In-memory repository the view model tests can pause or make fail.
class FakeHangoutsRepository implements HangoutsRepository {
  FakeHangoutsRepository(List<Hangout> hangouts) : _hangouts = [...hangouts];

  final List<Hangout> _hangouts;

  /// While set, join and leave wait for it, like a request still in flight.
  Completer<void>? hold;

  /// Thrown by the next join or leave instead of saving.
  Object? failWith;

  int saves = 0;

  @override
  Future<List<Hangout>> fetchHangouts() async => [..._hangouts];

  @override
  Future<Hangout> createHangout(HangoutDraft draft, AppUser host) async {
    final created = Hangout(
      id: 'h${_hangouts.length + 1}',
      title: draft.title,
      place: draft.place,
      startsAt: draft.startsAt,
      maxPeople: draft.maxPeople,
      hostId: host.id,
      hostName: host.name,
      attendeeIds: [host.id],
    );
    _hangouts.add(created);
    return created;
  }

  @override
  Future<Hangout> joinHangout(String hangoutId, String userId) {
    return _save(hangoutId, (saved) => saved.join(userId, now: now));
  }

  @override
  Future<Hangout> leaveHangout(String hangoutId, String userId) {
    return _save(hangoutId, (saved) => saved.leave(userId));
  }

  Future<Hangout> _save(String id, Hangout Function(Hangout) change) async {
    saves++;
    await hold?.future;

    final failure = failWith;
    if (failure != null) {
      failWith = null;
      throw failure;
    }

    final index = _hangouts.indexWhere((h) => h.id == id);
    return _hangouts[index] = change(_hangouts[index]);
  }
}
