import 'dart:math' as math;

import 'hangout_exception.dart';

class Hangout {
  final String id;
  final String title;
  final String place;
  final DateTime startsAt;

  /// Total headcount, host included.
  final int maxPeople;
  final String hostId;
  final String hostName;

  /// Everyone going. The host is always in here.
  final List<String> attendeeIds;

  const Hangout({
    required this.id,
    required this.title,
    required this.place,
    required this.startsAt,
    required this.maxPeople,
    required this.hostId,
    required this.hostName,
    required this.attendeeIds,
  });

  int get goingCount => attendeeIds.length;
  int get spotsLeft => math.max(0, maxPeople - goingCount);
  bool get isFull => spotsLeft == 0;

  bool isHost(String userId) => hostId == userId;
  bool hasJoined(String userId) => attendeeIds.contains(userId);
  bool hasStarted(DateTime now) => !startsAt.isAfter(now);

  /// Returns this hangout with [userId] added, or throws a [HangoutException]
  /// saying why they can't join.
  ///
  /// Both the view model (for the instant update) and the repository (against
  /// the saved copy) go through here, so the rules live in one place.
  Hangout join(String userId, {required DateTime now}) {
    if (hasStarted(now)) {
      throw const HangoutException(HangoutError.alreadyStarted);
    }
    if (hasJoined(userId)) {
      throw const HangoutException(HangoutError.alreadyJoined);
    }
    if (isFull) throw const HangoutException(HangoutError.full);

    return copyWith(attendeeIds: [...attendeeIds, userId]);
  }

  Hangout leave(String userId) {
    if (isHost(userId)) {
      throw const HangoutException(HangoutError.hostCannotLeave);
    }
    if (!hasJoined(userId)) {
      throw const HangoutException(HangoutError.notJoined);
    }

    return copyWith(
      attendeeIds: [
        for (final id in attendeeIds)
          if (id != userId) id,
      ],
    );
  }

  Hangout copyWith({List<String>? attendeeIds}) {
    return Hangout(
      id: id,
      title: title,
      place: place,
      startsAt: startsAt,
      maxPeople: maxPeople,
      hostId: hostId,
      hostName: hostName,
      attendeeIds: attendeeIds ?? this.attendeeIds,
    );
  }

  factory Hangout.fromJson(Map<String, dynamic> json) {
    return Hangout(
      id: json['id'] as String,
      title: json['title'] as String,
      place: json['place'] as String,
      startsAt: DateTime.parse(json['startsAt'] as String),
      maxPeople: json['maxPeople'] as int,
      hostId: json['hostId'] as String,
      hostName: json['hostName'] as String,
      attendeeIds: List<String>.from(json['attendeeIds'] as List),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'place': place,
      'startsAt': startsAt.toIso8601String(),
      'maxPeople': maxPeople,
      'hostId': hostId,
      'hostName': hostName,
      'attendeeIds': attendeeIds,
    };
  }

  static int byStartTime(Hangout a, Hangout b) {
    return a.startsAt.compareTo(b.startsAt);
  }
}
