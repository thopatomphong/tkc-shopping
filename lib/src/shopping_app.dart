import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shopping_mini_app/src/core/host_provider.dart';
import 'package:shopping_mini_app/src/core/shopping_host.dart';
import 'package:shopping_mini_app/src/presentation/ui/product_list_screen.dart';

/// Public entry point for the Shopping Mini App.
///
/// The Core App calls `ShoppingMiniApp.create(host: ...)` and places the
/// returned widget on its own navigation stack. The Mini App runs under its
/// own ProviderScope and Navigator; the host is the only shared surface.
class ShoppingMiniApp {
  const ShoppingMiniApp._();

  static Widget create({required ShoppingHost host}) {
    return ProviderScope(
      overrides: <Override>[
        shoppingHostProvider.overrideWithValue(host),
      ],
      child: _ShoppingRoot(host: host),
    );
  }
}

class _ShoppingRoot extends StatelessWidget {
  const _ShoppingRoot({required this.host});

  final ShoppingHost host;

  @override
  Widget build(BuildContext context) {
    final navigatorKey = GlobalKey<NavigatorState>();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final nav = navigatorKey.currentState;
        if (nav != null && nav.canPop()) {
          nav.pop();
        } else {
          host.onExit();
        }
      },
      child: Navigator(
        key: navigatorKey,
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (_) => const ProductListScreen(),
        ),
      ),
    );
  }
}
