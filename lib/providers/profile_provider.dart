import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/supabase_service.dart';

class UserProfile {
  final String id;
  final String name;
  final String email;
  final String? gender;
  final String? phone;
  final String? avatarUrl;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.gender,
    this.phone,
    this.avatarUrl,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      gender: json['gender'],
      phone: json['phone'],
      avatarUrl: json['avatar_url'],
    );
  }
}

final profileProvider = FutureProvider<UserProfile?>((ref) async {
  try {
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return null;

    final response = await SupabaseService.client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .single();

    return UserProfile.fromJson(response);
  } catch (e) {
    // If profile doesn't exist, return basic info from auth user
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return null;

    return UserProfile(
      id: user.id,
      name: user.userMetadata?['name'] ?? user.email?.split('@')[0] ?? 'User',
      email: user.email ?? '',
      avatarUrl: user.userMetadata?['avatar_url'],
    );
  }
});

