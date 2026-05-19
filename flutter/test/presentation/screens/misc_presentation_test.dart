import 'package:flutter/material.dart';
import 'package:flutter_demo/presentation/helper/loading_helper.dart';
import 'package:flutter_demo/presentation/screens/test/test_page.dart';
import 'package:flutter_demo/presentation/screens/widgets/app_protector/application_protector.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('misc presentation widgets', () {
    testWidgets('application protector renders child', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ApplicationProtectorWidget(child: Text('Protected child')),
        ),
      );

      expect(find.text('Protected child'), findsOneWidget);
    });

    testWidgets('application protector handles null child', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: ApplicationProtectorWidget(child: null)),
      );

      expect(find.byType(Container), findsOneWidget);
    });

    testWidgets('test page renders demo drawer body', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: TestPage()));

      expect(find.text('Demo drawer'), findsOneWidget);
      expect(find.text('Menu'), findsOneWidget);
    });

    test('loading helper configures EasyLoading', () {
      final builder = LoadingHelper.initLoading();

      LoadingHelper.configLoading();

      expect(builder, isNotNull);
      expect(LoadingHelper.isShow, isFalse);
    });
  });
}
