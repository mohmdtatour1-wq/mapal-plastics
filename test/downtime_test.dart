import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mapal_plastics/screens/downtime_screen.dart';

void main() {
  testWidgets('Validates and persists downtime', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: DowntimeScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save downtime'));
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsNWidgets(2));
    expect(find.text('Enter a positive number of minutes'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'M1');
    await tester.enterText(find.byType(TextFormField).at(1), 'NaN');
    await tester.enterText(find.byType(TextFormField).at(2), 'Maintenance');
    await tester.ensureVisible(find.text('Save downtime'));
    await tester.tap(find.text('Save downtime'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a positive number of minutes'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(1), '15');
    await tester.tap(find.text('Save downtime'));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('mapal_downtime'), contains('Maintenance'));
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const MaterialApp(home: DowntimeScreen()));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('M1 - 15.0 min'), findsOneWidget);
    expect(find.textContaining('Maintenance'), findsOneWidget);
  });
}
