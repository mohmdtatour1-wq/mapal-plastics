import 'package:material_ui/material_ui.dart';

import '../models/production_plan.dart';

class PlansScreen extends StatefulWidget {
  final List<ProductionPlan> plans;

  final Future<void> Function(ProductionPlan)? onEdit;

  const PlansScreen({super.key, required this.plans, this.onEdit});

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  String selectedMachine = 'All';
  String selectedShift = 'All';
  String selectedDate = 'All';
  String selectedProduct = 'All';

  Widget buildFilter(
    String label,
    String selected,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) {
    return SizedBox(
      width: ((MediaQuery.sizeOf(context).width - 44) / 2)
          .clamp(110.0, 165.0)
          .toDouble(),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: selected,
            isExpanded: true,
            isDense: true,
            items:
                (options.contains(selected) ? options : [...options, selected])
                    .map((option) {
                      return DropdownMenuItem(
                        value: option,
                        child: Text(option),
                      );
                    })
                    .toList(),
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredPlans = widget.plans.where((plan) {
      return (selectedMachine == 'All' || plan.machine == selectedMachine) &&
          (selectedShift == 'All' || plan.shift == selectedShift) &&
          (selectedDate == 'All' || plan.date == selectedDate) &&
          (selectedProduct == 'All' || plan.product == selectedProduct);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Production Plans')),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Filter production plans',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      buildFilter('Machine', selectedMachine, [
                        'All',
                        ...widget.plans.map((p) => p.machine).toSet(),
                      ], (value) => setState(() => selectedMachine = value!)),
                      buildFilter('Shift', selectedShift, [
                        'All',
                        ...widget.plans.map((p) => p.shift).toSet(),
                      ], (value) => setState(() => selectedShift = value!)),
                      buildFilter('Date', selectedDate, [
                        'All',
                        ...widget.plans.map((p) => p.date).toSet(),
                      ], (value) => setState(() => selectedDate = value!)),
                      buildFilter('Product', selectedProduct, [
                        'All',
                        ...widget.plans.map((p) => p.product).toSet(),
                      ], (value) => setState(() => selectedProduct = value!)),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        selectedMachine = 'All';
                        selectedShift = 'All';
                        selectedDate = 'All';
                        selectedProduct = 'All';
                      });
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reset filters'),
                  ),
                  Text('${filteredPlans.length} plans found'),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          if (filteredPlans.isEmpty)
            const SliverToBoxAdapter(
              child: Center(child: Text('No matching production plans')),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              sliver: SliverList.builder(
                itemCount: filteredPlans.length,
                itemBuilder: (context, index) {
                  final plan = filteredPlans[index];

                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.precision_manufacturing),
                      title: Text('${plan.id} - ${plan.machine}'),
                      subtitle: Text(
                        '${plan.product}\n'
                        '${plan.date} | Shift ${plan.shift}\n'
                        'Target: ${plan.target} ${plan.unit}',
                      ),
                      trailing: widget.onEdit == null
                          ? null
                          : IconButton(
                              tooltip: 'Edit plan',
                              icon: const Icon(Icons.edit),
                              onPressed: () => widget.onEdit!(plan),
                            ),
                      isThreeLine: true,
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
