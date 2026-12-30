import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:super_bike_app/main.dart';

void main() {
  testWidgets(
      'GoFast full flow: Onboarding -> Home -> Specs -> Checkout -> Receipt -> Garage',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const GoFastApp());
    await tester.pumpAndSettle();

    // 1. Onboarding screen
    expect(find.text('GoFast'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    // 2. Launch forward into Home screen
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('New York'), findsOneWidget);
    expect(find.text('Most popular'), findsOneWidget);
    expect(find.text('New models'), findsOneWidget);
    expect(find.text('Ninja 500 KRT Edition'), findsOneWidget);

    // 3. Ride bike into Specs & Details
    await tester.tap(find.text('Ninja 500 KRT Edition'));
    await tester.pumpAndSettle();

    expect(find.text('Specs & Details'), findsOneWidget);
    expect(find.text('Specifications'), findsOneWidget);
    expect(find.text('Buy Now'), findsOneWidget);

    // 4. Open Checkout screen
    await tester.tap(find.text('Buy Now'));
    await tester.pumpAndSettle();

    expect(find.text('Checkout'), findsOneWidget);
    expect(find.text('Confirm Reservation • \$500'), findsOneWidget);

    // 5. Confirm reservation -> bike zooms off -> sleek Receipt appears
    await tester.tap(find.text('Confirm Reservation • \$500'));
    await tester.pumpAndSettle();

    expect(find.text('Reservation Confirmed'), findsOneWidget);
    expect(find.text('RESERVED'), findsOneWidget);
    expect(find.text('My Garage'), findsOneWidget);

    // 6. Jump to My Garage and verify reservation is saved
    await tester.tap(find.text('My Garage'));
    await tester.pumpAndSettle();

    expect(find.text('1 Reserved'), findsOneWidget);
  });
}
