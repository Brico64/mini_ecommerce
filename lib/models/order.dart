class OrderModel {
  final String id;
  final double total;
  final DateTime createdAt;
  final int itemsCount;

  const OrderModel({
    required this.id,
    required this.total,
    required this.createdAt,
    required this.itemsCount,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'total': total,
        'createdAt': createdAt.toIso8601String(),
        'itemsCount': itemsCount,
      };

  factory OrderModel.fromJson(Map<String, dynamic> j) => OrderModel(
        id: j['id'] as String,
        total: (j['total'] as num).toDouble(),
        createdAt: DateTime.parse(j['createdAt'] as String),
        itemsCount: (j['itemsCount'] as num).toInt(),
      );
}