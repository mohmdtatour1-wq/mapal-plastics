import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mapal_plastics/models/production_plan.dart';
import 'package:mapal_plastics/screens/create_plan_screen.dart';

void main() {
  testWidgets('edit validates and preserves reported actual', (tester) async {
    final plan = ProductionPlan(
      id: 'P-101',
      machine: 'Machine 01',
      product: 'Plastic Sheets',
      date: '2026-01-01',
      shift: 'A',
      target: 100,
      unit: 'kg',
      actual: 20,
    );
    ProductionPlan? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              result = await Navigator.push<ProductionPlan>(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      CreatePlanScreen(plans: [plan], editingPlan: plan),
                ),
              );
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(TextFormField));
    await tester.enterText(find.byType(TextFormField), 'NaN');
    await tester.ensureVisible(find.text('Save Changes'));
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(find.text('Target must be greater than zero'), findsOneWidget);
    expect(result, isNull);
    await tester.ensureVisible(find.byType(TextFormField));
    await tester.enterText(find.byType(TextFormField), '150');
    await tester.ensureVisible(find.text('Save Changes'));
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(result?.id, 'P-101');
    expect(result?.target, 150);
    expect(result?.actual, 20);
    expect(result?.unit, 'kg');
    expect(plan.target, 100);
  });
}
