import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shopping_mini_app/src/core/host_provider.dart';
import 'package:shopping_mini_app/src/data/repositories/shopping_repository_impl.dart';
import 'package:shopping_mini_app/src/domain/entities/order.dart';

part 'order_providers.g.dart';

@riverpod
Future<List<Order>> orderHistory(OrderHistoryRef ref) {
  return ref.watch(shoppingRepositoryProvider).getOrders();
}

@riverpod
Future<Order> orderDetail(OrderDetailRef ref, int id) {
  return ref.watch(shoppingRepositoryProvider).getOrder(id);
}
