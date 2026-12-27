/// Product limits in one place, so the form, the feed and the storage layer
/// can't drift apart.
abstract final class HangoutRules {
  /// How far ahead the feed looks. Also the latest a new hangout can start,
  /// otherwise it would be created and then not show up anywhere.
  static const Duration feedWindow = Duration(hours: 6);

  /// Counts the host, so the smallest hangout is the host plus one.
  static const int minPeople = 2;
  static const int maxPeople = 20;

  static const int titleMaxLength = 50;
  static const int placeMaxLength = 40;
}
