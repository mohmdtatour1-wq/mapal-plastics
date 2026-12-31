import 'package:material_ui/material_ui.dart';
import '../models/production_plan.dart';

class AlertsScreen extends StatefulWidget {
  final List<ProductionPlan> plans;

  const AlertsScreen({super.key, required this.plans});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  static const double threshold = 90;
  final Set<String> acknowledgedAlerts = {};

  @override
  Widget build(BuildContext context) {
    final alerts = widget.plans.where((plan) {
      return plan.actual != null &&
          plan.target > 0 &&
          (plan.actual! / plan.target * 100) < threshold;
    }).toList();

    final activeCount = alerts.where(
      (plan) => !acknowledgedAlerts.contains(plan.id),
    ).length;

    final acknowledgedCount = alerts.length - activeCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Production Alerts'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Production Deviation Monitoring',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Provisional alerts for recorded production below 90% of target.',
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              summaryCard(
                'Active Alerts',
                activeCount,
                Icons.warning_amber,
                Colors.red,
              ),
              summaryCard(
                'Acknowledged',
                acknowledgedCount,
                Icons.check_circle,
                Colors.green,
              ),
              summaryCard(
                'Total Alerts',
                alerts.length,
                Icons.notifications,
                Colors.blue,
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Deviation Alerts',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          if (alerts.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      color: Colors.green,
                      size: 48,
                    ),
                    SizedBox(height: 12),
                    Text('No production deviation alerts'),
                  ],
                ),
              ),
            ),
          ...alerts.map((plan) {
            final achievement =
                plan.actual! / plan.target * 100;

            final shortage = plan.target - plan.actual!;

            final isAcknowledged =
                acknowledgedAlerts.contains(plan.id);

            final color =
                isAcknowledged ? Colors.green : Colors.red;

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isAcknowledged
                              ? Icons.check_circle
                              : Icons.warning_amber,
                          color: color,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${plan.id} - ${plan.machine}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text('Product: ${plan.product}'),
                    Text('Date: ${plan.date}'),
                    Text('Shift: ${plan.shift}'),
                    Text('Target: ${plan.target} ${plan.unit}'),
                    Text('Actual: ${plan.actual} ${plan.unit}'),
                    Text(
                      'Shortage: ${shortage.toStringAsFixed(2)} ${plan.unit}',
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Achievement: ${achievement.toStringAsFixed(1)}%',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isAcknowledged
                          ? 'Status: Acknowledged'
                          : 'Status: Active',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: isAcknowledged
                          ? null
                          : () {
                              setState(() {
                                acknowledgedAlerts.add(plan.id);
                              });
                            },
                      icon: const Icon(Icons.check),
                      label: Text(
                        isAcknowledged
                            ? 'Acknowledged'
                            : 'Acknowledge Alert',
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

  Widget summaryCard(
    String title,
    int count,
    IconData icon,
    Color color,
  ) {
    return SizedBox(
      width: 165,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 30),
              const SizedBox(height: 10),
              Text(title),
              const SizedBox(height: 6),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}