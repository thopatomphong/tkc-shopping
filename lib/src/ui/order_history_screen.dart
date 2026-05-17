import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shopping_mini_app/src/data/order_providers.dart';
import 'package:shopping_mini_app/src/ui/widgets/states.dart';

class OrderHistoryScreen extends ConsumerWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(orderHistoryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Order History')),
      body: orders.when(
        loading: () => const LoadingState(),
        error: (error, _) => ErrorStateView(
          message: '$error',
          onRetry: () => ref.invalidate(orderHistoryProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(message: 'No orders yet');
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(orderHistoryProvider),
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final order = items[index];
                return ExpansionTile(
                  title: Text('Order #${order.id} - THB ${order.total}'),
                  subtitle: Text('${order.createdAt.toLocal()}'),
                  children: <Widget>[
                    for (final line in order.items)
                      ListTile(
                        dense: true,
                        title: Text(line.product.name),
                        trailing: Text(
                          'x${line.quantity}  THB ${line.subtotal}',
                        ),
                      ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}
