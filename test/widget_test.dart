import 'package:flutter_test/flutter_test.dart';
import 'package:rozgarconnect/main.dart';

void main() {
  testWidgets('Splash moves to the Get Started screen', (tester) async {
    await tester.pumpWidget(const RozgarConnectApp());
    expect(find.text('RozgarConnect'), findsWidgets);

    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Get Started'), findsOneWidget);
  });
}
