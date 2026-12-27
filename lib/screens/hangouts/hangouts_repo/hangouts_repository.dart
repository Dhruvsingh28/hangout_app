import 'package:hangout_project/core/config/app_user.dart';

import '../model/hangout_draft.dart';
import '../model/hangout_model.dart';

/// The data layer the view model talks to. The app ships with
/// `LocalHangoutsRepository`; a Supabase version would implement this same
/// interface and nothing above it would change.
abstract class HangoutsRepository {
  /// Hangouts that haven't started yet, soonest first.
  Future<List<Hangout>> fetchHangouts();

  Future<Hangout> createHangout(HangoutDraft draft, AppUser host);

  /// Both throw a `HangoutException` when the saved hangout doesn't allow the
  /// change, and return the saved hangout when it does.
  Future<Hangout> joinHangout(String hangoutId, String userId);

  Future<Hangout> leaveHangout(String hangoutId, String userId);
}
