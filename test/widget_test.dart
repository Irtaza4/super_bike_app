import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:super_bike_app/main.dart';

void main() {
  testWidgets('GoFast navigation flow: Onboarding -> Home -> Specs & Details',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const GoFastApp());
    await tester.pumpAndSettle();

    // Verify Onboarding screen
    expect(find.text('GoFast'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    // Navigate to Home screen
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('New York'), findsOneWidget);
    expect(find.text('Most popular'), findsOneWidget);
    expect(find.text('New models'), findsOneWidget);
    expect(find.text('Ninja 500 KRT Edition'), findsOneWidget);

    // Open Specs & Details screen
    await tester.tap(find.text('Ninja 500 KRT Edition'));
    await tester.pumpAndSettle();

    expect(find.text('Specs & Details'), findsOneWidget);
    expect(find.text('Specifications'), findsOneWidget);
    expect(find.text('Buy Now'), findsOneWidget);
  });
}
