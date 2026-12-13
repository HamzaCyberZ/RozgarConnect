import 'package:flutter_test/flutter_test.dart';
import 'package:rozgarconnect/main.dart';

void main() {
  testWidgets('shows setup guidance when Supabase is not configured', (tester) async {
    await tester.pumpWidget(const RozgarConnectApp(supabaseReady: false));

    expect(find.text('RozgarConnect'), findsOneWidget);
    expect(find.textContaining('Supabase is not configured'), findsOneWidget);
  });
}
