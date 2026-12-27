import 'package:intl/intl.dart';

abstract final class TimeUtils {
  /// 4:35 PM
  static String clock(DateTime time) => DateFormat('h:mm a').format(time);

  /// "in 20 min", "in 1 hr 15 min", "in 2 hr". Rounds up, so a hangout
  /// 40 seconds away still reads "in 1 min" rather than "in 0 min".
  static String startsIn(Duration left) {
    final minutes = (left.inSeconds / 60).ceil();
    if (minutes <= 0) return 'Starting now';
    if (minutes < 60) return 'in $minutes min';

    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    return rest == 0 ? 'in $hours hr' : 'in $hours hr $rest min';
  }

  /// Next multiple of [toMinutes] on the clock, e.g. 4:32 -> 4:35.
  static DateTime roundUp(DateTime time, {int toMinutes = 5}) {
    final step = Duration(minutes: toMinutes).inMilliseconds;
    final rounded = ((time.millisecondsSinceEpoch + step - 1) ~/ step) * step;
    return DateTime.fromMillisecondsSinceEpoch(rounded);
  }
}
