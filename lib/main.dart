import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/config/app_providers.dart';
import 'core/utils/custom_widgets/navigation_helper.dart';
import 'core/utils/themes/app_themes.dart';
import 'screens/hangouts/hangouts_view/hangouts_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const HangoutApp(),
    ),
  );
}

class HangoutApp extends StatelessWidget {
  const HangoutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Hangouts',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: const HangoutsView(),
    );
  }
}
