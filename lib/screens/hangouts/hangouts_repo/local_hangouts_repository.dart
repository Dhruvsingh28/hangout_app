import 'dart:convert';

import 'package:hangout_project/core/config/app_providers.dart';
import 'package:hangout_project/core/config/app_user.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/hangout_draft.dart';
import '../model/hangout_exception.dart';
import '../model/hangout_model.dart';
import 'hangouts_repository.dart';
import 'sample_hangouts.dart';

/// Keeps hangouts as JSON in SharedPreferences and behaves like a small
/// server: each call takes a moment, and join/leave are checked against the
/// saved copy rather than whatever the caller has on screen.
class LocalHangoutsRepository implements HangoutsRepository {
  static const String storageKey = 'hangouts_v1';

  final SharedPreferences _prefs;
  final Clock _clock;
  final Duration _latency;

  LocalHangoutsRepository(
    this._prefs, {
    this._clock = DateTime.now,
    this._latency = const Duration(milliseconds: 350),
  });

  @override
  Future<List<Hangout>> fetchHangouts() async {
    await _respond();
    final now = _clock();
    var upcoming = _read().where((h) => !h.hasStarted(now)).toList();

    // First launch, or everything saved has already started. Load the demo
    // set so there is always something to try the app with.
    if (upcoming.isEmpty) upcoming = sampleHangouts(now);

    upcoming.sort(Hangout.byStartTime);
    await _write(upcoming);
    return upcoming;
  }

  @override
  Future<Hangout> createHangout(HangoutDraft draft, AppUser host) async {
    await _respond();
    final hangout = Hangout(
      id: 'h_${_clock().microsecondsSinceEpoch}',
      title: draft.title,
      place: draft.place,
      startsAt: draft.startsAt,
      maxPeople: draft.maxPeople,
      hostId: host.id,
      hostName: host.name,
      attendeeIds: [host.id],
    );
    await _write([..._read(), hangout]);
    return hangout;
  }

  @override
  Future<Hangout> joinHangout(String hangoutId, String userId) {
    return _update(hangoutId, (saved) => saved.join(userId, now: _clock()));
  }

  @override
  Future<Hangout> leaveHangout(String hangoutId, String userId) {
    return _update(hangoutId, (saved) => saved.leave(userId));
  }

  Future<Hangout> _update(
    String hangoutId,
    Hangout Function(Hangout saved) change,
  ) async {
    await _respond();
    final all = _read();
    final index = all.indexWhere((h) => h.id == hangoutId);
    if (index == -1) throw const HangoutException(HangoutError.notFound);

    final updated = change(all[index]);
    all[index] = updated;
    await _write(all);
    return updated;
  }

  List<Hangout> _read() {
    final raw = _prefs.getString(storageKey);
    if (raw == null) return [];
    try {
      return [
        for (final item in jsonDecode(raw) as List)
          Hangout.fromJson(item as Map<String, dynamic>),
      ];
    } on FormatException {
      return [];
    }
  }

  Future<void> _write(List<Hangout> hangouts) {
    final json = [for (final hangout in hangouts) hangout.toJson()];
    return _prefs.setString(storageKey, jsonEncode(json));
  }

  Future<void> _respond() => Future<void>.delayed(_latency);
}
