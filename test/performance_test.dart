import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mapal_plastics/models/production_plan.dart';
import 'package:mapal_plastics/screens/performance_screen.dart';

final plans = [
  ProductionPlan(
    id: '1',
    machine: 'M1',
    product: 'P',
    date: '2026-01-01',
    shift: 'A',
    target: 100,
    unit: 'kg',
    actual: 50,
  ),
  ProductionPlan(
    id: '2',
    machine: 'M1',
    product: 'P',
    date: '2026-01-02',
    shift: 'B',
    target: 200,
    unit: 'kg',
  ),
  ProductionPlan(
    id: '3',
    machine: 'M1',
    product: 'P',
    date: '2026-01-01',
    shift: 'A',
    target: 10,
    unit: 'pcs',
    actual: 12,
  ),
];
void main() {
  test('groups by dimension and unit without mixing quantities', () {
    final groups = groupPerformance(plans, 'Machine');
    expect(groups.length, 2);
    final kg = groups.firstWhere((g) => g.unit == 'kg');
    expect(kg.label, 'M1');
    expect(kg.target, 300);
    expect(kg.actual, 50);
    expect(kg.reported, 1);
    expect(kg.count, 2);
    final pcs = groups.firstWhere((g) => g.unit == 'pcs');
    expect(pcs.actual, 12);
    expect(pcs.target, 10);
    expect(groupPerformance(plans, 'Date').length, 3);
    expect(groupPerformance(plans, 'Shift').length, 3);
  });
  testWidgets('performance view switches grouping', (tester) async {
    await tester.pumpWidget(MaterialApp(home: PerformanceScreen(plans: plans)));
    expect(find.text('M1 (kg)'), findsOneWidget);
    expect(find.text('1 of 2 plans reported'), findsOneWidget);
    await tester.tap(find.text('Machine').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Date').last);
    await tester.pumpAndSettle();
    expect(find.text('2026-01-01 (kg)'), findsOneWidget);
  });
}
