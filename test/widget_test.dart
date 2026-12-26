import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadow_chat/core/store.dart';
import 'package:shadow_chat/main.dart';

void main() {
  testWidgets('ShadowChatApp boots to splash', (WidgetTester tester) async {
    final store = ShadowStore();
    await tester.pumpWidget(ShadowChatApp(store: store));
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
