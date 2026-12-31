import 'package:material_ui/material_ui.dart';

import '../models/production_plan.dart';

class PerformanceGroup {
  PerformanceGroup(this.label, this.unit);
  final String label;
  final String unit;
  double target = 0;
  double actual = 0;
  int reported = 0;
  int count = 0;
}

List<PerformanceGroup> groupPerformance(
  List<ProductionPlan> plans,
  String dimension,
) {
  final groups = <String, Map<String, PerformanceGroup>>{};
  for (final p in plans) {
    final label = dimension == 'Date'
        ? p.date
        : dimension == 'Shift'
        ? p.shift
        : p.machine;
    final byUnit = groups.putIfAbsent(
      label,
      () => <String, PerformanceGroup>{},
    );
    final g = byUnit.putIfAbsent(p.unit, () => PerformanceGroup(label, p.unit));
    g.target += p.target;
    g.count++;
    if (p.actual != null) {
      g.actual += p.actual!;
      g.reported++;
    }
  }
  final result = groups.values.expand((m) => m.values).toList();
  result.sort((a, b) {
    final c = a.label.compareTo(b.label);
    return c != 0 ? c : a.unit.compareTo(b.unit);
  });
  return result;
}

class PerformanceScreen extends StatefulWidget {
  const PerformanceScreen({super.key, required this.plans});
  final List<ProductionPlan> plans;
  @override
  State<PerformanceScreen> createState() => _PerformanceScreenState();
}

class _PerformanceScreenState extends State<PerformanceScreen> {
  String dimension = 'Machine';
  Widget chart(PerformanceGroup g) {
    final ratio = g.target > 0 ? g.actual / g.target : 0.0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${g.label} (${g.unit})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0).toDouble(),
              minHeight: 12,
            ),
            const SizedBox(height: 8),
            Text(
              '${(ratio * 100).toStringAsFixed(1)}% - ${g.actual} / ${g.target} ${g.unit}',
            ),
            Text('${g.reported} of ${g.count} plans reported'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final groups = groupPerformance(widget.plans, dimension);
    return Scaffold(
      appBar: AppBar(title: const Text('Performance')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const Text('Group by: '),
              DropdownButton<String>(
                value: dimension,
                items: ['Machine', 'Date', 'Shift']
                    .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => dimension = v);
                },
              ),
            ],
          ),
          const Text(
            'Actual versus total target. Bars are capped at 100%; units are kept separate.',
          ),
          if (groups.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('No plans yet'),
            ),
          ...groups.map(chart),
        ],
      ),
    );
  }
}
