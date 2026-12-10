import 'dart:math' as math;

import 'package:expense_autopsy/services/behavior_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const swiggy = 'in.swiggy.android';
  const amazon = 'com.amazon.mShop.android.shopping';
  const phonePe = 'com.phonepe.app';
  const zomato = 'com.application.zomato';

  int score({
    String packageName = swiggy,
    int openCountToday = 1,
    double budgetUsedPct = 0.2,
    double monthlyLeakage = 0,
    int hour = 12,
  }) {
    return BehaviorEngine.score(
      packageName: packageName,
      openCountToday: openCountToday,
      budgetUsedPct: budgetUsedPct,
      monthlyLeakage: monthlyLeakage,
      now: DateTime(2026, 6, 15, hour),
    );
  }

  test('unwatched packages score zero regardless of pressure', () {
    expect(
      score(
        packageName: 'com.example.notes',
        openCountToday: 9,
        budgetUsedPct: 1,
        monthlyLeakage: 50000,
        hour: 23,
      ),
      0,
    );
  });

  test('shopping scores higher than payments under the same conditions', () {
    expect(score(packageName: amazon), 50);
    expect(score(packageName: phonePe), 35);
  });

  test('late night and evening raise the score by a fixed amount', () {
    expect(score(hour: 12), 45);
    expect(score(hour: 19), 55);
    expect(score(hour: 23), 65);
    expect(score(hour: 3), 65);
  });

  test('repeat opens, budget pressure, and leakage each add risk', () {
    expect(score(openCountToday: 2), 53);
    expect(score(openCountToday: 3), 60);
    expect(score(budgetUsedPct: 0.6), 55);
    expect(score(budgetUsedPct: 0.8), 65);
    expect(score(monthlyLeakage: 5001), 50);
    expect(score(monthlyLeakage: 10001), 55);
  });

  test('combined pressure is clamped to 100', () {
    expect(
      score(
        packageName: amazon,
        openCountToday: 5,
        budgetUsedPct: 0.95,
        monthlyLeakage: 20000,
        hour: 23,
      ),
      100,
    );
  });

  test('SIP alternative compounds a watched app and is zero otherwise', () {
    expect(BehaviorEngine.sipAlternative('com.example.notes'), 0);

    const monthly = 350.0; // Zomato average session spend
    const months = 5 * 12;
    const r = 0.12 / 12;
    final expected = monthly * ((math.pow(1 + r, months) - 1) / r) * (1 + r);

    final projected = BehaviorEngine.sipAlternative(zomato);
    expect(projected, closeTo(expected, 0.01));
    expect(projected, greaterThan(monthly * months));
    expect(
      BehaviorEngine.sipAlternative(zomato, years: 10),
      greaterThan(projected),
    );
  });
}
