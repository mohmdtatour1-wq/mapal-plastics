import 'package:flutter/material.dart';
import 'models/production_plan.dart';
import 'screens/plans_screen.dart';

void main() {
  runApp(const MyApp());
}

final List<ProductionPlan> productionPlans = [
  ProductionPlan(
    id: 'P-101',
    machine: 'Machine 01',
    product: 'Plastic Sheets',
    date: '2026-12-14',
    shift: 'A',
    target: 1000,
    actual: 800,
    unit: 'kg',
  ),
  ProductionPlan(
    id: 'P-102',
    machine: 'Machine 02',
    product: 'Packaging Sheets',
    date: '2026-12-14',
    shift: 'B',
    target: 600,
    actual: 580,
    unit: 'kg',
  ),
  ProductionPlan(
    id: 'P-103',
    machine: 'Machine 03',
    product: 'Plastic Sheets',
    date: '2026-12-15',
    shift: 'A',
    target: 1200,
    actual: 1250,
    unit: 'kg',
  ),
];

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mapal Plastics',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      home: PlansScreen(plans: productionPlans),
    );
  }
}