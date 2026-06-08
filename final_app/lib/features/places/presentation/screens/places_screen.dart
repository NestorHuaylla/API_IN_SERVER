import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/user_greeting.dart';
import '../../data/place_model.dart';
import '../../providers/places_provider.dart';

class PlacesScreen extends ConsumerStatefulWidget {
  const PlacesScreen({super.key});

  @override
  ConsumerState<PlacesScreen> createState() => _PlacesScreenState();
}

class _PlacesScreenState extends ConsumerState<PlacesScreen> {
  static const LatLng _fallbackCenter = LatLng(-12.0464, -77.0428);

  final _mapController = MapController();
  final _searchController = TextEditingController();
  Timer? _searchDebounce;
  bool _mapReady = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(placesProvider.notifier).startLocationTracking();
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<PlacesState>(placesProvider, (previous, next) {
      if (!_mapReady) return;

      final routeChanged = previous?.routePoints != next.routePoints;
      if (routeChanged && next.routePoints.length > 1) {
        _mapController.fitCamera(
          CameraFit.coordinates(
            coordinates: next.routePoints,
            padding: const EdgeInsets.fromLTRB(48, 150, 48, 230),
            maxZoom: 17,
          ),
        );
        return;
      }

      final user = next.userLatLng;
      final userChanged = previous?.userLatLng != user;
      if (next.isFollowingUser && user != null && userChanged) {
        _mapController.move(user, 16);
      }
    });

    final state = ref.watch(placesProvider);
    final center = state.userLatLng ?? _fallbackCenter;

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: state.userLatLng == null ? 13 : 16,
              maxZoom: 19,
              onMapReady: () {
                _mapReady = true;
                final user = ref.read(placesProvider).userLatLng;
                if (user != null) _mapController.move(user, 16);
              },
              onTap: (_, point) {
                ref.read(placesProvider.notifier)
                  ..setFollowingUser(false)
                  ..routeToPoint(point);
              },
              onMapEvent: (event) {
                if (event.source == MapEventSource.dragStart ||
                    event.source == MapEventSource.onDrag ||
                    event.source == MapEventSource.onMultiFinger ||
                    event.source == MapEventSource.scrollWheel) {
                  ref.read(placesProvider.notifier).setFollowingUser(false);
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.final_app',
                maxNativeZoom: 19,
              ),
              if (state.routePoints.length > 1)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: state.routePoints,
                      color: state.isFallbackRoute
                          ? AppColors.warning
                          : AppColors.primary,
                      strokeWidth: 6,
                      borderColor: AppColors.darkBackground,
                      borderStrokeWidth: 2,
                    ),
                  ],
                ),
              MarkerLayer(markers: _markersFor(state)),
              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution(
                    'OpenStreetMap contributors',
                    onTap: () => launchUrl(
                      Uri.parse('https://www.openstreetmap.org/copyright'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const UserGreeting(color: AppColors.textPrimary),
                  const SizedBox(height: 14),
                  _SearchPanel(
                    controller: _searchController,
                    state: state,
                    onChanged: _onSearchChanged,
                    onResultTap: (result) {
                      _searchController.text = result.title;
                      ref.read(placesProvider.notifier)
                        ..setFollowingUser(false)
                        ..routeTo(result);
                    },
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 18,
            bottom: 112,
            child: _MapControls(
              isLocating: state.isLocating,
              isFollowing: state.isFollowingUser,
              hasDestination: state.destination != null,
              onLocate: () {
                ref.read(placesProvider.notifier)
                  ..setFollowingUser(true)
                  ..startLocationTracking();
                final user = ref.read(placesProvider).userLatLng;
                if (user != null && _mapReady) {
                  _mapController.move(user, 16);
                }
              },
              onClear: () {
                _searchController.clear();
                ref.read(placesProvider.notifier).clearDestination();
              },
            ),
          ),
          if (state.destination != null)
            Positioned(
              left: 18,
              right: 18,
              bottom: 112,
              child: _RouteSheet(
                state: state,
                onNavigate: () => _openExternalNavigation(state.destination!),
              ),
            ),
          if (state.error.isNotEmpty)
            Positioned(
              left: 18,
              right: 18,
              bottom: state.destination == null ? 112 : 232,
              child: _StatusBanner(message: state.error),
            ),
        ],
      ),
    );
  }

  List<Marker> _markersFor(PlacesState state) {
    final markers = <Marker>[];
    final user = state.userLatLng;
    if (user != null) {
      markers.add(
        Marker(
          point: user,
          width: 62,
          height: 62,
          child: const _UserLocationMarker(),
        ),
      );
    }

    final destination = state.destination;
    if (destination != null) {
      markers.add(
        Marker(
          point: LatLng(destination.latitude, destination.longitude),
          width: 56,
          height: 56,
          child: const _DestinationMarker(),
        ),
      );
    }

    return markers;
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 420), () {
      ref.read(placesProvider.notifier).search(value);
    });
  }

  Future<void> _openExternalNavigation(MapSearchResult destination) async {
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&destination=${destination.latitude},${destination.longitude}'
      '&travelmode=walking',
    );

    final opened = await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir la navegacion externa')),
      );
    }
  }
}

