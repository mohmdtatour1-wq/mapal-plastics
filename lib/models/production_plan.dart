class ProductionPlan {
  final String id;
  final String machine;
  final String product;
  final String date;
  final String shift;
  final double target;
  final String unit;
  double? actual;
  final List<ProductionEntry> entries;

  ProductionPlan({
    required this.id,
    required this.machine,
    required this.product,
    required this.date,
    required this.shift,
    required this.target,
    required this.unit,
    this.actual,
    List<ProductionEntry>? entries,
  }) : entries = entries ?? [];
}

class ProductionEntry {
  final double quantity;
  final DateTime recordedAt;
  final String machine;
  final String product;
  final String date;
  final String shift;
  final String unit;
  ProductionEntry({
    required this.quantity,
    required this.recordedAt,
    required this.machine,
    required this.product,
    required this.date,
    required this.shift,
    required this.unit,
  });
}
