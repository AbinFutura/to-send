import 'package:flutter/material.dart';
import 'package:ui_app/cart/cart_model.dart';
import 'package:ui_app/cart/cart_service.dart';
import 'package:ui_app/firebase/toast_helper.dart';
import 'package:ui_app/shop/models/product_model.dart';

class CartProvider extends ChangeNotifier {
  final CartService _cartService = CartService();

  List<CartModel> cartItems = [];

  bool isLoading = false;
  bool isButtonLoading = false;

  String? error;

  /// -------------------------
  /// LOAD CART
  /// -------------------------

  Future<void> loadCart() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      cartItems = await _cartService.loadCart();
    } catch (e) {
      error = e.toString();
    }

    isLoading = false;
    notifyListeners();
  }

  /// -------------------------
  /// ADD TO CART
  /// -------------------------

  Future<void> addToCart(ProductModel product) async {
    if (isButtonLoading) return;

    isButtonLoading = true;
    notifyListeners();

    try {
      final cartItem = CartModel.fromProduct(product);

      await _cartService.addToCart(cartItem);

      await loadCart();

      ToastHelper.show("Added to Cart");
    } catch (e) {
      error = e.toString();

      ToastHelper.show(error!);
    }

    isButtonLoading = false;
    notifyListeners();
  }

  /// -------------------------
  /// INCREASE QUANTITY
  /// -------------------------

  Future<void> increaseQuantity(String productId) async {
    try {
      await _cartService.increaseQuantity(productId);

      await loadCart();
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }

  /// -------------------------
  /// DECREASE QUANTITY
  /// -------------------------

  Future<void> decreaseQuantity(String productId) async {
    try {
      await _cartService.decreaseQuantity(productId);

      await loadCart();
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }

  /// -------------------------
  /// REMOVE ITEM
  /// -------------------------

  Future<void> removeItem(String productId) async {
    try {
      await _cartService.removeItem(productId);

      await loadCart();

      ToastHelper.show("Item Removed");
    } catch (e) {
      error = e.toString();

      ToastHelper.show(error!);
    }
    notifyListeners();
  }

  /// -------------------------
  /// CLEAR CART
  /// -------------------------

  Future<void> clearCart() async {
    try {
      await _cartService.clearCart();

      cartItems.clear();

      ToastHelper.show("Cart Cleared");
    } catch (e) {
      error = e.toString();

      ToastHelper.show(error!);
    }

    notifyListeners();
  }

  /// -------------------------
  /// TOTAL ITEMS
  /// -------------------------

  int getTotalItems() {
    int total = 0;

    for (final item in cartItems) {
      total += item.quantity ?? 0;
    }

    return total;
  }

  /// -------------------------
  /// TOTAL PRICE
  /// -------------------------

  double getTotalPrice() {
    double total = 0;

    for (final item in cartItems) {
      total += (item.price ?? 0) * (item.quantity ?? 0);
    }

    return total;
  }
}
