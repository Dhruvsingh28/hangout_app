import 'package:flutter/material.dart';

/// Root navigator handle, for the few things that have no BuildContext
/// (the global toast). Screens use the helpers below with their own context.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// Returns the pushed route's result, so callers can await the screen closing.
Future<T?> navPush<T extends Object?>({
  required BuildContext context,
  required Widget page,
}) {
  return Navigator.push<T>(context, MaterialPageRoute(builder: (_) => page));
}

void navPushReplace({required BuildContext context, required Widget page}) {
  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => page));
}

void navPop({required BuildContext context}) {
  Navigator.pop(context);
}

/// Slides the page up from the bottom. Used for "create" style screens that
/// the user closes rather than navigates back from.
Future<T?> navSlideFromBottom<T extends Object?>(
  BuildContext context,
  Widget page, {
  int duration = 300,
}) {
  return Navigator.push<T>(
    context,
    PageRouteBuilder<T>(
      transitionDuration: Duration(milliseconds: duration),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        final tween = Tween(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeOutCubic));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
    ),
  );
}
