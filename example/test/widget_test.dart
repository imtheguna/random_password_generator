import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:random_password_generator_example/main.dart';

void main() {
  testWidgets('shows a generated password and regenerates it', (tester) async {
    await tester.pumpWidget(const MyApp());

    final first = tester.widget<SelectableText>(find.byType(SelectableText));
    expect(first.data, hasLength(12));

    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pump();

    final second = tester.widget<SelectableText>(find.byType(SelectableText));
    expect(second.data, hasLength(12));
  });
}
