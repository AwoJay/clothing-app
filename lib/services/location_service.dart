import 'package:geolocator/geolocator.dart';
import 'supabase_service.dart';

class LocationService {
  // Request location permissions
  Future<bool> requestLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  // Get current location
  Future<Position?> getCurrentLocation() async {
    try {
      bool hasPermission = await requestLocationPermission();
      if (!hasPermission) {
        return null;
      }

      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return null;
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10), // Timeout after 10 seconds
      );
    } catch (e) {
      // Try with lower accuracy if high accuracy fails
      try {
        return await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
          timeLimit: const Duration(seconds: 10),
        );
      } catch (e2) {
        return null;
      }
    }
  }

  // Update rider location in database
  Future<void> updateRiderLocation({
    required double latitude,
    required double longitude,
    double? heading,
    double? speed,
    double? accuracy,
  }) async {
    try {
      final user = SupabaseService.client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // Upsert rider location (insert or update)
      await SupabaseService.client.from('rider_locations').upsert({
        'rider_id': user.id,
        'latitude': latitude,
        'longitude': longitude,
        if (heading != null) 'heading': heading,
        if (speed != null) 'speed': speed,
        if (accuracy != null) 'accuracy': accuracy,
        'is_active': true,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      rethrow;
    }
  }

  // Set rider active status
  Future<void> setRiderActiveStatus(bool isActive) async {
    try {
      final user = SupabaseService.client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      await SupabaseService.client
          .from('rider_locations')
          .update({'is_active': isActive})
          .eq('rider_id', user.id);
    } catch (e) {
      rethrow;
    }
  }

  // Get all active rider locations
  Future<List<Map<String, dynamic>>> getActiveRiderLocations() async {
    try {
      final response = await SupabaseService.client
          .from('rider_locations')
          .select('*')
          .eq('is_active', true);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      return [];
    }
  }

  // Get specific rider location
  Future<Map<String, dynamic>?> getRiderLocation(String riderId) async {
    try {
      final response = await SupabaseService.client
          .from('rider_locations')
          .select('*')
          .eq('rider_id', riderId)
          .maybeSingle();

      return response;
    } catch (e) {
      return null;
    }
  }

  // Subscribe to rider location updates (real-time)
  Stream<List<Map<String, dynamic>>> subscribeToRiderLocations() {
    return SupabaseService.client
        .from('rider_locations')
        .stream(primaryKey: ['id'])
        .eq('is_active', true)
        .map((data) => data.map((json) => Map<String, dynamic>.from(json)).toList());
  }

  // Subscribe to specific rider location updates
  Stream<Map<String, dynamic>?> subscribeToRiderLocation(String riderId) {
    return SupabaseService.client
        .from('rider_locations')
        .stream(primaryKey: ['id'])
        .eq('rider_id', riderId)
        .map((data) {
          if (data.isEmpty) return null;
          return Map<String, dynamic>.from(data.first);
        });
  }

  // Save delivery address
  Future<String> saveDeliveryAddress({
    required String addressLine1,
    String? addressLine2,
    required String city,
    String? state,
    String? postalCode,
    String? country,
    required double latitude,
    required double longitude,
    bool isDefault = false,
  }) async {
    try {
      final user = SupabaseService.client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // If this is set as default, unset other defaults
      if (isDefault) {
        await SupabaseService.client
            .from('delivery_addresses')
            .update({'is_default': false})
            .eq('user_id', user.id);
      }

      final response = await SupabaseService.client
          .from('delivery_addresses')
          .insert({
            'user_id': user.id,
            'address_line1': addressLine1,
            if (addressLine2 != null) 'address_line2': addressLine2,
            'city': city,
            if (state != null) 'state': state,
            if (postalCode != null) 'postal_code': postalCode,
            if (country != null) 'country': country,
            'latitude': latitude,
            'longitude': longitude,
            'is_default': isDefault,
          })
          .select('id')
          .single();

      return response['id'] as String;
    } catch (e) {
      rethrow;
    }
  }

  // Get user's delivery addresses
  Future<List<Map<String, dynamic>>> getDeliveryAddresses() async {
    try {
      final user = SupabaseService.client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final response = await SupabaseService.client
          .from('delivery_addresses')
          .select('*')
          .eq('user_id', user.id)
          .order('is_default', ascending: false)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      return [];
    }
  }

  // Update user location (for sharing with riders)
  Future<void> updateUserLocation({
    required double latitude,
    required double longitude,
    bool isShared = true,
  }) async {
    try {
      final user = SupabaseService.client.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // Check if user location already exists
      final existing = await SupabaseService.client
          .from('user_locations')
          .select('id')
          .eq('user_id', user.id)
          .maybeSingle();

      if (existing != null) {
        // Update existing record
        await SupabaseService.client
            .from('user_locations')
            .update({
              'latitude': latitude,
              'longitude': longitude,
              'is_shared': isShared,
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('user_id', user.id);
      } else {
        // Insert new record
        await SupabaseService.client.from('user_locations').insert({
          'user_id': user.id,
          'latitude': latitude,
          'longitude': longitude,
          'is_shared': isShared,
          'updated_at': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      rethrow;
    }
  }

  // Get all shared user locations (for riders to see)
  Future<List<Map<String, dynamic>>> getSharedUserLocations() async {
    try {
      final response = await SupabaseService.client
          .from('user_locations')
          .select('*')
          .eq('is_shared', true);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      return [];
    }
  }

  // Subscribe to shared user locations (real-time)
  Stream<List<Map<String, dynamic>>> subscribeToSharedUserLocations() {
    return SupabaseService.client
        .from('user_locations')
        .stream(primaryKey: ['id'])
        .eq('is_shared', true)
        .map((data) => data.map((json) => Map<String, dynamic>.from(json)).toList());
  }

  // Check if user is a rider
  Future<bool> isRider() async {
    try {
      final user = SupabaseService.client.auth.currentUser;
      if (user == null) return false;

      final response = await SupabaseService.client
          .from('profiles')
          .select('user_role')
          .eq('id', user.id)
          .maybeSingle();

      return response?['user_role'] == 'rider' || response?['user_role'] == 'admin';
    } catch (e) {
      return false;
    }
  }
}

