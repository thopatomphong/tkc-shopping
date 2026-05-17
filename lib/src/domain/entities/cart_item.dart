import 'package:shopping_mini_app/src/domain/entities/product.dart';

/// A cart line. Cart state lives entirely on the client until checkout.
class CartItem {
  const CartItem({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  int get subtotal => product.price * quantity;

  CartItem copyWith({int? quantity}) =>
      CartItem(product: product, quantity: quantity ?? this.quantity);
}
