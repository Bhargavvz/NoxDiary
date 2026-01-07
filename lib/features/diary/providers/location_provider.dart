import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:hive_flutter/hive_flutter.dart';

// Location data model
class LocationData {
  final double latitude;
  final double longitude;
  final String? address;
  final String? city;
  final String? country;
  final String? postalCode;
  final DateTime timestamp;

  LocationData({
    required this.latitude,
    required this.longitude,
    this.address,
    this.city,
    this.country,
    this.postalCode,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  String get displayName {
    if (address != null && address!.isNotEmpty) return address!;
    if (city != null && country != null) return '$city, $country';
    if (city != null) return city!;
    return '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';
  }

  String get shortDisplayName {
    if (city != null) return city!;
    return '${latitude.toStringAsFixed(2)}, ${longitude.toStringAsFixed(2)}';
  }

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'address': address,
    'city': city,
    'country': country,
    'postalCode': postalCode,
    'timestamp': timestamp.toIso8601String(),
  };

  factory LocationData.fromJson(Map<String, dynamic> json) => LocationData(
    latitude: json['latitude'] as double,
    longitude: json['longitude'] as double,
    address: json['address'] as String?,
    city: json['city'] as String?,
    country: json['country'] as String?,
    postalCode: json['postalCode'] as String?,
    timestamp: json['timestamp'] != null 
        ? DateTime.parse(json['timestamp'] as String)
        : null,
  );
}

// Location state
class LocationState {
  final LocationData? currentLocation;
  final LocationData? selectedLocation;
  final List<LocationData> recentLocations;
  final bool isLoading;
  final bool locationEnabled;
  final bool hasPermission;
  final String? error;

  const LocationState({
    this.currentLocation,
    this.selectedLocation,
    this.recentLocations = const [],
    this.isLoading = false,
    this.locationEnabled = false,
    this.hasPermission = false,
    this.error,
  });

  LocationState copyWith({
    LocationData? currentLocation,
    LocationData? selectedLocation,
    List<LocationData>? recentLocations,
    bool? isLoading,
    bool? locationEnabled,
    bool? hasPermission,
    String? error,
  }) {
    return LocationState(
      currentLocation: currentLocation ?? this.currentLocation,
      selectedLocation: selectedLocation ?? this.selectedLocation,
      recentLocations: recentLocations ?? this.recentLocations,
      isLoading: isLoading ?? this.isLoading,
      locationEnabled: locationEnabled ?? this.locationEnabled,
      hasPermission: hasPermission ?? this.hasPermission,
      error: error,
    );
  }
}

// Location notifier
class LocationNotifier extends StateNotifier<LocationState> {
  late Box<String> _settingsBox;

  LocationNotifier() : super(const LocationState()) {
    _init();
  }

  Future<void> _init() async {
    _settingsBox = await Hive.openBox<String>('location_settings');
    await _loadSettings();
    await checkPermission();
  }

  Future<void> _loadSettings() async {
    final enabled = _settingsBox.get('location_enabled') == 'true';
    state = state.copyWith(locationEnabled: enabled);

    // Load recent locations
    final recentJson = _settingsBox.get('recent_locations');
    if (recentJson != null) {
      try {
        final list = (recentJson as String).split('|||');
        final locations = <LocationData>[];
        for (final item in list) {
          if (item.isNotEmpty) {
            // Simple parsing for stored locations
            final parts = item.split('|');
            if (parts.length >= 2) {
              locations.add(LocationData(
                latitude: double.parse(parts[0]),
                longitude: double.parse(parts[1]),
                city: parts.length > 2 ? parts[2] : null,
                country: parts.length > 3 ? parts[3] : null,
              ));
            }
          }
        }
        state = state.copyWith(recentLocations: locations);
      } catch (e) {
        debugPrint('Failed to load recent locations: $e');
      }
    }
  }

  Future<void> _saveRecentLocations() async {
    final locations = state.recentLocations.take(10).map((l) {
      return '${l.latitude}|${l.longitude}|${l.city ?? ''}|${l.country ?? ''}';
    }).join('|||');
    await _settingsBox.put('recent_locations', locations);
  }

  Future<void> checkPermission() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        state = state.copyWith(
          hasPermission: false,
          error: 'Location services are disabled',
        );
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        state = state.copyWith(hasPermission: false);
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        state = state.copyWith(
          hasPermission: false,
          error: 'Location permissions are permanently denied',
        );
        return;
      }

