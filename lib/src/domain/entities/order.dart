import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shopping_mini_app/src/domain/entities/product.dart';

part 'order.freezed.dart';
part 'order.g.dart';

@freezed
class OrderItem with _$OrderItem {
  const factory OrderItem({
    required Product product,
    required int quantity,
    required int subtotal,
  }) = _OrderItem;

  factory OrderItem.fromJson(Map<String, dynamic> json) =>
      _$OrderItemFromJson(json);
}

@freezed
class Order with _$Order {
  const factory Order({
    required int id,
    required int userId,
    required List<OrderItem> items,
    required int total,
    required DateTime createdAt,
  }) = _Order;

  factory Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);
}
