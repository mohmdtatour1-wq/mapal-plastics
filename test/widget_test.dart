import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapal_plastics/main.dart';

void main() {
  testWidgets('Mapal application workflow', (tester) async {
    await tester.binding.setSurfaceSize(
      const Size(1200, 1000),
    );

    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(
      find.text('Create Demo Account'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byType(TextField).at(0),
      'manager',
    );

    await tester.enterText(
      find.byType(TextField).at(1),
      'Mapal1234',
    );

    await tester.ensureVisible(
      find.text('Create Account'),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(
      find.text('Production Plans'),
      findsOneWidget,
    );

    expect(
      find.text('3 plans found'),
      findsOneWidget,
    );

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();

    expect(
      find.text('Production Dashboard'),
      findsOneWidget,
    );

    expect(find.text('2800 kg'), findsOneWidget);
    expect(find.text('2630 kg'), findsOneWidget);
    expect(find.text('93.9%'), findsOneWidget);

    await tester.tap(find.text('Alerts'));
    await tester.pumpAndSettle();

    expect(
      find.text('Production Alerts'),
      findsOneWidget,
    );

    expect(
      find.text('Status: Active'),
      findsOneWidget,
    );

    final acknowledgeButton =
        find.text('Acknowledge Alert');

    await tester.ensureVisible(acknowledgeButton);
    await tester.pumpAndSettle();

    await tester.tap(acknowledgeButton);
    await tester.pumpAndSettle();

    expect(
      find.text('Status: Acknowledged'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Logout'));
    await tester.pumpAndSettle();

    expect(find.text('Sign In'), findsOneWidget);
  });
}
