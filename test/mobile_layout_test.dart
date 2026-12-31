import 'package:flutter_test/flutter_test.dart';
import 'package:mapal_plastics/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Phone menu and final plan are accessible', (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Mapal Plastics'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    for (final name in [
      'Machine downtime',
      'Export plans CSV',
      'Performance',
      'Production history',
      'Logout',
    ]) {
      expect(find.text(name), findsOneWidget);
    }
    await tester.tap(find.text('Performance'));
    await tester.pumpAndSettle();
    expect(find.text('Machine 01 (kg)'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.drag(
      find.text('Filter production plans'),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    final edit = find.byTooltip('Edit plan').last;
    expect(
      tester.getBottomLeft(edit).dy,
      lessThan(tester.getTopLeft(find.text('Record Actual')).dy),
    );
    await tester.tap(edit);
    await tester.pumpAndSettle();
    expect(find.text('Edit Production Plan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
