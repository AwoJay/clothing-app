import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/home_content.dart';
import '../services/home_content_service.dart';
import '../providers/admin_provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/filter_dialog.dart';

final shoppingContentProvider = FutureProvider.family<ShoppingContentData, String>((ref, category) async {
  final service = HomeContentService();
  final categories = await service.getCategories();
  final products = await service.getProducts(category: category == 'All' ? null : category);
  return ShoppingContentData(
    categories: categories,
    products: products,
  );
});

class ShoppingContentData {
  final List<Category> categories;
  final List<Product> products;

  ShoppingContentData({
    required this.categories,
    required this.products,
  });
}

class ShoppingScreen extends ConsumerStatefulWidget {
  const ShoppingScreen({super.key});

  @override
  ConsumerState<ShoppingScreen> createState() => _ShoppingScreenState();
}

class _ShoppingScreenState extends ConsumerState<ShoppingScreen> {
  String _selectedCategory = 'All';
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  FilterOptions _filterOptions = FilterOptions();
  bool _showAllProducts = false; // Toggle for "See All" functionality

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }


  List<Product> _filterProducts(
      List<Product> products, String searchQuery, List<Category> categories) {
    var filtered = products;

    // Apply search filter
    if (searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      filtered = filtered.where((product) {
        return product.name.toLowerCase().contains(query) ||
            product.description.toLowerCase().contains(query) ||
            product.category.toLowerCase().contains(query);
      }).toList();
    }

    // Apply gender filter
    if (_filterOptions.gender != null && _filterOptions.gender != 'All') {
      filtered = filtered.where((product) {
        if (_filterOptions.gender == 'Not Defined') {
          return product.gender == null || product.gender!.isEmpty;
        }
        return product.gender?.toLowerCase() == _filterOptions.gender!.toLowerCase();
      }).toList();
    }

    // Apply price range filter
    filtered = filtered.where((product) {
      return product.price >= _filterOptions.minPrice &&
          product.price <= _filterOptions.maxPrice;
    }).toList();

    // Apply category filter (if not "All")
    if (_filterOptions.selectedCategory != null &&
        _filterOptions.selectedCategory != 'All') {
      // Get category name from the selected category ID
      final selectedCategory = categories.firstWhere(
        (c) => c.id == _filterOptions.selectedCategory,
        orElse: () => Category(id: null, name: ''),
      );
      if (selectedCategory.name.isNotEmpty) {
        filtered = filtered.where((product) {
          return product.category.toLowerCase() ==
              selectedCategory.name.toLowerCase();
        }).toList();
      }
    }

    // Apply rating filter
    if (_filterOptions.selectedRatings.isNotEmpty) {
      filtered = filtered.where((product) {
        if (product.rating == null) return false;
        return _filterOptions.selectedRatings.contains(product.rating!.round());
      }).toList();
    }

    return filtered;
  }

  Future<void> _showFilterDialog(
      BuildContext context, List<Category> categories) async {
    final result = await showDialog<FilterOptions>(
      context: context,
      builder: (context) => FilterDialog(
        initialFilters: _filterOptions,
        categories: categories.map((c) => {
          'id': c.id ?? '',
          'name': c.name,
        }).toList(),
      ),
    );

    if (result != null) {
      setState(() {
        _filterOptions = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final shoppingContentAsync = ref.watch(shoppingContentProvider(_selectedCategory));
    final isAdminAsync = ref.watch(adminStatusProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: SafeArea(
        child: shoppingContentAsync.when(
          data: (data) {
            final filteredProducts = _filterProducts(
              data.products,
              _searchController.text,
              data.categories,
            );
            return _buildContent(context, data, filteredProducts, isAdminAsync);
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                Text(
                  'Error loading products: $error',
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    ref.invalidate(shoppingContentProvider);
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(context, isAdminAsync),
    );
  }

  Widget _buildContent(
    BuildContext context,
    ShoppingContentData data,
    List<Product> filteredProducts,
    AsyncValue<bool> isAdminAsync,
  ) {
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(shoppingContentProvider);
        await ref.read(shoppingContentProvider(_selectedCategory).future);
      },
      color: const Color(0xFF2196F3),
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // Search Bar and Filter
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A2A2A),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TextField(
                        controller: _searchController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          hintText: 'Explore Fashion',
                          hintStyle: TextStyle(color: Colors.white54),
                          prefixIcon: Icon(Icons.search, color: Colors.white54),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {}); // Trigger rebuild to filter products
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: _filterOptions.hasActiveFilters
                          ? const Color(0xFF2196F3)
                          : const Color(0xFF2A2A2A),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.tune, color: Colors.white),
                      onPressed: () {
                        _showFilterDialog(context, data.categories);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Category Filters
          SliverToBoxAdapter(
            child: SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: data.categories.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    // "All" button
                    final isSelected = _selectedCategory == 'All';
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: const Text('...'),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategory = 'All';
                          });
                          ref.invalidate(shoppingContentProvider);
                        },
                        backgroundColor: const Color(0xFF2A2A2A),
                        selectedColor: const Color(0xFF2196F3),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.white70,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                    );
                  }
                  final category = data.categories[index - 1];
                  final isSelected = _selectedCategory == category.id;
                  final displayName = category.name.length > 8
                      ? '${category.name.substring(0, 8)}...'
                      : category.name;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(displayName),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          _selectedCategory = category.id ?? 'All';
                        });
                        ref.invalidate(shoppingContentProvider);
                      },
                      backgroundColor: const Color(0xFF2A2A2A),
                      selectedColor: const Color(0xFF2196F3),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.white70,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                  );
                },
              ),
            ),
          ),

          // Special For You Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _showAllProducts ? 'All Products' : 'Special For You',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _showAllProducts = !_showAllProducts;
                      });
                    },
                    child: Text(
                      _showAllProducts ? 'Show Less' : 'See All',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF2196F3),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Product Grid
          if (filteredProducts.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.shopping_bag_outlined,
                      size: 64,
                      color: Colors.white54,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _searchController.text.isEmpty && !_filterOptions.hasActiveFilters
                          ? 'No products found'
                          : 'No products match your filters',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.65,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 16,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    // Show only first 4 products if "See All" is not toggled
                    final displayProducts = _showAllProducts
                        ? filteredProducts
                        : filteredProducts.take(4).toList();
                    
                    if (index >= displayProducts.length) {
                      return null;
                    }
                    
                    final product = displayProducts[index];
                    return _buildProductCard(context, product);
                  },
                  childCount: _showAllProducts
                      ? filteredProducts.length
                      : filteredProducts.length > 4 ? 4 : filteredProducts.length,
                ),
              ),
            ),

          // Bottom padding
          const SliverToBoxAdapter(
            child: SizedBox(height: 80),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Product product) {
    final favoritesNotifier = ref.read(favoritesProvider.notifier);
    final isFavorite = ref.watch(isFavoriteProvider(product.id));
    
    return GestureDetector(
      onTap: () {
        context.push('/product-details', extra: product);
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          Expanded(
            flex: 3,
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                  ),
                  child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                      ? ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(12),
                            topRight: Radius.circular(12),
                          ),
                          child: Image.network(
                            product.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(
                                child: Icon(
                                  Icons.image_not_supported,
                                  color: Colors.grey,
                                  size: 48,
                                ),
                              );
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return const Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFF2196F3),
                                ),
                              );
                            },
                          ),
                        )
                      : const Center(
                          child: Icon(
                            Icons.image_not_supported,
                            color: Colors.grey,
                            size: 48,
                          ),
                        ),
                ),
                // Favorite Button
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () {
                      favoritesNotifier.toggleFavorite(product);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite ? Colors.red : Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Product Details
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Category
                  Text(
                    product.category,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  // Product Name
                  Text(
                    product.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Spacer(),
                  // Price
                  Row(
                    children: [
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (product.originalPrice != null &&
                          product.originalPrice! > product.price) ...[
                        const SizedBox(width: 8),
                        Text(
                          '\$${product.originalPrice!.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 14,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context, AsyncValue<bool> isAdminAsync) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF2A2A2A),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        backgroundColor: const Color(0xFF2A2A2A),
        selectedItemColor: const Color(0xFF2196F3),
        unselectedItemColor: Colors.white70,
        currentIndex: 1, // Shopping is selected
        type: BottomNavigationBarType.fixed,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'Shopping',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Cart',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
          BottomNavigationBarItem(
            icon: isAdminAsync.valueOrNull == true
                ? const Icon(Icons.admin_panel_settings)
                : const Icon(Icons.person),
            label: isAdminAsync.valueOrNull == true ? 'Admin' : 'Profile',
          ),
        ],
        onTap: (index) {
          switch (index) {
            case 0:
              context.go('/home');
              break;
            case 1:
              // Already on shopping page
              break;
            case 2:
              context.go('/cart');
              break;
            case 3:
              context.go('/favorites');
              break;
            case 4:
              if (isAdminAsync.valueOrNull == true) {
                context.go('/admin/dashboard');
              } else {
                context.go('/profile');
              }
              break;
          }
        },
      ),
    );
  }
}

