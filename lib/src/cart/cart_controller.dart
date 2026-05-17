import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shopping_mini_app/src/domain/entities/cart_item.dart';
import 'package:shopping_mini_app/src/domain/entities/product.dart';

part 'cart_controller.g.dart';

class CartState {
  const CartState(this.items);

  final List<CartItem> items;

  int get total => items.fold(0, (sum, item) => sum + item.subtotal);

  int get count => items.fold(0, (sum, item) => sum + item.quantity);

  bool get isEmpty => items.isEmpty;
}

@riverpod
class CartController extends _$CartController {
  @override
  CartState build() => const CartState(<CartItem>[]);

  void add(Product product) {
    final items = <CartItem>[...state.items];
    final index = items.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      items[index] = items[index].copyWith(
        quantity: items[index].quantity + 1,
      );
    } else {
      items.add(CartItem(product: product, quantity: 1));
    }
    state = CartState(items);
  }

  void decrement(int productId) {
    final items = <CartItem>[];
    for (final item in state.items) {
      if (item.product.id != productId) {
        items.add(item);
      } else if (item.quantity > 1) {
        items.add(item.copyWith(quantity: item.quantity - 1));
      }
    }
    state = CartState(items);
  }

  void remove(int productId) {
    state = CartState(
      state.items.where((item) => item.product.id != productId).toList(),
    );
  }

  void clear() => state = const CartState(<CartItem>[]);
}
