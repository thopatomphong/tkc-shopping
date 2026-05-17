import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shopping_mini_app/src/core/host_provider.dart';
import 'package:shopping_mini_app/src/data/repositories/shopping_repository_impl.dart';
import 'package:shopping_mini_app/src/domain/entities/order.dart';

part 'order_history_viewmodel.g.dart';

@riverpod
Future<List<Order>> orderHistoryViewModel(OrderHistoryViewModelRef ref) {
  return ref.watch(shoppingRepositoryProvider).getOrders();
}

@riverpod
Future<Order> orderDetailViewModel(OrderDetailViewModelRef ref, int id) {
  return ref.watch(shoppingRepositoryProvider).getOrder(id);
}