      state = state.copyWith(hasPermission: true, error: null);
    } catch (e) {
      state = state.copyWith(
        hasPermission: false,
        error: 'Failed to check location permission: $e',
      );
    }
  }

  Future<bool> requestPermission() async {
    try {
      final permission = await Geolocator.requestPermission();
      
      if (permission == LocationPermission.denied) {
        state = state.copyWith(
          hasPermission: false,
          error: 'Location permission denied',
        );
        return false;
      }

      if (permission == LocationPermission.deniedForever) {
        state = state.copyWith(
          hasPermission: false,
          error: 'Location permissions are permanently denied. Please enable in settings.',
        );
        return false;
      }

      state = state.copyWith(hasPermission: true, error: null);
      return true;
    } catch (e) {
      state = state.copyWith(
        hasPermission: false,
        error: 'Failed to request permission: $e',
      );
      return false;
    }
  }

  Future<void> toggleLocationEnabled(bool enabled) async {
    await _settingsBox.put('location_enabled', enabled.toString());
    state = state.copyWith(locationEnabled: enabled);
    
    if (enabled && !state.hasPermission) {
      await requestPermission();
    }
  }

  Future<LocationData?> getCurrentLocation() async {
    if (!state.locationEnabled) return null;

    if (!state.hasPermission) {
      final granted = await requestPermission();
      if (!granted) return null;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 10),
      );

      // Reverse geocode to get address
      String? address;
      String? city;
      String? country;
      String? postalCode;

      try {
        final placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          city = place.locality ?? place.subAdministrativeArea;
          country = place.country;
          postalCode = place.postalCode;
          
          // Build address
          final addressParts = <String>[];
          if (place.street != null && place.street!.isNotEmpty) {
            addressParts.add(place.street!);
          }
          if (city != null) addressParts.add(city);
          if (country != null) addressParts.add(country);
          address = addressParts.join(', ');
        }
      } catch (e) {
        debugPrint('Geocoding failed: $e');
      }

      final locationData = LocationData(
        latitude: position.latitude,
        longitude: position.longitude,
        address: address,
        city: city,
        country: country,
        postalCode: postalCode,
      );

      state = state.copyWith(
        currentLocation: locationData,
        isLoading: false,
      );

      _addToRecentLocations(locationData);
      return locationData;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to get location: $e',
      );
      return null;
    }
  }

  void setSelectedLocation(LocationData? location) {
    state = state.copyWith(selectedLocation: location);
    if (location != null) {
      _addToRecentLocations(location);
    }
  }

  void _addToRecentLocations(LocationData location) {
    // Remove duplicates (same city/coordinates)
    final filtered = state.recentLocations.where((l) {
      if (l.city != null && location.city != null) {
        return l.city != location.city;
      }
      final distance = Geolocator.distanceBetween(
        l.latitude, l.longitude,
        location.latitude, location.longitude,
      );
      return distance > 1000; // More than 1km apart
    }).toList();

    final updated = [location, ...filtered].take(10).toList();
    state = state.copyWith(recentLocations: updated);
    _saveRecentLocations();
  }

  void clearSelectedLocation() {
    state = state.copyWith(selectedLocation: null);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  /// Get distance between two locations in km
  double getDistance(LocationData from, LocationData to) {
    return Geolocator.distanceBetween(
      from.latitude, from.longitude,
      to.latitude, to.longitude,
    ) / 1000;
  }

  /// Search for a location by query (would need a places API)
  /// For now, returns recent locations that match
  List<LocationData> searchLocations(String query) {
    if (query.isEmpty) return state.recentLocations;
    
    final lowerQuery = query.toLowerCase();
    return state.recentLocations.where((l) {
      return (l.city?.toLowerCase().contains(lowerQuery) ?? false) ||
             (l.country?.toLowerCase().contains(lowerQuery) ?? false) ||
             (l.address?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }
}

// Providers
final locationProvider = StateNotifierProvider<LocationNotifier, LocationState>((ref) {
  return LocationNotifier();
});

// Derived providers
final currentLocationProvider = Provider<LocationData?>((ref) {
  return ref.watch(locationProvider).currentLocation;
});

final selectedLocationProvider = Provider<LocationData?>((ref) {
  return ref.watch(locationProvider).selectedLocation;
});

final recentLocationsProvider = Provider<List<LocationData>>((ref) {
  return ref.watch(locationProvider).recentLocations;
});

final locationEnabledProvider = Provider<bool>((ref) {
  return ref.watch(locationProvider).locationEnabled;
});

final hasLocationPermissionProvider = Provider<bool>((ref) {
  return ref.watch(locationProvider).hasPermission;
});

final locationLoadingProvider = Provider<bool>((ref) {
  return ref.watch(locationProvider).isLoading;
});

final locationErrorProvider = Provider<String?>((ref) {
  return ref.watch(locationProvider).error;
});
