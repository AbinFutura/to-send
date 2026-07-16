import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ui_app/cart/cart_view_model.dart';
import 'package:ui_app/cart/widgets/dialog_helper.dart';


import 'widgets/cart_item_card.dart';
import 'widgets/cart_loading.dart';
import 'widgets/cart_summary.dart';
import 'widgets/empty_cart.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CartProvider>().loadCart();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Cart"),
        centerTitle: false,
      ),

      body: Builder(
        builder: (context) {

          if (provider.isLoading) {
            return const CartLoading();
          }

          if (provider.error != null) {
            return Center(
              child: Text(provider.error!),
            );
          }

          if (provider.cartItems.isEmpty) {
            return EmptyCart(
              onContinueShopping: () {
                Navigator.pop(context);
              },
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              16,
              16,
              16,
              120,
            ),
            itemCount: provider.cartItems.length,
            itemBuilder: (context, index) {
              final item = provider.cartItems[index];

              return CartItemCard(
                cartItem: item,

                onIncrease: () {
                  provider.increaseQuantity(
                    item.productId!,
                  );
                },

                onDecrease: () {
                  provider.decreaseQuantity(
                    item.productId!,
                  );
                },

                onRemove: () {
                  DialogHelper.show(
                    context: context,
                    title: "Remove Item",
                    message:
                        "Do you want to remove this item from your cart?",
                    onConfirm: () {
                      provider.removeItem(
                        item.productId!,
                      );

                      Navigator.pop(context);
                    },
                  );
                },
              );
            },
          );
        },
      ),

      bottomNavigationBar:
          provider.cartItems.isEmpty || provider.isLoading
              ? null
              : CartSummary(
                  totalItems:
                      provider.getTotalItems(),
                  totalPrice:
                      provider.getTotalPrice(),
                  onCheckout: null,
                ),
    );
  }
}