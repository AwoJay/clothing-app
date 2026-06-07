import '../services/supabase_service.dart';

class AdminService {
  // Check if current user is admin
  Future<bool> checkAdminStatus() async {
    try {
      final user = SupabaseService.client.auth.currentUser;
      if (user == null) return false;

      // Check if user has admin role in profiles table
      final response = await SupabaseService.client
          .from('profiles')
          .select('is_admin')
          .eq('id', user.id)
          .maybeSingle();

      // If profile doesn't exist, return false
      if (response == null) return false;

      return response['is_admin'] == true || response['is_admin'] == 'true';
    } catch (e) {
      // If there's an error (like table doesn't exist), return false
      return false;
    }
  }

  // Make a user admin (for initial setup)
  Future<void> makeAdmin(String userId) async {
    await SupabaseService.client
        .from('profiles')
        .update({'is_admin': true})
        .eq('id', userId);
  }
}

