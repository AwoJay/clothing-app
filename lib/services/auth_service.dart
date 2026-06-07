import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';

class AuthService {
  SupabaseClient get _supabase {
    if (!SupabaseService.isInitialized) {
      throw Exception(
        'Supabase is not initialized. Please configure your Supabase credentials in lib/config/supabase_config.dart',
      );
    }
    return SupabaseService.client;
  }

  // Sign up with email and password
  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    // Note: Email confirmation should be disabled in Supabase dashboard for mobile apps
    // Go to Authentication > Providers > Email and disable "Confirm email"
    return await _supabase.auth.signUp(
      email: email,
      password: password,
    );
  }

  // Sign in with email and password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } on AuthException catch (e) {
      throw Exception('Authentication failed: ${e.message}');
    } catch (e) {
      throw Exception('Sign in error: $e');
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  // Get current user
  User? get currentUser => _supabase.auth.currentUser;

  // Stream of auth state changes
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  // Update user profile
  Future<void> updateProfile({
    required String userId,
    required String name,
    required String email,
    String? gender,
    String? phone,
    String? avatarUrl,
  }) async {
    await _supabase.from('profiles').upsert({
      'id': userId,
      'name': name,
      'email': email,
      'gender': gender,
      'phone': phone,
      'avatar_url': avatarUrl,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  // Upload profile picture
  Future<String?> uploadProfilePicture({
    required String userId,
    required String filePath,
  }) async {
    try {
      final fileExtension = filePath.split('.').last;
      final fileName = '$userId.$fileExtension';

      final file = File(filePath);

      // Remove existing file if it exists
      try {
        await _supabase.storage.from('avatars').remove([fileName]);
      } catch (_) {
        // File doesn't exist, continue
      }

      await _supabase.storage.from('avatars').upload(fileName, file);

      final url = _supabase.storage.from('avatars').getPublicUrl(fileName);
      return url;
    } catch (e) {
      return null;
    }
  }
}
