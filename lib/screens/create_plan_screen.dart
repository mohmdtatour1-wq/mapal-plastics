import 'package:material_ui/material_ui.dart';

import '../models/production_plan.dart';

class CreatePlanScreen extends StatefulWidget {
  final List<ProductionPlan> plans;

  final ProductionPlan? editingPlan;

  const CreatePlanScreen({super.key, required this.plans, this.editingPlan});

  @override
  State<CreatePlanScreen> createState() => _CreatePlanScreenState();
}

class _CreatePlanScreenState extends State<CreatePlanScreen> {
  final formKey = GlobalKey<FormState>();
  final targetController = TextEditingController();

  String machine = 'Machine 01';
  String product = 'Plastic Sheets';
  String shift = 'A';
  String unit = 'kg';

  DateTime selectedDate = DateTime.now();

  String? errorMessage;

  bool get isEditing => widget.editingPlan != null;

  @override
  void initState() {
    super.initState();

    final plan = widget.editingPlan;

    if (plan != null) {
      machine = plan.machine;
      product = plan.product;
      shift = plan.shift;
      unit = plan.unit;
      selectedDate = DateTime.parse(plan.date);
      targetController.text = plan.target.toString();
    }
  }

  String get formattedDate {
    final year = selectedDate.year;
    final month = selectedDate.month.toString().padLeft(2, '0');
    final day = selectedDate.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  Future<void> selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null && mounted) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  String generatePlanId() {
    int number = 101;

    while (widget.plans.any((plan) => plan.id == 'P-$number')) {
      number++;
    }

    return 'P-$number';
  }

  void savePlan() {
    setState(() {
      errorMessage = null;
    });

    if (!formKey.currentState!.validate()) {
      return;
    }

    final duplicate = widget.plans.any(
      (plan) =>
          plan.id != widget.editingPlan?.id &&
          plan.machine == machine &&
          plan.date == formattedDate &&
          plan.shift == shift,
    );

    if (duplicate) {
      setState(() {
        errorMessage =
            'A plan already exists for this machine, date and shift.';
      });

      return;
    }

    final newPlan = ProductionPlan(
      id: widget.editingPlan?.id ?? generatePlanId(),
      machine: machine,
      product: product,
      date: formattedDate,
      shift: shift,
      target: double.parse(targetController.text.trim()),
      unit: unit,
      actual: widget.editingPlan?.actual,
      entries: widget.editingPlan?.entries,
    );

    Navigator.pop(context, newPlan);
  }

  Widget dropdownField(
    String label,
    String value,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: options.map((option) {
        return DropdownMenuItem(value: option, child: Text(option));
      }).toList(),
      onChanged: onChanged,
    );
  }

  @override
  void dispose() {
    targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Production Plan' : 'Create Production Plan',
        ),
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
                    Icons.assignment_add,
                    size: 60,
                    color: Colors.teal,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isEditing ? 'Edit Plan' : 'New Production Plan',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  dropdownField('Machine', machine, [
                    'Machine 01',
                    'Machine 02',
                    'Machine 03',
                  ], (value) => setState(() => machine = value!)),
                  const SizedBox(height: 16),
                  dropdownField('Product', product, [
                    'Plastic Sheets',
                    'Packaging Sheets',
                  ], (value) => setState(() => product = value!)),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: selectDate,
                    icon: const Icon(Icons.calendar_month),
                    label: Text('Production date: $formattedDate'),
                  ),
                  const SizedBox(height: 16),
                  dropdownField('Shift', shift, [
                    'A',
                    'B',
                    'C',
                  ], (value) => setState(() => shift = value!)),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: targetController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Target quantity',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter the target quantity';
                      }

                      final quantity = double.tryParse(value.trim());

                      if (quantity == null ||
                          !quantity.isFinite ||
                          quantity <= 0) {
                        return 'Target must be greater than zero';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  dropdownField(
                    'Unit',
                    unit,
                    widget.editingPlan?.actual != null
                        ? [widget.editingPlan!.unit]
                        : ['kg', 'sheets'],
                    (value) => setState(() => unit = value!),
                  ),
                  if (errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: savePlan,
                      icon: const Icon(Icons.save),
                      label: Text(isEditing ? 'Save Changes' : 'Create Plan'),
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
