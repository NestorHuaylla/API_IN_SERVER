import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../data/place_model.dart';

class PlaceCard extends StatelessWidget {
  final Place place;
  final Position? userLocation;

  const PlaceCard({
    super.key,
    required this.place,
    this.userLocation,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    String distanceStr = '';
    if (userLocation != null) {
      final distanceInMeters = Geolocator.distanceBetween(
        userLocation!.latitude,
        userLocation!.longitude,
        place.latitude,
        place.longitude,
      );
      if (distanceInMeters < 1000) {
        distanceStr = '${distanceInMeters.toStringAsFixed(0)} m';
      } else {
        distanceStr = '${(distanceInMeters / 1000).toStringAsFixed(1)} km';
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          context.push('/places/${place.id}', extra: place);
        },
        child: Row(
          children: [
            // Imagen
            SizedBox(
              width: 100,
              height: 100,
              child: Image.network(
                place.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: theme.colorScheme.surfaceContainerHighest,
                  child: const Center(child: Icon(Icons.store)),
                ),
              ),
            ),
            // Detalles
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSizes.xs),
                    Text(
                      place.address,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSizes.sm),
                    Row(
                      children: [
                        if (distanceStr.isNotEmpty) ...[
                          Icon(Icons.location_on, size: 14, color: theme.colorScheme.primary),
                          const SizedBox(width: 4),
                          Text(
                            distanceStr,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
