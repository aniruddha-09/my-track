import 'package:expense_autopsy/services/sms_parser.dart';
import 'package:expense_autopsy/services/watched_apps_registry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses common Indian bank and UPI debit SMS formats', () {
    final hdfc = SmsParser.parse('Alert: debited for Rs 1,234 at Swiggy.');
    expect(hdfc, isNotNull);
    expect(hdfc!.amount, 1234);
    expect(hdfc.merchant, 'Swiggy');

    final sbi = SmsParser.parse(
      'Your A/C has been debited with INR 1,234. Info: Zomato.',
    );
    expect(sbi, isNotNull);
    expect(sbi!.amount, 1234);
    expect(sbi.merchant, 'Zomato');

    final icici = SmsParser.parse('Rs 1299 debited from A/C XX1234 at Amazon.');
    expect(icici, isNotNull);
    expect(icici!.amount, 1299);
    expect(icici.merchant, 'Amazon');

    final paytm = SmsParser.parse('You paid Rs 320 to Swiggy.');
    expect(paytm, isNotNull);
    expect(paytm!.amount, 320);
    expect(paytm.merchant, 'Swiggy');

    final upi = SmsParser.parse('UPI txn Rs 250 to Blinkit.');
    expect(upi, isNotNull);
    expect(upi!.amount, 250);
    expect(upi.merchant, 'Blinkit');
  });

  test('ignores messages that are not a positive debit', () {
    expect(SmsParser.parse(''), isNull);
    expect(SmsParser.parse('OTP is 482193. Do not share it.'), isNull);
    expect(SmsParser.parse('Rs 0 debited from account at Nowhere.'), isNull);
  });

  test('fuzzy-matches merchants to watched app packages', () {
    expect(SmsParser.fuzzyMatchWatchedApp('SWIGGY ORDER'), 'in.swiggy.android');
    expect(SmsParser.fuzzyMatchWatchedApp('Nykaa order'), 'com.fsn.nykaa');
    expect(SmsParser.fuzzyMatchWatchedApp('Local Kirana'), isNull);
    expect(SmsParser.fuzzyMatchWatchedApp('   '), isNull);
  });

  test('watched-app registry lookup agrees with the package list', () {
    expect(WatchedAppsRegistry.isWatched('in.swiggy.android'), isTrue);
    expect(WatchedAppsRegistry.lookup('in.swiggy.android')?.name, 'Swiggy');
    expect(WatchedAppsRegistry.isWatched('com.android.settings'), isFalse);
    expect(WatchedAppsRegistry.lookup('com.android.settings'), isNull);
    expect(
      WatchedAppsRegistry.allPackages,
      containsAll(<String>[
        'com.application.zomato',
        'in.swiggy.android',
        'com.phonepe.app',
      ]),
    );
  });
}
