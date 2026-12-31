import 'package:flutter_test/flutter_test.dart';

import 'package:mapal_plastics/models/production_plan.dart';
import 'package:mapal_plastics/services/csv_export.dart';

void main() {
  test('CSV quotes, protects spreadsheet formulas, and preserves blank actual', () {
    expect(csvCell('A,"B"\nC'), '"A,""B""\nC"');
    expect(csvCell('=1+1'), "\"'=1+1\"");
    expect(csvCell(-2), '"-2"');
    final p = ProductionPlan(
      id: '1',
      machine: 'M,1',
      product: 'P',
      date: '2026-01-01',
      shift: 'A',
      target: 10,
      unit: 'kg',
    );
    final csv = plansCsv([p]);
    expect(
      csv,
      contains(
        '"id","machine","product","date","shift","target","unit","actual"\r\n',
      ),
    );
    expect(csv, contains('"1","M,1","P","2026-01-01","A","10.0","kg",""\r\n'));
  });
}
