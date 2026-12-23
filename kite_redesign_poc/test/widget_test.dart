import 'package:flutter_test/flutter_test.dart';
import 'package:kite_redesign_poc/main.dart';
import 'package:kite_redesign_poc/models/market_models.dart';

void main() {
  group('Formatters', () {
    test('compactInr rounds instead of truncating', () {
      expect(Formatters.compactInr(19708.45), '₹19.71k');
      expect(Formatters.compactInr(24626.25), '₹24.63k');
      expect(Formatters.compactInr(4917.80, showSign: true), '+₹4.92k');
    });

    test('signedPercent keeps sign and has no space before %', () {
      expect(Formatters.signedPercent(0.33), '+0.33%');
      expect(Formatters.signedPercent(-0.58), '-0.58%');
      expect(Formatters.signedPercent(0), '0.00%');
    });
  });

  testWidgets('KitePocApp renders Home and navigates to Portfolio', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const KitePocApp());
    expect(find.text('Your holdings (1D)'), findsOneWidget);
    expect(find.text('Prices delayed · Retrying'), findsNothing);

    await tester.tap(find.text('Portfolio'));
    await tester.pumpAndSettle();
    expect(find.text('Holdings (5)'), findsOneWidget);
    expect(find.text('1D sparklines'), findsOneWidget);
  });
}
