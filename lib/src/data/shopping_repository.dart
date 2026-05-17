import 'package:shopping_mini_app/src/data/shopping_api_service.dart';
import 'package:shopping_mini_app/src/domain/entities/order.dart';
import 'package:shopping_mini_app/src/domain/entities/product.dart';

class ShoppingRepository {
  const ShoppingRepository(this._apiService);

  final ShoppingApiService _apiService;

  Future<List<Product>> getProducts() async {
    final data = await _apiService.fetchProducts();
    return data
        .map((dynamic item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Product> getProduct(int id) async {
    final data = await _apiService.fetchProduct(id);
    return Product.fromJson(data);
  }

  Future<Order> createOrder(Map<int, int> quantities) async {
    final items = quantities.entries
        .map(
          (entry) => <String, dynamic>{
            'productId': entry.key,
            'quantity': entry.value,
          },
        )
        .toList();
    final data = await _apiService.createOrder(items);
    return Order.fromJson(data);
  }

  Future<List<Order>> getOrders() async {
    final data = await _apiService.fetchOrders();
    return data
        .map((dynamic item) => Order.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Order> getOrder(int id) async {
    final data = await _apiService.fetchOrder(id);
    return Order.fromJson(data);
  }
}
