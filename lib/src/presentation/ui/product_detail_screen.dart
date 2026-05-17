import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shopping_mini_app/src/presentation/viewmodels/cart_viewmodel.dart';
import 'package:shopping_mini_app/src/presentation/viewmodels/product_list_viewmodel.dart';
import 'package:shopping_mini_app/src/presentation/ui/widgets/states.dart';

class ProductDetailScreen extends ConsumerWidget {
  const ProductDetailScreen({required this.productId, super.key});

  final int productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref.watch(productDetailViewModelProvider(productId));
    return Scaffold(
      appBar: AppBar(title: const Text('Product')),
      body: product.when(
        loading: () => const LoadingState(),
        error: (error, _) => ErrorStateView(
          message: '$error',
          onRetry: () =>
              ref.invalidate(productDetailViewModelProvider(productId)),
        ),
        data: (item) => ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Image.network(
              item.image,
              height: 200,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) =>
                  const SizedBox(height: 200, child: Icon(Icons.image)),
            ),
            const SizedBox(height: 16),
            Text(item.name, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'THB ${item.price}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text(item.description),
          ],
        ),
      ),
      bottomNavigationBar: product.maybeWhen(
        data: (item) => Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: () {
              ref.read(cartViewModelProvider.notifier).add(item);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Added to cart')),
              );
            },
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Add to cart'),
          ),
        ),
        orElse: () => const SizedBox.shrink(),
      ),
    );
  }
}