class _SearchPanel extends StatelessWidget {
  final TextEditingController controller;
  final PlacesState state;
  final ValueChanged<String> onChanged;
  final ValueChanged<MapSearchResult> onResultTap;

  const _SearchPanel({
    required this.controller,
    required this.state,
    required this.onChanged,
    required this.onResultTap,
  });

  @override
  Widget build(BuildContext context) {
    final showResults = state.searchResults.isNotEmpty || state.isSearching;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.darkSurface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.darkBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.24),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            height: 52,
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Busca una direccion o toca el mapa',
                hintStyle: TextStyle(color: AppColors.textSecondary),
                prefixIcon: Icon(Icons.search_rounded),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
          if (showResults) const Divider(height: 1),
          if (state.isSearching)
            const Padding(
              padding: EdgeInsets.all(14),
              child: LinearProgressIndicator(),
            )
          else if (state.searchResults.isNotEmpty)
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 230),
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: state.searchResults.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final result = state.searchResults[index];
                  return ListTile(
                    dense: true,
                    leading: const Icon(
                      Icons.place_rounded,
                      color: AppColors.primary,
                    ),
                    title: Text(
                      result.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    subtitle: Text(
                      result.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    onTap: () => onResultTap(result),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _MapControls extends StatelessWidget {
  final bool isLocating;
  final bool isFollowing;
  final bool hasDestination;
  final VoidCallback onLocate;
  final VoidCallback onClear;

  const _MapControls({
    required this.isLocating,
    required this.isFollowing,
    required this.hasDestination,
    required this.onLocate,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _FloatingMapButton(
          tooltip: isFollowing ? 'Siguiendo ubicacion' : 'Centrar ubicacion',
          icon: isFollowing
              ? Icons.my_location_rounded
              : Icons.location_searching_rounded,
          isLoading: isLocating,
          onPressed: onLocate,
        ),
        if (hasDestination) ...[
          const SizedBox(height: 10),
          _FloatingMapButton(
            tooltip: 'Limpiar destino',
            icon: Icons.close_rounded,
            onPressed: onClear,
          ),
        ],
      ],
    );
  }
}

class _FloatingMapButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final bool isLoading;
  final VoidCallback onPressed;

  const _FloatingMapButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(999),
      child: IconButton(
        tooltip: tooltip,
        onPressed: isLoading ? null : onPressed,
        color: AppColors.textOnPrimary,
        icon: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(icon),
      ),
    );
  }
}

class _RouteSheet extends StatelessWidget {
  final PlacesState state;
  final VoidCallback onNavigate;

  const _RouteSheet({required this.state, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final destination = state.destination!;
    final distance = _formatDistance(state.routeDistanceMeters);
    final duration = _formatDuration(state.routeDurationSeconds);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.darkSurface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.darkBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.24),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              destination.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _RouteMetric(icon: Icons.route_rounded, value: distance),
                const SizedBox(width: 12),
                _RouteMetric(icon: Icons.schedule_rounded, value: duration),
                const Spacer(),
                FilledButton.icon(
                  onPressed: state.isRouting || state.userLocation == null
                      ? null
                      : onNavigate,
                  icon: const Icon(Icons.navigation_rounded, size: 18),
                  label: const Text('Navegar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _formatDistance(double? meters) {
    if (meters == null) return 'Calculando';
    if (meters < 1000) return '${meters.round()} m';
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  static String _formatDuration(double? seconds) {
    if (seconds == null) return '...';
    final minutes = (seconds / 60).ceil();
    if (minutes < 60) return '$minutes min';
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    return rest == 0 ? '$hours h' : '$hours h $rest min';
  }
}

class _RouteMetric extends StatelessWidget {
  final IconData icon;
  final String value;

  const _RouteMetric({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 18),
        const SizedBox(width: 5),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _StatusBanner extends StatelessWidget {
  final String message;

  const _StatusBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.darkSurface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.55)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(
              Icons.info_outline_rounded,
              color: AppColors.warning,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserLocationMarker extends StatelessWidget {
  const _UserLocationMarker();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: AppColors.secondary.withValues(alpha: 0.18),
            shape: BoxShape.circle,
          ),
        ),
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: AppColors.secondary,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.textPrimary, width: 3),
          ),
        ),
      ],
    );
  }
}

class _DestinationMarker extends StatelessWidget {
  const _DestinationMarker();

  @override
  Widget build(BuildContext context) {
    return const Icon(
      Icons.location_on_rounded,
      color: AppColors.accent,
      size: 48,
    );
  }
}
