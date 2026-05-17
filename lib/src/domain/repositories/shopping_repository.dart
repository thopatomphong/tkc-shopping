import 'package:shopping_mini_app/src/domain/entities/order.dart';
import 'package:shopping_mini_app/src/domain/entities/product.dart';

abstract class IShoppingRepository {
  Future<List<Product>> getProducts();
  Future<Product> getProduct(int id);
  Future<List<Order>> getOrders();
  Future<Order> getOrder(int id);
  Future<Order> createOrder(Map<int, int> quantities);
}
