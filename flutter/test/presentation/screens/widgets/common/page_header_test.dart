import 'package:flutter/material.dart';
import 'package:flutter_demo/presentation/config/app_colors.dart';
import 'package:flutter_demo/presentation/screens/widgets/common/page_header.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildWidget(PageHeader header) {
    return MaterialApp(home: Scaffold(appBar: header));
  }

  group('PageHeader', () {
    testWidgets('renders title and preferred size', (tester) async {
      const header = PageHeader(title: 'Profile Settings');

      await tester.pumpWidget(buildWidget(header));

      expect(find.text('Profile Settings'), findsOneWidget);
      expect(header.preferredSize, const Size.fromHeight(kToolbarHeight));
      expect(find.byIcon(Icons.arrow_back), findsNothing);
    });

    testWidgets('renders back button and action widgets', (tester) async {
      var backTapped = false;

      await tester.pumpWidget(
        buildWidget(
          PageHeader(
            title: 'Product Details',
            backgroundColor: AppColors.lightGrey,
            onBack: () => backTapped = true,
            actions: const [Icon(Icons.share)],
          ),
        ),
      );

      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      expect(find.byIcon(Icons.share), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back));

      expect(backTapped, isTrue);
    });
  });
}
