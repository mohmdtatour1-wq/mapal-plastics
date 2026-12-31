import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/production_plan.dart';

class ProductionStorage {
  static const String key = 'mapal_production_plans';

  static Future<void> save(List<ProductionPlan> plans) async {
    final prefs = await SharedPreferences.getInstance();

    final data = plans
        .map(
          (plan) => {
            'id': plan.id,
            'machine': plan.machine,
            'product': plan.product,
            'date': plan.date,
            'shift': plan.shift,
            'target': plan.target,
            'unit': plan.unit,
            'actual': plan.actual,
            'entries': plan.entries
                .map(
                  (entry) => {
                    'quantity': entry.quantity,
                    'recordedAt': entry.recordedAt.toIso8601String(),
                    'machine': entry.machine,
                    'product': entry.product,
                    'date': entry.date,
                    'shift': entry.shift,
                    'unit': entry.unit,
                  },
                )
                .toList(),
          },
        )
        .toList();

    final saved = await prefs.setString(key, jsonEncode(data));

    if (!saved) {
      throw StateError('Unable to save production plans');
    }
  }

  static Future<List<ProductionPlan>?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(key);

    if (data == null) return null;

    final List<dynamic> decoded = jsonDecode(data);

    return decoded.map((item) {
      return ProductionPlan(
        id: item['id'],
        machine: item['machine'],
        product: item['product'],
        date: item['date'],
        shift: item['shift'],
        target: (item['target'] as num).toDouble(),
        unit: item['unit'],
        actual: (item['actual'] as num?)?.toDouble(),
        entries: (item['entries'] as List<dynamic>? ?? [])
            .map(
              (entry) => ProductionEntry(
                quantity: (entry['quantity'] as num).toDouble(),
                recordedAt: DateTime.parse(entry['recordedAt'] as String),
                machine: entry['machine'] as String,
                product: entry['product'] as String,
                date: entry['date'] as String,
                shift: entry['shift'] as String,
                unit: entry['unit'] as String,
              ),
            )
            .toList(),
      );
    }).toList();
  }
}
