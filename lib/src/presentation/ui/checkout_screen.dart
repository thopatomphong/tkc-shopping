import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shopping_mini_app/src/presentation/viewmodels/cart_viewmodel.dart';
import 'package:shopping_mini_app/src/core/host_provider.dart';
import 'package:shopping_mini_app/src/data/repositories/shopping_repository_impl.dart';

class CheckoutScreen extends HookConsumerWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartViewModelProvider);
    final placing = useState(false);

    Future<void> placeOrder() async {
      placing.value = true;
      try {
        final quantities = <int, int>{
          for (final item in cart.items) item.product.id: item.quantity,
        };
        final order =
            await ref.read(shoppingRepositoryProvider).createOrder(quantities);
        ref.read(cartViewModelProvider.notifier).clear();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Order #${order.id} placed')),
          );
          Navigator.of(context)
            ..pop()
            ..pop();
        }
      } catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Checkout failed: $error')),
          );
        }
      } finally {
        placing.value = false;
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          for (final item in cart.items)
            ListTile(
              dense: true,
              title: Text(item.product.name),
              trailing: Text('x${item.quantity}  THB ${item.subtotal}'),
            ),
          const Divider(),
          ListTile(
            title: const Text('Total'),
            trailing: Text(
              'THB ${cart.total}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: placing.value || cart.isEmpty ? null : placeOrder,
          child: placing.value
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Place order'),
        ),
      ),
    );
  }
}
