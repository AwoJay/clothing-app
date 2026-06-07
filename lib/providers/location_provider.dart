import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/location_service.dart';

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

final currentLocationProvider = FutureProvider.autoDispose<Map<String, double>?>((ref) async {
  final service = ref.read(locationServiceProvider);
  final position = await service.getCurrentLocation();
  
  if (position == null) return null;
  
  return {
    'latitude': position.latitude,
    'longitude': position.longitude,
  };
});

final activeRiderLocationsProvider = StreamProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  final service = ref.read(locationServiceProvider);
  return service.subscribeToRiderLocations();
});

final riderLocationProvider = StreamProvider.family.autoDispose<Map<String, dynamic>?, String>((ref, riderId) {
  final service = ref.read(locationServiceProvider);
  return service.subscribeToRiderLocation(riderId);
});

final deliveryAddressesProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final service = ref.read(locationServiceProvider);
  return await service.getDeliveryAddresses();
});

final isRiderProvider = FutureProvider.autoDispose<bool>((ref) async {
  final service = ref.read(locationServiceProvider);
  return await service.isRider();
});

final sharedUserLocationsProvider = StreamProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  final service = ref.read(locationServiceProvider);
  return service.subscribeToSharedUserLocations();
});

