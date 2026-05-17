import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shopping_mini_app/src/presentation/viewmodels/cart_viewmodel.dart';
import 'package:shopping_mini_app/src/domain/entities/product.dart';

Product _product(int id, int price) => Product(
      id: id,
      name: 'P$id',
      description: '',
      price: price,
      image: '',
    );

void main() {
  late ProviderContainer container;

  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  test('adding a product twice increments its quantity', () {
    final cart = container.read(cartViewModelProvider.notifier);
    cart.add(_product(1, 100));
    cart.add(_product(1, 100));
    final state = container.read(cartViewModelProvider);
    expect(state.items.single.quantity, 2);
  });

  test('total sums every line subtotal', () {
    final cart = container.read(cartViewModelProvider.notifier);
    cart.add(_product(1, 100));
    cart.add(_product(2, 250));
    cart.add(_product(2, 250));
    expect(container.read(cartViewModelProvider).total, 100 + 250 + 250);
  });

  test('decrement to zero removes the line', () {
    final cart = container.read(cartViewModelProvider.notifier);
    cart.add(_product(1, 100));
    cart.decrement(1);
    expect(container.read(cartViewModelProvider).items, isEmpty);
  });

  test('remove deletes the line regardless of quantity', () {
    final cart = container.read(cartViewModelProvider.notifier);
    cart
      ..add(_product(1, 100))
      ..add(_product(1, 100));
    cart.remove(1);
    expect(container.read(cartViewModelProvider).items, isEmpty);
  });

  test('clear empties the cart', () {
    final cart = container.read(cartViewModelProvider.notifier);
    cart
      ..add(_product(1, 100))
      ..add(_product(2, 200));
    cart.clear();
    expect(container.read(cartViewModelProvider).items, isEmpty);
    expect(container.read(cartViewModelProvider).total, 0);
  });
}
