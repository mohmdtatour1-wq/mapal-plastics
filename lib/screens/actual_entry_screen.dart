import 'package:material_ui/material_ui.dart';
import '../models/production_plan.dart';

class ActualEntryResult {
  final ProductionPlan plan;
  final double quantity;

  ActualEntryResult(this.plan, this.quantity);
}

class ActualEntryScreen extends StatefulWidget {
  final List<ProductionPlan> plans;

  const ActualEntryScreen({
    super.key,
    required this.plans,
  });

  @override
  State<ActualEntryScreen> createState() =>
      _ActualEntryScreenState();
}

class _ActualEntryScreenState
    extends State<ActualEntryScreen> {
  final formKey = GlobalKey<FormState>();
  final quantityController = TextEditingController();

  ProductionPlan? selectedPlan;

  void saveActual() {
    if (!formKey.currentState!.validate()) {
      return;
    }

    final quantity = double.parse(
      quantityController.text.trim(),
    );

    Navigator.pop(
      context,
      ActualEntryResult(selectedPlan!, quantity),
    );
  }

  @override
  void dispose() {
    quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Record Actual Production'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.factory,
                    size: 60,
                    color: Colors.teal,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Actual Production Entry',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  DropdownButtonFormField<ProductionPlan>(
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Production plan',
                      border: OutlineInputBorder(),
                    ),
                    items: widget.plans.map((plan) {
                      return DropdownMenuItem(
                        value: plan,
                        child: Text(
                          '${plan.id} - ${plan.machine}',
                        ),
                      );
                    }).toList(),
                    onChanged: (plan) {
                      setState(() {
                        selectedPlan = plan;
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Select a production plan';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  if (selectedPlan != null)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Product: ${selectedPlan!.product}',
                            ),
                            Text(
                              'Date: ${selectedPlan!.date}',
                            ),
                            Text(
                              'Shift: ${selectedPlan!.shift}',
                            ),
                            Text(
                              'Target: ${selectedPlan!.target} '
                              '${selectedPlan!.unit}',
                            ),
                            Text(
                              selectedPlan!.actual == null
                                  ? 'Current actual: Not recorded'
                                  : 'Current actual: '
                                    '${selectedPlan!.actual} '
                                    '${selectedPlan!.unit}',
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: quantityController,
                    keyboardType:
                        const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Additional actual quantity',
                      suffixText: selectedPlan?.unit,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final quantity = double.tryParse(
                        value?.trim() ?? '',
                      );

                      if (quantity == null ||
                          !quantity.isFinite ||
                          quantity < 0) {
                        return 'Enter a valid non-negative quantity';
                      }

                      final total =
                          (selectedPlan?.actual ?? 0) + quantity;

                      if (!total.isFinite) {
                        return 'Quantity is too large';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'The entered quantity will be added '
                    'to the current actual production.',
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: saveActual,
                      icon: const Icon(Icons.save),
                      label: const Text('Save Actual Production'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}