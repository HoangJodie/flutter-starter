import 'package:flutter/material.dart';
import 'package:flutter_demo/presentation/screens/widgets/profile_info_item.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ProfileInfoItem renders title and right-aligned value', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ProfileInfoItem(
            title: 'Email Address',
            value: 'test@example.com',
          ),
        ),
      ),
    );

    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('test@example.com'), findsOneWidget);

    final valueText = tester.widget<Text>(find.text('test@example.com'));
    expect(valueText.textAlign, TextAlign.right);
  });
}
