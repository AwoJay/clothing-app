import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../providers/location_provider.dart';

class DeliveryAddressScreen extends ConsumerStatefulWidget {
  const DeliveryAddressScreen({super.key});

  @override
  ConsumerState<DeliveryAddressScreen> createState() =>
      _DeliveryAddressScreenState();
}

class _DeliveryAddressScreenState
    extends ConsumerState<DeliveryAddressScreen> {
  GoogleMapController? _mapController;
  LatLng? _selectedLocation;
  LatLng? _currentLocation;
  bool _isRider = false;
  bool _isTracking = false;
  StreamSubscription<Position>? _positionStream;
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  String? _selectedRiderId;
  Map<String, LatLng> _riderPositions = {};
  Map<String, LatLng> _userPositions = {}; // Store user positions for riders to see

  @override
  void initState() {
    super.initState();
    _checkIfRider();
    _loadCurrentLocation();
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _checkIfRider() async {
    final isRiderAsync = ref.read(isRiderProvider);
    await isRiderAsync.when(
      data: (isRider) {
        setState(() {
          _isRider = isRider;
        });
      },
      loading: () {},
      error: (_, __) {},
    );
  }

  Future<void> _loadCurrentLocation() async {
    try {
      final locationAsync = ref.read(currentLocationProvider);
      await locationAsync.when(
        data: (location) async {
          if (location != null) {
            setState(() {
              _currentLocation = LatLng(
                location['latitude']!,
                location['longitude']!,
              );
              _selectedLocation = _currentLocation;
            });
            
            // Update user location marker
            _updateUserLocationMarker();
            
            // Center map on user location
            if (_mapController != null) {
              _moveToLocation(_currentLocation!);
            } else {
              // Wait for map controller to be ready
              Future.delayed(const Duration(milliseconds: 500), () {
                if (_currentLocation != null && _mapController != null && mounted) {
                  _moveToLocation(_currentLocation!);
                }
              });
            }
            
            // If user is not a rider, share their location
            if (!_isRider) {
              await _shareUserLocation();
            }
          } else {
            // Location not available - set default to Kigali
            if (mounted) {
              setState(() {
                _currentLocation = const LatLng(-1.9441, 30.0619); // Kigali default
                _selectedLocation = _currentLocation;
              });
              if (_mapController != null) {
                _moveToLocation(_currentLocation!);
              }
            }
          }
        },
        loading: () {
          // Show loading state if needed
        },
        error: (error, stack) {
          // Set default location if error
          if (mounted) {
            setState(() {
              _currentLocation = const LatLng(-1.9441, 30.0619); // Kigali default
              _selectedLocation = _currentLocation;
            });
            if (_mapController != null) {
              _moveToLocation(_currentLocation!);
            }
          }
        },
      );
    } catch (e) {
      // Fallback to default location
      if (mounted) {
        setState(() {
          _currentLocation = const LatLng(-1.9441, 30.0619); // Kigali default
          _selectedLocation = _currentLocation;
        });
        if (_mapController != null) {
          _moveToLocation(_currentLocation!);
        }
      }
    }
  }
  
  Future<void> _shareUserLocation() async {
    if (_currentLocation == null) return;
    
    try {
      final service = ref.read(locationServiceProvider);
      await service.updateUserLocation(
        latitude: _currentLocation!.latitude,
        longitude: _currentLocation!.longitude,
        isShared: true,
      );
    } catch (e) {
      // Silently fail - location sharing is optional
    }
  }
  
  void _updateUserLocationMarker() {
    if (_currentLocation != null) {
      setState(() {
        _markers.removeWhere((m) => m.markerId.value == 'user_location');
        _markers.add(
          Marker(
            markerId: const MarkerId('user_location'),
            position: _currentLocation!,
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueBlue,
            ),
            infoWindow: const InfoWindow(
              title: 'Your Location',
              snippet: 'Your current location',
            ),
          ),
        );
      });
    }
  }

  void _moveToLocation(LatLng location) {
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(location, 15.0),
    );
  }

  void _onMapTap(LatLng location) {
    setState(() {
      _selectedLocation = location;
      _updateSelectedMarker();
    });
  }

  void _updateSelectedMarker() {
    if (_selectedLocation != null) {
      setState(() {
        _markers.removeWhere((m) => m.markerId.value == 'selected');
        _markers.add(
          Marker(
            markerId: const MarkerId('selected'),
            position: _selectedLocation!,
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueBlue,
            ),
            infoWindow: const InfoWindow(
              title: 'Selected Location',
              snippet: 'Tap to set as delivery address',
            ),
          ),
        );
      });
    }
  }

  Future<void> _saveDeliveryAddress() async {
    if (_selectedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a location on the map'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final service = ref.read(locationServiceProvider);
      
      // Save delivery address
      await service.saveDeliveryAddress(
        addressLine1: 'Selected Location',
        city: 'City',
        latitude: _selectedLocation!.latitude,
        longitude: _selectedLocation!.longitude,
        isDefault: true,
      );
      
      // Also share user location with riders
      await service.updateUserLocation(
        latitude: _selectedLocation!.latitude,
        longitude: _selectedLocation!.longitude,
        isShared: true,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location saved and shared with riders'),
            backgroundColor: Colors.green,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving address: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  
  Future<void> _setUserLocation() async {
    // Try to get current location if not available
    if (_currentLocation == null) {
      // Show loading message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Getting your location...'),
            backgroundColor: Colors.blue,
            duration: Duration(seconds: 2),
          ),
        );
      }
      
      // Request location
      final service = ref.read(locationServiceProvider);
      final position = await service.getCurrentLocation();
      
      if (position == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Unable to get your location. Please enable location services and grant permission.'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 4),
            ),
          );
        }
        return;
      }
      
      // Update current location
      setState(() {
        _currentLocation = LatLng(position.latitude, position.longitude);
        _selectedLocation = _currentLocation;
      });
      
      // Update marker
      _updateUserLocationMarker();
      
      // Center map on location
      if (_mapController != null) {
        _moveToLocation(_currentLocation!);
      }
    }

    // Now share the location
    try {
      final service = ref.read(locationServiceProvider);
      await service.updateUserLocation(
        latitude: _currentLocation!.latitude,
        longitude: _currentLocation!.longitude,
        isShared: true,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Your location is now shared with riders'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sharing location: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _startRiderTracking() async {
    final service = ref.read(locationServiceProvider);
    final hasPermission = await service.requestLocationPermission();
    
    if (!hasPermission) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location permission is required for tracking'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    setState(() {
      _isTracking = true;
    });

    // Set rider as active
    await service.setRiderActiveStatus(true);

    // Start location tracking
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // Update every 10 meters
      ),
    ).listen((Position position) async {
      await service.updateRiderLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        heading: position.heading,
        speed: position.speed,
        accuracy: position.accuracy,
      );

      if (mounted) {
        setState(() {
          _currentLocation = LatLng(position.latitude, position.longitude);
          _updateRiderMarker();
        });
        _moveToLocation(_currentLocation!);
      }
    });
  }

  Future<void> _stopRiderTracking() async {
    _positionStream?.cancel();
    final service = ref.read(locationServiceProvider);
    await service.setRiderActiveStatus(false);

    setState(() {
      _isTracking = false;
    });
  }

  void _updateRiderMarker() {
    if (_currentLocation != null && _isRider) {
      setState(() {
        _markers.removeWhere((m) => m.markerId.value == 'rider');
        _markers.add(
          Marker(
            markerId: const MarkerId('rider'),
            position: _currentLocation!,
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueGreen,
            ),
            infoWindow: const InfoWindow(
              title: 'Your Location',
              snippet: 'Rider tracking active',
            ),
          ),
        );
      });
    }
  }


  // Store polyline points for each rider to show complete path
  final Map<String, List<LatLng>> _riderPaths = {};

  void _updateRiderPosition(String riderId, LatLng newPosition) {
    // Update rider position and add polyline for movement tracking
    if (_riderPositions.containsKey(riderId)) {
      final oldPosition = _riderPositions[riderId]!;
      
      // Calculate distance to avoid drawing polylines for tiny movements
      final distance = Geolocator.distanceBetween(
        oldPosition.latitude,
        oldPosition.longitude,
        newPosition.latitude,
        newPosition.longitude,
      );
      
      // Only update polyline if rider moved more than 10 meters
      if (distance > 10) {
        // Get or create path for this rider
        if (!_riderPaths.containsKey(riderId)) {
          _riderPaths[riderId] = [oldPosition];
        }
        
        // Add new position to the path
        _riderPaths[riderId]!.add(newPosition);
        
        // Update polyline with complete path
        setState(() {
          _polylines.removeWhere((p) => p.polylineId.value == 'rider_path_$riderId');
          
          if (_riderPaths[riderId]!.length > 1) {
            _polylines.add(
              Polyline(
                polylineId: PolylineId('rider_path_$riderId'),
                points: List<LatLng>.from(_riderPaths[riderId]!),
                color: Colors.blue,
                width: 4,
                patterns: [],
              ),
            );
          }
        });
      }
    } else {
      // First time seeing this rider - initialize their path
      _riderPaths[riderId] = [newPosition];
    }
    
    _riderPositions[riderId] = newPosition;
    
    // Update marker
    setState(() {
      _markers.removeWhere((m) => m.markerId.value == 'rider_$riderId');
      _markers.add(
        Marker(
          markerId: MarkerId('rider_$riderId'),
          position: newPosition,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueRed,
          ),
          infoWindow: InfoWindow(
            title: 'Rider',
            snippet: 'Active delivery rider - Tap to follow',
          ),
          onTap: () {
            setState(() {
              _selectedRiderId = riderId;
            });
            // Center map on selected rider
            _mapController?.animateCamera(
              CameraUpdate.newLatLngZoom(newPosition, 16.0),
            );
          },
        ),
      );
    });
  }

  void _updateUserLocationMarkers(List<Map<String, dynamic>> users) {
    if (!_isRider) return; // Only show user locations to riders
    
    setState(() {
      // Remove old user markers
      _markers.removeWhere((m) => m.markerId.value.startsWith('user_'));
      _userPositions.clear();

      // Add new user markers
      for (var user in users) {
        final userId = user['user_id'] as String;
        final lat = user['latitude'] as double;
        final lng = user['longitude'] as double;
        final position = LatLng(lat, lng);

        _userPositions[userId] = position;

        _markers.add(
          Marker(
            markerId: MarkerId('user_$userId'),
            position: position,
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueAzure, // Light blue/cyan for users
            ),
            infoWindow: InfoWindow(
              title: 'Customer Location',
              snippet: 'Tap to navigate to this delivery location',
            ),
            onTap: () {
              // Center map on user location with zoom
              _mapController?.animateCamera(
                CameraUpdate.newLatLngZoom(position, 16.0),
              );
            },
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeRidersAsync = ref.watch(activeRiderLocationsProvider);
    final sharedUsersAsync = _isRider 
        ? ref.watch(sharedUserLocationsProvider)
        : null;
    
    // Watch for shared user locations (only for riders)
    if (_isRider && sharedUsersAsync != null) {
      sharedUsersAsync.whenData((users) {
        if (mounted && users.isNotEmpty) {
          _updateUserLocationMarkers(users);
        } else if (mounted && users.isEmpty) {
          // Remove user markers if no users are sharing
          setState(() {
            _markers.removeWhere((m) => m.markerId.value.startsWith('user_'));
            _userPositions.clear();
          });
        }
      });
    }
    
    // Watch for active rider location updates
    activeRidersAsync.whenData((riders) {
      if (mounted && riders.isNotEmpty) {
        for (var rider in riders) {
          final riderId = rider['rider_id'] as String;
          final lat = rider['latitude'] as double;
          final lng = rider['longitude'] as double;
          final position = LatLng(lat, lng);
          
          _updateRiderPosition(riderId, position);
        }
      }
    });

    // If a specific rider is selected, watch their location for real-time updates
    if (_selectedRiderId != null) {
      final riderLocationAsync = ref.watch(
        riderLocationProvider(_selectedRiderId!),
      );
      
      riderLocationAsync.whenData((location) {
        if (location != null && mounted) {
          final lat = location['latitude'] as double;
          final lng = location['longitude'] as double;
          final newPosition = LatLng(lat, lng);
          
          _updateRiderPosition(_selectedRiderId!, newPosition);
          
          // Optionally follow the selected rider
          if (_mapController != null) {
            _mapController!.animateCamera(
              CameraUpdate.newLatLng(newPosition),
            );
          }
        }
      });
    }

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.arrow_back, color: Color(0xFF2196F3)),
          ),
          onPressed: () => context.pop(),
        ),
        title: Text(
          _isRider ? 'Rider Location' : 'Delivery Address',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: _isRider
            ? [
                // Show count of users sharing location
                Consumer(
                  builder: (context, ref, child) {
                    final sharedUsersAsync = ref.watch(sharedUserLocationsProvider);
                    return sharedUsersAsync.when(
                      data: (users) {
                        final userCount = users.length;
                        if (userCount > 0) {
                          return Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.people, color: Colors.white, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  '$userCount',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                    );
                  },
                ),
              ]
            : null,
      ),
      body: Stack(
        children: [
          // Map
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _currentLocation ?? const LatLng(-1.9441, 30.0619), // Kigali default
              zoom: 15.0,
            ),
            onMapCreated: (GoogleMapController controller) {
              _mapController = controller;
              // Center map on user location when controller is ready
              if (_currentLocation != null) {
                Future.delayed(const Duration(milliseconds: 300), () {
                  _moveToLocation(_currentLocation!);
                });
              }
            },
            onTap: _onMapTap,
            markers: _markers,
            polylines: _polylines,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            mapType: MapType.normal,
            zoomControlsEnabled: false,
            compassEnabled: true,
            trafficEnabled: false,
          ),

          // Controls overlay
          Positioned(
            top: 16,
            right: 16,
            child: Column(
              children: [
                // Legend for riders
                if (_isRider)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2A2A).withOpacity(0.9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Map Legend:',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: const BoxDecoration(
                                color: Colors.cyan,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Text(
                              'Customers',
                              style: TextStyle(color: Colors.white70, fontSize: 10),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Text(
                              'Riders',
                              style: TextStyle(color: Colors.white70, fontSize: 10),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                // My location button
                FloatingActionButton(
                  heroTag: "my_location_btn",
                  mini: true,
                  backgroundColor: const Color(0xFF2A2A2A),
                  onPressed: () {
                    if (_currentLocation != null) {
                      _moveToLocation(_currentLocation!);
                    }
                  },
                  child: const Icon(Icons.my_location, color: Colors.white),
                ),
                const SizedBox(height: 8),
                // Zoom in
                FloatingActionButton(
                  heroTag: "zoom_in_btn",
                  mini: true,
                  backgroundColor: const Color(0xFF2A2A2A),
                  onPressed: () {
                    _mapController?.animateCamera(
                      CameraUpdate.zoomIn(),
                    );
                  },
                  child: const Icon(Icons.add, color: Colors.white),
                ),
                const SizedBox(height: 8),
                // Zoom out
                FloatingActionButton(
                  heroTag: "zoom_out_btn",
                  mini: true,
                  backgroundColor: const Color(0xFF2A2A2A),
                  onPressed: () {
                    _mapController?.animateCamera(
                      CameraUpdate.zoomOut(),
                    );
                  },
                  child: const Icon(Icons.remove, color: Colors.white),
                ),
              ],
            ),
          ),

          // Bottom action buttons
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_isRider) ...[
                    // Show user count info for riders
                    Consumer(
                      builder: (context, ref, child) {
                        final sharedUsersAsync = ref.watch(sharedUserLocationsProvider);
                        return sharedUsersAsync.when(
                          data: (users) {
                            final userCount = users.length;
                            if (userCount > 0) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.green, width: 1),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.people, color: Colors.green, size: 20),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '$userCount customer${userCount > 1 ? 's' : ''} sharing location',
                                        style: const TextStyle(
                                          color: Colors.green,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            } else {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.orange, width: 1),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(Icons.info_outline, color: Colors.orange, size: 20),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'No customers sharing location yet',
                                        style: TextStyle(
                                          color: Colors.orange,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }
                          },
                          loading: () => const SizedBox.shrink(),
                          error: (_, __) => const SizedBox.shrink(),
                        );
                      },
                    ),
                    // Rider controls
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isTracking
                            ? _stopRiderTracking
                            : _startRiderTracking,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isTracking
                              ? Colors.red
                              : const Color(0xFF2196F3),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _isTracking ? Icons.stop_circle : Icons.play_circle,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _isTracking
                                  ? 'Stop Tracking'
                                  : 'Start Tracking',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    // User controls
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _setUserLocation,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _currentLocation != null ? Colors.green : Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _currentLocation != null ? Icons.location_on : Icons.location_searching,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _currentLocation != null
                                  ? 'Share My Location with Riders'
                                  : 'Get & Share My Location',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saveDeliveryAddress,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2196F3),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Save Delivery Address',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

