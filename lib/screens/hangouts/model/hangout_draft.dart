import 'hangout_rules.dart';

/// What the create form collects, with the checks it has to pass before it
/// becomes a [Hangout].
class HangoutDraft {
  final String title;
  final String place;
  final DateTime startsAt;
  final int maxPeople;

  HangoutDraft({
    required String title,
    required String place,
    required this.startsAt,
    required this.maxPeople,
  }) : title = title.trim(),
       place = place.trim();

  String? get titleError {
    if (title.length < 3) return 'Say what the plan is';
    if (title.length > HangoutRules.titleMaxLength) return 'Keep it shorter';
    return null;
  }

  String? get placeError {
    if (place.length < 2) return 'Add a place people can find';
    if (place.length > HangoutRules.placeMaxLength) return 'Keep it shorter';
    return null;
  }

  String? startError(DateTime now) {
    if (!startsAt.isAfter(now)) return 'That time has already passed';
    if (startsAt.isAfter(now.add(HangoutRules.feedWindow))) {
      final hours = HangoutRules.feedWindow.inHours;
      return 'Pick a time in the next $hours hours';
    }
    return null;
  }

  String? get peopleError {
    if (maxPeople < HangoutRules.minPeople) {
      return 'A hangout needs at least ${HangoutRules.minPeople} people';
    }
    if (maxPeople > HangoutRules.maxPeople) {
      return 'Up to ${HangoutRules.maxPeople} people';
    }
    return null;
  }

  bool isValid(DateTime now) {
    return titleError == null &&
        placeError == null &&
        startError(now) == null &&
        peopleError == null;
  }
}
