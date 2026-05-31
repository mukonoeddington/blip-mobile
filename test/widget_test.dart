import 'package:blip_mobile/shared/widgets/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('empty state renders title and message', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: EmptyState(
          title: 'No transactions',
          message: 'Captured records will appear here.',
        ),
      ),
    );

    expect(find.text('No transactions'), findsOneWidget);
    expect(find.text('Captured records will appear here.'), findsOneWidget);
  });
}
