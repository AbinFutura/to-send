import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ui_app/cart/cart_model.dart';


class CartService {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  String get userId => auth.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get cartRef {
    return firestore
        .collection("users")
        .doc(userId)
        .collection("cart");  
  }

  /// Load Cart
  Future<List<CartModel>> loadCart() async {
    final snapshot = await cartRef.orderBy("addedAt", descending: true).get();

    return snapshot.docs
        .map((doc) => CartModel.fromJson(doc.data()))
        .toList();
  }

  /// Add To Cart
  Future<void> addToCart(CartModel cart) async {
    final doc = await cartRef.doc(cart.productId).get();

    if (doc.exists) {
      final quantity = doc.data()?["quantity"] ?? 1;

      await cartRef.doc(cart.productId).update({
        "quantity": quantity + 1,
      });
    } else {
      await cartRef.doc(cart.productId).set(
            cart.toJson(),
          );
    }
  }

  /// Increase Quantity
  Future<void> increaseQuantity(String productId) async {
    final doc = await cartRef.doc(productId).get();

    if (!doc.exists) return;

    final quantity = doc.data()?["quantity"] ?? 1;

    await cartRef.doc(productId).update({
      "quantity": quantity + 1,
    });
  }

  /// Decrease Quantity
  Future<void> decreaseQuantity(String productId) async {
    final doc = await cartRef.doc(productId).get();

    if (!doc.exists) return;

    final quantity = doc.data()?["quantity"] ?? 1;

    if (quantity > 1) {
      await cartRef.doc(productId).update({
        "quantity": quantity - 1,
      });
    } else {
      await cartRef.doc(productId).delete();
    }
  }

  /// Remove Item
  Future<void> removeItem(String productId) async {
    await cartRef.doc(productId).delete();
  }

  /// Clear Cart
  Future<void> clearCart() async {
    final snapshot = await cartRef.get();

    final batch = firestore.batch();

    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }
}