import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';

import 'place_model.dart';

class PlacesRepository {
  final Dio _nominatim;
  final Dio _osrm;

  PlacesRepository({Dio? nominatim, Dio? osrm})
    : _nominatim = nominatim ?? Dio(),
      _osrm = osrm ?? Dio() {
    _nominatim.options
      ..baseUrl = 'https://nominatim.openstreetmap.org'
      ..connectTimeout = const Duration(seconds: 6)
      ..receiveTimeout = const Duration(seconds: 6)
      ..headers['User-Agent'] = 'ShoeStoreManager/1.0 contact@example.com';

    _osrm.options
      ..baseUrl = 'https://router.project-osrm.org'
      ..connectTimeout = const Duration(seconds: 6)
      ..receiveTimeout = const Duration(seconds: 8);
  }

  Future<List<MapSearchResult>> searchPlaces({
    required String query,
    LatLng? near,
  }) async {
    final trimmed = query.trim();
    if (trimmed.length < 3) return const [];

    final response = await _nominatim.get<List<dynamic>>(
      '/search',
      queryParameters: {
        'q': trimmed,
        'format': 'jsonv2',
        'addressdetails': 1,
        'limit': 8,
        if (near != null) 'viewbox': _viewBoxAround(near),
        if (near != null) 'bounded': 0,
      },
    );

    final data = response.data ?? const [];
    return data
        .whereType<Map<String, dynamic>>()
        .map((json) {
          final lat = double.tryParse('${json['lat']}');
          final lon = double.tryParse('${json['lon']}');
          if (lat == null || lon == null) return null;

          final displayName = '${json['display_name'] ?? ''}';
          final title = _titleFrom(json, displayName);

          return MapSearchResult(
            id: '${json['place_id'] ?? '$lat,$lon'}',
            title: title,
            subtitle: displayName,
            latitude: lat,
            longitude: lon,
          );
        })
        .whereType<MapSearchResult>()
        .toList();
  }

  Future<MapRoute> getRoute({
    required LatLng start,
    required LatLng end,
  }) async {
    try {
      final response = await _osrm.get<Map<String, dynamic>>(
        '/route/v1/foot/${start.longitude},${start.latitude};${end.longitude},${end.latitude}',
        queryParameters: {
          'overview': 'full',
          'geometries': 'geojson',
          'steps': 'true',
        },
      );

      final routes = response.data?['routes'];
      if (routes is List && routes.isNotEmpty) {
        final first = routes.first;
        if (first is Map<String, dynamic>) {
          final geometry = first['geometry'];
          final rawCoordinates = geometry is Map<String, dynamic>
              ? geometry['coordinates']
              : null;
          if (rawCoordinates is List && rawCoordinates.isNotEmpty) {
            final coordinates = rawCoordinates
                .whereType<List>()
                .map(
                  (point) => [
                    (point[1] as num).toDouble(),
                    (point[0] as num).toDouble(),
                  ],
                )
                .toList();

            return MapRoute(
              coordinates: coordinates,
              distanceMeters:
                  (first['distance'] as num?)?.toDouble() ??
                  _distanceMeters(start, end),
              durationSeconds:
                  (first['duration'] as num?)?.toDouble() ??
                  _estimatedWalkSeconds(start, end),
            );
          }
        }
      }
    } catch (_) {
      // Fall back below to keep the map usable when public routing is limited.
    }

    return MapRoute(
      coordinates: [
        [start.latitude, start.longitude],
        [end.latitude, end.longitude],
      ],
      distanceMeters: _distanceMeters(start, end),
      durationSeconds: _estimatedWalkSeconds(start, end),
      isFallback: true,
    );
  }

  static String _titleFrom(Map<String, dynamic> json, String displayName) {
    final named = '${json['name'] ?? ''}'.trim();
    if (named.isNotEmpty) return named;
    final firstSegment = displayName.split(',').first.trim();
    return firstSegment.isEmpty ? 'Ubicacion seleccionada' : firstSegment;
  }

  static String _viewBoxAround(LatLng center) {
    const delta = 0.35;
    final left = center.longitude - delta;
    final top = center.latitude + delta;
    final right = center.longitude + delta;
    final bottom = center.latitude - delta;
    return '$left,$top,$right,$bottom';
  }

  static double _distanceMeters(LatLng start, LatLng end) {
    return const Distance().as(LengthUnit.Meter, start, end);
  }

  static double _estimatedWalkSeconds(LatLng start, LatLng end) {
    const walkingMetersPerSecond = 1.35;
    return _distanceMeters(start, end) / walkingMetersPerSecond;
  }
}
