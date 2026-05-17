import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shopping_mini_app/src/presentation/viewmodels/product_list_viewmodel.dart';
import 'package:shopping_mini_app/src/core/host_provider.dart';
import 'package:shopping_mini_app/src/domain/entities/product.dart';
import 'package:shopping_mini_app/src/core/shopping_host.dart';
import 'package:shopping_mini_app/src/presentation/ui/product_list_screen.dart';

class _StubHost implements ShoppingHost {
  @override
  Dio get httpClient => Dio(BaseOptions(baseUrl: 'http://test'));

  @override
  String get apiBaseUrl => 'http://test';

  @override
  void onExit() {}
}

void main() {
  testWidgets('product list shows a spinner while loading', (tester) async {
    final pendingProducts = Completer<List<Product>>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          shoppingHostProvider.overrideWithValue(_StubHost()),
          productListViewModelProvider
              .overrideWith((ref) => pendingProducts.future),
        ],
        child: const MaterialApp(home: ProductListScreen()),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
