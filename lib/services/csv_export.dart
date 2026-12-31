import '../models/production_plan.dart';
import 'csv_download_io.dart' if (dart.library.js_interop) 'csv_download_web.dart';

String csvCell(Object? value) {
  var s = value?.toString() ?? '';
  if (value is String && RegExp(r'^\s*[=+\-@]').hasMatch(s)) s = "'$s";
  return '"${s.replaceAll('"', '""')}"';
}

String plansCsv(List<ProductionPlan> plans) {
  final rows = <List<Object?>>[
    ['id', 'machine', 'product', 'date', 'shift', 'target', 'unit', 'actual'],
    ...plans.map(
      (p) => [
        p.id,
        p.machine,
        p.product,
        p.date,
        p.shift,
        p.target,
        p.unit,
        p.actual,
      ],
    ),
  ];
  return '${rows.map((row) => row.map(csvCell).join(',')).join('\r\n')}\r\n';
}

Future<String> exportPlansCsv(List<ProductionPlan> plans) => downloadCsv(
  plansCsv(plans),
  'production_plans_${DateTime.now().millisecondsSinceEpoch}.csv',
);
