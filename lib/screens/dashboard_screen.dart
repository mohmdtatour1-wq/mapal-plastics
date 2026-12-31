import 'package:material_ui/material_ui.dart';
import '../models/production_plan.dart';

class DashboardScreen extends StatelessWidget {
  final List<ProductionPlan> plans;

  const DashboardScreen({super.key, required this.plans});

  Widget metricCard(String title, String value, IconData icon) {
    return SizedBox(
      width: 165,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, size: 28),
              const SizedBox(height: 10),
              Text(title),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final units = plans.map((plan) => plan.unit).toSet();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Production Dashboard'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Production Overview',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          if (plans.isEmpty)
            const Text('No production plans available'),
          for (final unit in units) ...[
            Builder(builder: (context) {
              final group = plans.where((p) => p.unit == unit).toList();
              final recorded =
                  group.where((p) => p.actual != null).toList();

              final totalPlanned = group.fold<double>(
                0, (sum, p) => sum + p.target,
              );

              final comparablePlanned = recorded.fold<double>(
                0, (sum, p) => sum + p.target,
              );

              final totalActual = recorded.fold<double>(
                0, (sum, p) => sum + p.actual!,
              );

              final variance = totalActual - comparablePlanned;

              final achievement = comparablePlanned > 0
                  ? totalActual / comparablePlanned * 100
                  : 0.0;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Production ($unit)',
                    style: const TextStyle(fontSize: 18),
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      metricCard(
                        'Planned',
                        '${totalPlanned.toStringAsFixed(0)} $unit',
                        Icons.flag,
                      ),
                      metricCard(
                        'Actual',
                        recorded.isEmpty
                            ? 'N/A'
                            : '${totalActual.toStringAsFixed(0)} $unit',
                        Icons.factory,
                      ),
                      metricCard(
                        'Variance',
                        recorded.isEmpty
                            ? 'N/A'
                            : '${variance.toStringAsFixed(0)} $unit',
                        Icons.compare_arrows,
                      ),
                      metricCard(
                        'Achievement',
                        comparablePlanned <= 0
                            ? 'N/A'
                            : '${achievement.toStringAsFixed(1)}%',
                        Icons.analytics,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Data coverage: ${recorded.length}/${group.length} plans',
                  ),
                  Text(
                    'Missing actual data: ${group.length - recorded.length}',
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Variance and achievement use plans with recorded actuals.',
                  ),
                  const SizedBox(height: 20),
                ],
              );
            }),
          ],
          const Text(
            'Individual Production Performance',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...plans.map((plan) {
            final actual = plan.actual;

            final percentage = actual != null && plan.target > 0
                ? actual / plan.target * 100
                : null;

            final color = percentage == null
                ? Colors.grey
                : percentage >= 100
                    ? Colors.green
                    : percentage >= 90
                        ? Colors.orange
                        : Colors.red;

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${plan.id} - ${plan.machine}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(plan.product),
                    const SizedBox(height: 8),
                    Text('Planned: ${plan.target} ${plan.unit}'),
                    Text(
                      actual == null
                          ? 'Actual: Not recorded'
                          : 'Actual: $actual ${plan.unit}',
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: percentage == null
                          ? 0
                          : (percentage / 100).clamp(0.0, 1.0).toDouble(),
                      color: color,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      percentage == null
                          ? 'Achievement: N/A'
                          : 'Achievement: ${percentage.toStringAsFixed(1)}%',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}