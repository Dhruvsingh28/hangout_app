import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hangout_project/core/config/app_providers.dart';
import 'package:hangout_project/core/utils/custom_widgets/custom_app_button.dart';
import 'package:hangout_project/main.dart';
import 'package:hangout_project/screens/hangouts/hangouts_repo/sample_hangouts.dart';
import 'package:hangout_project/screens/hangouts/hangouts_viewModel/hangouts_view_model.dart';
import 'package:hangout_project/screens/hangouts/model/hangout_model.dart';

import 'helpers.dart';

void main() {
  Future<void> pumpApp(
    WidgetTester tester,
    List<Hangout> hangouts, {
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          hangoutsRepositoryProvider.overrideWithValue(
            FakeHangoutsRepository(hangouts),
          ),
          clockProvider.overrideWithValue(() => now),
          currentUserProvider.overrideWithValue(me),
        ],
        child: const HangoutApp(),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  CustomAppButton button(WidgetTester tester, String label) {
    return tester.widget<CustomAppButton>(
      find.widgetWithText(CustomAppButton, label),
    );
  }

  testWidgets('tapping Join updates the spots left on the card', (
    tester,
  ) async {
    await pumpApp(tester, [hangout(maxPeople: 4)]);
    expect(find.text('3 spots left'), findsOneWidget);

    await tester.tap(find.text('Join'));
    await tester.pump();

    expect(find.text('2 spots left'), findsOneWidget);
    expect(find.text("You're in"), findsOneWidget);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();

    expect(find.text('3 spots left'), findsOneWidget);
    expect(find.text('Join'), findsOneWidget);
  });

  testWidgets('a full hangout shows a disabled Full button', (tester) async {
    await pumpApp(tester, [
      hangout(maxPeople: 2, going: ['u_host', 'u_a']),
    ]);

    expect(find.text('Join'), findsNothing);
    expect(button(tester, 'Full').onPressed, isNull);
  });

  testWidgets('an empty feed invites the student to start a hangout', (
    tester,
  ) async {
    await pumpApp(tester, []);

    expect(find.text('Nothing happening right now'), findsOneWidget);
  });

  testWidgets('posting a hangout puts it on the feed with you as host', (
    tester,
  ) async {
    await pumpApp(tester, [hangout()]);
    await tester.tap(find.text('Start a hangout'));
    await tester.pumpAndSettle();

    // Nothing filled in yet: the form explains what is missing and stays open.
    await tester.tap(find.text('Post hangout'));
    await tester.pump();
    expect(find.text('Say what the plan is'), findsOneWidget);
    expect(find.text('Add a place people can find'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Badminton doubles');
    await tester.enterText(find.byType(TextField).last, 'Indoor court 2');
    await tester.tap(find.text('Post hangout'));
    await tester.pumpAndSettle();

    expect(find.text('Badminton doubles'), findsOneWidget);
    expect(find.text("You're hosting"), findsOneWidget);
    expect(find.text('3 spots left'), findsNWidgets(2));
  });

  // An overflowing layout throws in a widget test, so pumping each size is
  // the assertion.
  const screens = {
    'small phone with large text': (Size(320, 568), 1.3),
    'phone': (Size(390, 844), 1.0),
    'phone in landscape': (Size(844, 390), 1.0),
    'tablet': (Size(820, 1180), 1.0),
    'desktop': (Size(1440, 900), 1.0),
  };

  for (final MapEntry(key: name, value: (size, textScale)) in screens.entries) {
    testWidgets('feed and create form fit on a $name', (tester) async {
      await pumpApp(
        tester,
        sampleHangouts(now),
        size: size,
        textScale: textScale,
      );
      expect(find.text('Happening soon'), findsOneWidget);

      await tester.tap(find.text('Start a hangout'));
      await tester.pumpAndSettle();

      expect(find.text('Post hangout'), findsOneWidget);
    });
  }
}
