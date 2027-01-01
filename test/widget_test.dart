import 'package:flutter_test/flutter_test.dart';
import 'package:hlp_mobile/main.dart';

void main() {
  testWidgets('HolistoPulse app boots', (WidgetTester tester) async {
    await tester.pumpWidget(const HolistoPulseApp());
    expect(find.byType(HolistoPulseApp), findsOneWidget);
  });
}
