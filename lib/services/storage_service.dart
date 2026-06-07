import 'dart:io';
import 'supabase_service.dart';

class StorageService {
  // Upload banner image
  Future<String?> uploadBannerImage({
    required String bannerId,
    required String filePath,
  }) async {
    try {
      final fileExtension = filePath.split('.').last.toLowerCase();
      final fileName = 'banners/$bannerId.$fileExtension';

      final file = File(filePath);
      
      if (!await file.exists()) {
        throw Exception('File does not exist: $filePath');
      }

      // Remove existing file if it exists
      try {
        await SupabaseService.client.storage.from('images').remove([fileName]);
      } catch (_) {
        // File doesn't exist, continue
      }

      // Upload with overwrite option (remove old file first, then upload)
      try {
        await SupabaseService.client.storage.from('images').remove([fileName]);
      } catch (_) {
        // File doesn't exist, continue
      }
      
      await SupabaseService.client.storage.from('images').upload(fileName, file);

      final url = SupabaseService.client.storage.from('images').getPublicUrl(fileName);
      return url;
    } catch (e) {
      print('Error uploading banner image: $e');
      rethrow; // Re-throw to get better error messages
    }
  }

  // Upload product image
  Future<String?> uploadProductImage({
    required String productId,
    required String filePath,
  }) async {
    try {
      final fileExtension = filePath.split('.').last.toLowerCase();
      final fileName = 'products/$productId.$fileExtension';

      final file = File(filePath);
      
      if (!await file.exists()) {
        throw Exception('File does not exist: $filePath');
      }

      // Remove existing file if it exists
      try {
        await SupabaseService.client.storage.from('images').remove([fileName]);
      } catch (_) {
        // File doesn't exist, continue
      }

      // Upload with overwrite option (remove old file first, then upload)
      try {
        await SupabaseService.client.storage.from('images').remove([fileName]);
      } catch (_) {
        // File doesn't exist, continue
      }
      
      await SupabaseService.client.storage.from('images').upload(fileName, file);

      final url = SupabaseService.client.storage.from('images').getPublicUrl(fileName);
      return url;
    } catch (e) {
      print('Error uploading product image: $e');
      rethrow; // Re-throw to get better error messages
    }
  }

  // Upload category image
  Future<String?> uploadCategoryImage({
    required String categoryId,
    required String filePath,
  }) async {
    try {
      final fileExtension = filePath.split('.').last.toLowerCase();
      final fileName = 'categories/$categoryId.$fileExtension';

      final file = File(filePath);
      
      if (!await file.exists()) {
        throw Exception('File does not exist: $filePath');
      }

      // Remove existing file if it exists
      try {
        await SupabaseService.client.storage.from('images').remove([fileName]);
      } catch (_) {
        // File doesn't exist, continue
      }

      // Upload with overwrite option (remove old file first, then upload)
      try {
        await SupabaseService.client.storage.from('images').remove([fileName]);
      } catch (_) {
        // File doesn't exist, continue
      }
      
      await SupabaseService.client.storage.from('images').upload(fileName, file);

      final url = SupabaseService.client.storage.from('images').getPublicUrl(fileName);
      return url;
    } catch (e) {
      print('Error uploading category image: $e');
      rethrow; // Re-throw to get better error messages
    }
  }

  // Delete image
  Future<void> deleteImage(String imageUrl) async {
    try {
      // Extract file path from URL
      final uri = Uri.parse(imageUrl);
      final path = uri.pathSegments.last;
      final folder = uri.pathSegments[uri.pathSegments.length - 2];
      final fileName = '$folder/$path';

      await SupabaseService.client.storage.from('images').remove([fileName]);
    } catch (e) {
      // Ignore errors on delete
    }
  }
}

