import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item.dart';

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addItem(CartItem item) {
    final existingIndex = state.indexWhere(
      (cartItem) => cartItem.product.id == item.product.id && cartItem.size == item.size,
    );

    if (existingIndex >= 0) {
      // Item already exists, update quantity
      final existingItem = state[existingIndex];
      final updatedItems = List<CartItem>.from(state);
      updatedItems[existingIndex] = existingItem.copyWith(
        quantity: existingItem.quantity + item.quantity,
      );
      state = updatedItems;
    } else {
      // New item, add to cart
      state = [...state, item];
    }
  }

  void removeItem(String productId, String size) {
    state = state.where((item) =>
        !(item.product.id == productId && item.size == size)).toList();
  }

  void updateQuantity(String productId, String size, int quantity) {
    if (quantity <= 0) {
      removeItem(productId, size);
      return;
    }

    final index = state.indexWhere(
      (item) => item.product.id == productId && item.size == size,
    );

    if (index >= 0) {
      final updatedItems = List<CartItem>.from(state);
      updatedItems[index] = updatedItems[index].copyWith(quantity: quantity);
      state = updatedItems;
    }
  }

  void clearCart() {
    state = [];
  }

  double get totalAmount {
    return state.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  int get totalItems {
    return state.fold(0, (sum, item) => sum + item.quantity);
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});


























