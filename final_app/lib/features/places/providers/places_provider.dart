import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../data/place_model.dart';
import '../data/places_repository.dart';

final placesRepositoryProvider = Provider((ref) => PlacesRepository());

class PlacesState {
  final Position? userLocation;
  final bool isLocating;
  final bool isFollowingUser;
  final bool isSearching;
  final bool isRouting;
  final String error;
  final String searchQuery;
  final List<MapSearchResult> searchResults;
  final MapSearchResult? destination;
  final List<LatLng> routePoints;
  final double? routeDistanceMeters;
  final double? routeDurationSeconds;
  final bool isFallbackRoute;

  const PlacesState({
    this.userLocation,
    this.isLocating = false,
    this.isFollowingUser = true,
    this.isSearching = false,
    this.isRouting = false,
    this.error = '',
    this.searchQuery = '',
    this.searchResults = const [],
    this.destination,
    this.routePoints = const [],
    this.routeDistanceMeters,
    this.routeDurationSeconds,
    this.isFallbackRoute = false,
  });

  LatLng? get userLatLng {
    final location = userLocation;
    if (location == null) return null;
    return LatLng(location.latitude, location.longitude);
  }

  PlacesState copyWith({
    Position? userLocation,
    bool? isLocating,
    bool? isFollowingUser,
    bool? isSearching,
    bool? isRouting,
    String? error,
    String? searchQuery,
    List<MapSearchResult>? searchResults,
    MapSearchResult? destination,
    List<LatLng>? routePoints,
    double? routeDistanceMeters,
    double? routeDurationSeconds,
    bool? isFallbackRoute,
    bool clearError = false,
    bool clearDestination = false,
    bool clearRoute = false,
  }) {
    return PlacesState(
      userLocation: userLocation ?? this.userLocation,
      isLocating: isLocating ?? this.isLocating,
      isFollowingUser: isFollowingUser ?? this.isFollowingUser,
      isSearching: isSearching ?? this.isSearching,
      isRouting: isRouting ?? this.isRouting,
      error: clearError ? '' : (error ?? this.error),
      searchQuery: searchQuery ?? this.searchQuery,
      searchResults: searchResults ?? this.searchResults,
      destination: clearDestination ? null : (destination ?? this.destination),
      routePoints: clearRoute ? const [] : (routePoints ?? this.routePoints),
      routeDistanceMeters: clearRoute
          ? null
          : (routeDistanceMeters ?? this.routeDistanceMeters),
      routeDurationSeconds: clearRoute
          ? null
          : (routeDurationSeconds ?? this.routeDurationSeconds),
      isFallbackRoute: clearRoute
          ? false
          : (isFallbackRoute ?? this.isFallbackRoute),
    );
  }
}

class PlacesNotifier extends StateNotifier<PlacesState> {
  final PlacesRepository _repository;
  StreamSubscription<Position>? _positionSubscription;
  int _searchRun = 0;

  PlacesNotifier(this._repository) : super(const PlacesState());

  Future<void> startLocationTracking() async {
    if (state.isLocating) return;

    state = state.copyWith(isLocating: true, clearError: true);

    try {
      final hasPermission = await _ensureLocationPermission();
      if (!hasPermission) {
        state = state.copyWith(isLocating: false);
        return;
      }

      final current = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      state = state.copyWith(
        userLocation: current,
        isLocating: false,
        clearError: true,
      );

      await _positionSubscription?.cancel();
      _positionSubscription =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 5,
            ),
          ).listen(
            (position) {
              state = state.copyWith(userLocation: position, clearError: true);
              final destination = state.destination;
              if (destination != null && state.routePoints.isNotEmpty) {
                routeTo(destination);
              }
            },
            onError: (_) {
              state = state.copyWith(
                error: 'No se pudo actualizar tu ubicacion en vivo.',
                isLocating: false,
              );
            },
          );
    } catch (_) {
      state = state.copyWith(
        isLocating: false,
        error: 'No se pudo leer tu ubicacion. Revisa GPS y permisos.',
      );
    }
  }

  Future<void> search(String query) async {
    final trimmed = query.trim();
    final run = ++_searchRun;

    state = state.copyWith(
      searchQuery: query,
      isSearching: trimmed.length >= 3,
      searchResults: trimmed.length >= 3 ? state.searchResults : const [],
      clearError: true,
    );

    if (trimmed.length < 3) return;

    try {
      final results = await _repository.searchPlaces(
        query: trimmed,
        near: state.userLatLng,
      );
      if (run != _searchRun) return;
      state = state.copyWith(
        searchResults: results,
        isSearching: false,
        error: results.isEmpty ? 'No encontre resultados para "$trimmed".' : '',
      );
    } catch (_) {
      if (run != _searchRun) return;
      state = state.copyWith(
        isSearching: false,
        error: 'No se pudo buscar ahora. Puedes tocar el mapa manualmente.',
      );
    }
  }

  Future<void> routeTo(MapSearchResult destination) async {
    final start = state.userLatLng;
    if (start == null) {
      state = state.copyWith(
        destination: destination,
        searchResults: const [],
        error: 'Activa tu ubicacion para calcular una ruta desde aqui.',
      );
      return;
    }

    state = state.copyWith(
      destination: destination,
      searchResults: const [],
      isRouting: true,
      clearRoute: true,
      clearError: true,
    );

    final end = LatLng(destination.latitude, destination.longitude);
    final route = await _repository.getRoute(start: start, end: end);

    state = state.copyWith(
      isRouting: false,
      routePoints: route.coordinates
          .map((coordinate) => LatLng(coordinate[0], coordinate[1]))
          .toList(),
      routeDistanceMeters: route.distanceMeters,
      routeDurationSeconds: route.durationSeconds,
      isFallbackRoute: route.isFallback,
      error: route.isFallback
          ? 'Ruta estimada en linea directa porque el calculo vial no respondio.'
          : '',
    );
  }

  Future<void> routeToPoint(LatLng point) {
    return routeTo(
      MapSearchResult(
        id: '${point.latitude},${point.longitude}',
        title: 'Punto seleccionado',
        subtitle:
            '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}',
        latitude: point.latitude,
        longitude: point.longitude,
      ),
    );
  }

  void setFollowingUser(bool value) {
    state = state.copyWith(isFollowingUser: value);
  }

  void clearDestination() {
    state = state.copyWith(
      searchResults: const [],
      searchQuery: '',
      clearDestination: true,
      clearRoute: true,
      clearError: true,
    );
  }

  Future<bool> _ensureLocationPermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      state = state.copyWith(
        error: 'Activa el GPS para centrar el mapa en tu ubicacion.',
      );
      return false;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      state = state.copyWith(
        error: 'Permite la ubicacion para usar el mapa interactivo.',
      );
      return false;
    }

    if (permission == LocationPermission.deniedForever) {
      state = state.copyWith(
        error: 'La ubicacion esta bloqueada. Habilitala desde ajustes.',
      );
      return false;
    }

    return true;
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    super.dispose();
  }
}

final placesProvider = StateNotifierProvider<PlacesNotifier, PlacesState>((
  ref,
) {
  final repository = ref.watch(placesRepositoryProvider);
  return PlacesNotifier(repository);
});
