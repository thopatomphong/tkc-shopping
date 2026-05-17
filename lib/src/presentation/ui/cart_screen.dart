import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shopping_mini_app/src/presentation/viewmodels/cart_viewmodel.dart';
import 'package:shopping_mini_app/src/presentation/ui/checkout_screen.dart';
import 'package:shopping_mini_app/src/presentation/ui/widgets/states.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartViewModelProvider);
    final notifier = ref.read(cartViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: cart.isEmpty
          ? const EmptyState(message: 'Your cart is empty')
          : ListView(
              children: <Widget>[
                for (final item in cart.items)
                  ListTile(
                    title: Text(item.product.name),
                    subtitle: Text(
                      'THB ${item.product.price} x ${item.quantity}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () => notifier.decrement(item.product.id),
                        ),
                        Text('${item.quantity}'),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () => notifier.add(item.product),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => notifier.remove(item.product.id),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'Total: THB ${cart.total}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const CheckoutScreen(),
                      ),
                    ),
                    child: const Text('Checkout'),
                  ),
                ],
              ),
            ),
    );
  }
}
