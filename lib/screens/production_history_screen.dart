import 'package:material_ui/material_ui.dart';

import '../models/production_plan.dart';

class ProductionHistoryScreen extends StatelessWidget {
  final List<ProductionPlan> plans;
  const ProductionHistoryScreen({super.key, required this.plans});

  @override
  Widget build(BuildContext context) {
    final rows = <MapEntry<String, ProductionEntry>>[];
    for (final plan in plans) {
      rows.addAll(plan.entries.map((entry) => MapEntry(plan.id, entry)));
    }
    rows.sort((a, b) => b.value.recordedAt.compareTo(a.value.recordedAt));
    final tiles = rows
        .map(
          (row) => Card(
            child: ListTile(
              title: Text(
                '${row.value.quantity} ${row.value.unit} - ${row.key}',
              ),
              subtitle: Text(
                '${row.value.recordedAt.toLocal().toString().substring(0, 16)}\n${row.value.machine} - ${row.value.product}\nPlan date ${row.value.date} - Shift ${row.value.shift}',
              ),
              isThreeLine: true,
            ),
          ),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Production history')),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              rows.isEmpty
                  ? 'No reports yet. Earlier totals have no timestamps.'
                  : 'Earlier totals without timestamps are not shown.',
            ),
          ),
          ...tiles,
        ],
      ),
    );
  }
}
