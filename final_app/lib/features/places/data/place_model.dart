class Place {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final String imageUrl;
  final String phone;
  final String openingHours;

  const Place({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.imageUrl,
    required this.phone,
    required this.openingHours,
  });
}

class MapSearchResult {
  final String id;
  final String title;
  final String subtitle;
  final double latitude;
  final double longitude;

  const MapSearchResult({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.latitude,
    required this.longitude,
  });
}

class MapRoute {
  final List<List<double>> coordinates;
  final double distanceMeters;
  final double durationSeconds;
  final bool isFallback;

  const MapRoute({
    required this.coordinates,
    required this.distanceMeters,
    required this.durationSeconds,
    this.isFallback = false,
  });
}
