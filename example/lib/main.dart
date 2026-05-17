import 'package:flutter/material.dart';
import 'package:shopping_example/fake_shopping_host.dart';
import 'package:shopping_mini_app/shopping_mini_app.dart';

void main() {
  runApp(
    MaterialApp(
      title: 'Shopping Mini App - Dev',
      debugShowCheckedModeBanner: false,
      home: ShoppingMiniApp.create(host: FakeShoppingHost()),
    ),
  );
}
