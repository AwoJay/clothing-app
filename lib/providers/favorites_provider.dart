import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/home_content.dart';

class FavoritesNotifier extends StateNotifier<List<Product>> {
  FavoritesNotifier() : super([]);

  void addFavorite(Product product) {
    if (!state.any((p) => p.id == product.id)) {
      state = [...state, product];
    }
  }

  void removeFavorite(String productId) {
    state = state.where((p) => p.id != productId).toList();
  }

  void toggleFavorite(Product product) {
    if (isFavorite(product.id)) {
      removeFavorite(product.id ?? '');
    } else {
      addFavorite(product);
    }
  }

  bool isFavorite(String? productId) {
    if (productId == null) return false;
    return state.any((p) => p.id == productId);
  }

  void clearFavorites() {
    state = [];
  }
}

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, List<Product>>((ref) {
  return FavoritesNotifier();
});

// Helper provider to check if a product is favorited
final isFavoriteProvider = Provider.family<bool, String?>((ref, productId) {
  final favorites = ref.watch(favoritesProvider);
  if (productId == null) return false;
  return favorites.any((p) => p.id == productId);
});

