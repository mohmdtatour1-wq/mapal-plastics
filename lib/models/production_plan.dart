class ProductionPlan {
  final String id;
  final String machine;
  final String product;
  final String date;
  final String shift;
  final double target;
  final String unit;
  double? actual;

  ProductionPlan({
    required this.id,
    required this.machine,
    required this.product,
    required this.date,
    required this.shift,
    required this.target,
    required this.unit,
    this.actual,
  });
}