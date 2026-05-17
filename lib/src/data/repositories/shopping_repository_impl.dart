import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shopping_mini_app/src/core/host_provider.dart';
import 'package:shopping_mini_app/src/data/datasources/shopping_api_service.dart';
import 'package:shopping_mini_app/src/domain/entities/order.dart';
import 'package:shopping_mini_app/src/domain/entities/product.dart';
import 'package:shopping_mini_app/src/domain/repositories/shopping_repository.dart';

part 'shopping_repository_impl.g.dart';

class ShoppingRepositoryImpl implements IShoppingRepository {
  const ShoppingRepositoryImpl({required ShoppingApiService apiService})
      : _apiService = apiService;

  final ShoppingApiService _apiService;

  @override
  Future<List<Product>> getProducts() async {
    final data = await _apiService.fetchProducts();
    return data
        .map((dynamic item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Product> getProduct(int id) async {
    final data = await _apiService.fetchProduct(id);
    return Product.fromJson(data);
  }

  @override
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

  @override
  Future<List<Order>> getOrders() async {
    final data = await _apiService.fetchOrders();
    return data
        .map((dynamic item) => Order.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Order> getOrder(int id) async {
    final data = await _apiService.fetchOrder(id);
    return Order.fromJson(data);
  }
}

@riverpod
IShoppingRepository shoppingRepository(ShoppingRepositoryRef ref) {
  final apiService = ref.watch(shoppingApiServiceProvider);
  return ShoppingRepositoryImpl(apiService: apiService);
}
