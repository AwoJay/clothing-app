import '../models/home_content.dart';
import 'supabase_service.dart';

class HomeContentService {
  // Banners
  Future<List<HomeBanner>> getBanners() async {
    try {
      final response = await SupabaseService.client
          .from('home_banners')
          .select()
          .eq('is_active', true)
          .order('order');

      return (response as List)
          .map((json) => HomeBanner.fromJson(json))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<HomeBanner> saveBanner(HomeBanner banner) async {
    // Retry logic for network issues
    int maxRetries = 3;
    int retryCount = 0;
    
    while (retryCount < maxRetries) {
      try {
        if (banner.id == null) {
          final response = await SupabaseService.client
              .from('home_banners')
              .insert(banner.toJson())
              .select()
              .single();
          return HomeBanner.fromJson(response);
        } else {
          await SupabaseService.client
              .from('home_banners')
              .update(banner.toJson())
              .eq('id', banner.id!);
          return banner;
        }
      } catch (e) {
        retryCount++;
        if (retryCount >= maxRetries) {
          rethrow; // Re-throw if all retries failed
        }
        // Wait before retrying (exponential backoff)
        await Future.delayed(Duration(milliseconds: 500 * retryCount));
      }
    }
    return banner;
  }

  Future<void> deleteBanner(String id) async {
    await SupabaseService.client.from('home_banners').delete().eq('id', id);
  }

  // Products
  Future<List<Product>> getProducts({String? category}) async {
    try {
      var query = SupabaseService.client
          .from('products')
          .select()
          .eq('is_active', true);

      if (category != null && category != 'All') {
        query = query.eq('category', category);
      }

      final response = await query;

      return (response as List).map((json) => Product.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<Product> saveProduct(Product product) async {
    // Retry logic for network issues
    int maxRetries = 3;
    int retryCount = 0;
    
    while (retryCount < maxRetries) {
      try {
        if (product.id == null) {
          final response = await SupabaseService.client
              .from('products')
              .insert(product.toJson())
              .select()
              .single();
          return Product.fromJson(response);
        } else {
          await SupabaseService.client
              .from('products')
              .update(product.toJson())
              .eq('id', product.id!);
          return product;
        }
      } catch (e) {
        retryCount++;
        if (retryCount >= maxRetries) {
          rethrow; // Re-throw if all retries failed
        }
        // Wait before retrying (exponential backoff)
        await Future.delayed(Duration(milliseconds: 500 * retryCount));
      }
    }
    return product;
  }

  Future<void> deleteProduct(String id) async {
    await SupabaseService.client.from('products').delete().eq('id', id);
  }

  // Categories
  Future<List<Category>> getCategories() async {
    try {
      final response = await SupabaseService.client
          .from('categories')
          .select()
          .eq('is_active', true)
          .order('order');

      return (response as List)
          .map((json) => Category.fromJson(json))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<Category> saveCategory(Category category) async {
    // Retry logic for network issues
    int maxRetries = 3;
    int retryCount = 0;
    
    while (retryCount < maxRetries) {
      try {
        if (category.id == null) {
          final response = await SupabaseService.client
              .from('categories')
              .insert(category.toJson())
              .select()
              .single();
          return Category.fromJson(response);
        } else {
          await SupabaseService.client
              .from('categories')
              .update(category.toJson())
              .eq('id', category.id!);
          return category;
        }
      } catch (e) {
        retryCount++;
        if (retryCount >= maxRetries) {
          rethrow; // Re-throw if all retries failed
        }
        // Wait before retrying (exponential backoff)
        await Future.delayed(Duration(milliseconds: 500 * retryCount));
      }
    }
    return category;
  }

  Future<void> deleteCategory(String id) async {
    await SupabaseService.client.from('categories').delete().eq('id', id);
  }
}

