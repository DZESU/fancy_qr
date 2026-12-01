import 'package:fancy_qr/fancy_qr.dart';
import 'package:fancy_qr_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('demo shows a fancy QR code', (tester) async {
    await tester.pumpWidget(const FancyQrDemoApp());
    expect(find.byType(FancyQrView), findsOneWidget);
    expect(find.text('Text or URL'), findsOneWidget);
  });
}
