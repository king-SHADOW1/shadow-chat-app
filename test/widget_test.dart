import 'package:flutter_test/flutter_test.dart';
import 'package:shadow_chat/main.dart';

void main() {
  testWidgets('ShadowApp boots cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(const ShadowApp());
    expect(find.byType(ShadowApp), findsOneWidget);
  });
}
