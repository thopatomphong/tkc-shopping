import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shopping_mini_app/src/cart/cart_controller.dart';
import 'package:shopping_mini_app/src/data/product_providers.dart';
import 'package:shopping_mini_app/src/ui/cart_screen.dart';
import 'package:shopping_mini_app/src/ui/order_history_screen.dart';
import 'package:shopping_mini_app/src/ui/product_detail_screen.dart';
import 'package:shopping_mini_app/src/ui/widgets/states.dart';

class ProductListScreen extends ConsumerWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productListProvider);
    final cartCount = ref.watch(cartControllerProvider).count;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.receipt_long),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const OrderHistoryScreen(),
              ),
            ),
          ),
          Stack(
            alignment: Alignment.center,
            children: <Widget>[
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const CartScreen()),
                ),
              ),
              if (cartCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 9,
                    backgroundColor: Colors.red,
                    child: Text(
                      '$cartCount',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: products.when(
        loading: () => const LoadingState(),
        error: (error, _) => ErrorStateView(
          message: '$error',
          onRetry: () => ref.invalidate(productListProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(message: 'No products available');
          }
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final product = items[index];
              return ListTile(
                leading: Image.network(
                  product.image,
                  width: 48,
                  height: 48,
                  errorBuilder: (_, __, ___) => const Icon(Icons.image),
                ),
                title: Text(product.name),
                subtitle: Text('THB ${product.price}'),
                trailing: IconButton(
                  icon: const Icon(Icons.add_shopping_cart),
                  onPressed: () {
                    ref.read(cartControllerProvider.notifier).add(product);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${product.name} added to cart')),
                    );
                  },
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ProductDetailScreen(productId: product.id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
