import 'package:flutter_demo/presentation/myapp.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('MyApp renders initial login route', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Please enter your details'), findsOneWidget);
  });
}
