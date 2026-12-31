import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mapal_plastics/models/production_plan.dart';
import 'package:mapal_plastics/screens/production_history_screen.dart';
import 'package:mapal_plastics/services/production_storage.dart';

void main() {
  test('Loads legacy totals without inventing history', () async {
    SharedPreferences.setMockInitialValues({
      'mapal_production_plans': jsonEncode([
        {
          'id': 'p1',
          'machine': 'M1',
          'product': 'P',
          'date': '2026-12-31',
          'shift': 'A',
          'target': 100,
          'unit': 'kg',
          'actual': 25,
        },
      ]),
    });
    final plans = await ProductionStorage.load();
    expect(plans!.single.actual, 25);
    expect(plans.single.entries, isEmpty);
  });
  test('Persists timestamped snapshots independently of edited plan', () async {
    SharedPreferences.setMockInitialValues({});
    final stamp = DateTime(2026, 12, 31, 10, 45);
    final plan = ProductionPlan(
      id: 'p1',
      machine: 'M2',
      product: 'P2',
      date: '2027-01-01',
      shift: 'B',
      target: 200,
      unit: 'kg',
      actual: 25,
      entries: [
        ProductionEntry(
          quantity: 25,
          recordedAt: stamp,
          machine: 'M1',
          product: 'P1',
          date: '2026-12-31',
          shift: 'A',
          unit: 'kg',
        ),
      ],
    );
    await ProductionStorage.save([plan]);
    final loaded = (await ProductionStorage.load())!.single;
    expect(loaded.actual, 25);
    expect(loaded.machine, 'M2');
    expect(loaded.entries.single.quantity, 25);
    expect(loaded.entries.single.recordedAt, stamp);
    expect(loaded.entries.single.machine, 'M1');
    expect(loaded.entries.single.product, 'P1');
    expect(loaded.entries.single.date, '2026-12-31');
    expect(loaded.entries.single.shift, 'A');
    expect(loaded.entries.single.unit, 'kg');
  });
  testWidgets('History shows reports newest first', (tester) async {
    final old = ProductionEntry(
      quantity: 10,
      recordedAt: DateTime(2026, 12, 30, 9),
      machine: 'M1',
      product: 'P1',
      date: '2026-12-30',
      shift: 'A',
      unit: 'kg',
    );
    final newer = ProductionEntry(
      quantity: 15,
      recordedAt: DateTime(2026, 12, 31, 10),
      machine: 'M2',
      product: 'P2',
      date: '2026-12-31',
      shift: 'B',
      unit: 'kg',
    );
    final plan = ProductionPlan(
      id: 'p1',
      machine: 'M2',
      product: 'P2',
      date: '2026-12-31',
      shift: 'B',
      target: 100,
      unit: 'kg',
      actual: 25,
      entries: [old, newer],
    );
    await tester.pumpWidget(
      MaterialApp(home: ProductionHistoryScreen(plans: [plan])),
    );
    expect(find.text('15.0 kg - p1'), findsOneWidget);
    expect(find.text('10.0 kg - p1'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('15.0 kg - p1')).dy,
      lessThan(tester.getTopLeft(find.text('10.0 kg - p1')).dy),
    );
    expect(find.textContaining('M2 - P2'), findsOneWidget);
  });
}
