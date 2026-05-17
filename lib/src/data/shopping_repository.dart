import 'package:dio/dio.dart';
import 'package:shopping_mini_app/src/models/order.dart';
import 'package:shopping_mini_app/src/models/product.dart';

class ShoppingRepository {
  const ShoppingRepository(this._dio);

  final Dio _dio;

  Future<List<Product>> getProducts() async {
    final res = await _dio.get<List<dynamic>>('/product');
    return (res.data ?? <dynamic>[])
        .map((dynamic item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Product> getProduct(int id) async {
    final res = await _dio.get<Map<String, dynamic>>('/product/$id');
    return Product.fromJson(res.data!);
  }

  /// `quantities` maps productId -> quantity.
  Future<Order> createOrder(Map<int, int> quantities) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/order',
      data: <String, dynamic>{
        'items': quantities.entries
            .map(
              (entry) => <String, dynamic>{
                'productId': entry.key,
                'quantity': entry.value,
              },
            )
            .toList(),
      },
    );
    return Order.fromJson(res.data!);
  }

  Future<List<Order>> getOrders() async {
    final res = await _dio.get<List<dynamic>>('/order');
    return (res.data ?? <dynamic>[])
        .map((dynamic item) => Order.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
