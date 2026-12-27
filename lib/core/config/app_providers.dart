import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_user.dart';

typedef Clock = DateTime Function();

/// Loaded once in `main()` and injected through a ProviderScope override.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override in main() before runApp'),
);

/// Where the app gets "now" from. Tests swap in a fixed time.
final clockProvider = Provider<Clock>((ref) => DateTime.now);

/// There is no sign-in in this build, so the app runs as one fixed student.
final currentUserProvider = Provider<AppUser>(
  (ref) => const AppUser(id: 'u_me', name: 'Dhruv'),
);
