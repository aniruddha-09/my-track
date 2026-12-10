import 'package:expense_autopsy/screens/nudge_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> pumpNudge(WidgetTester tester, int riskScore) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(800, 1200);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        home: NudgeScreen(
          packageName: 'in.swiggy.android',
          appName: 'Swiggy',
          riskScore: riskScore,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('risk label follows the 50 and 75 thresholds', (tester) async {
    await pumpNudge(tester, 49);
    expect(find.text('🟢  Low Risk'), findsOneWidget);
    expect(find.text('Score: 49/100'), findsOneWidget);

    await pumpNudge(tester, 50);
    expect(find.text('🟡  Medium Risk'), findsOneWidget);
    expect(find.text('🟢  Low Risk'), findsNothing);

    await pumpNudge(tester, 74);
    expect(find.text('🟡  Medium Risk'), findsOneWidget);

    await pumpNudge(tester, 75);
    expect(find.text('🔴  High Risk'), findsOneWidget);
    expect(find.text('🟡  Medium Risk'), findsNothing);
    expect(find.text('Score: 75/100'), findsOneWidget);
  });

  testWidgets('nudge shows the app and its annual habit cost', (tester) async {
    await pumpNudge(tester, 82);

    expect(find.text('Swiggy'), findsOneWidget);
    expect(find.text("You're about to open"), findsOneWidget);
    // Swiggy average session spend is ₹320 → ₹320 × 12 = ₹3.8K.
    expect(find.text('Avg session spend • ₹320'), findsOneWidget);
    expect(find.text('₹3.8K'), findsOneWidget);
    expect(find.text("I'll skip it  ✓"), findsOneWidget);
    expect(find.text('Proceed anyway'), findsOneWidget);
  });

  testWidgets('proceeding opens the expense amount form', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await pumpNudge(tester, 82);

    await tester.tap(find.text('Proceed anyway'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Did you spend?'), findsOneWidget);
    expect(find.text('Yes, log it'), findsOneWidget);
    expect(find.text('Proceed anyway'), findsNothing);
  });
}
