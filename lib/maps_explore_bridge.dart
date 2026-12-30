// lib/maps_explore_bridge.dart
import 'package:flutter/material.dart';
import 'main.dart';

String? buildStaticMapImageUrl({
  required double latitude,
  required double longitude,
  String? googleMapsApiKey,
  int width = 520,
  int height = 240,
  int zoom = 15,
}) {
  if (googleMapsApiKey == null || googleMapsApiKey.trim().isEmpty) {
    return null;
  }
  return Uri.https('maps.googleapis.com', '/maps/api/staticmap', {
    'center': '$latitude,$longitude',
    'zoom': '$zoom',
    'size': '${width}x$height',
    'scale': '2',
    'maptype': 'roadmap',
    'markers': 'color:orange|$latitude,$longitude',
    'key': googleMapsApiKey.trim(),
  }).toString();
}

class JogjisMapPreviewCard extends StatelessWidget {
  const JogjisMapPreviewCard({
    super.key,
    required this.destination,
    required this.onOpenDetail,
    required this.onOpenInExplore,
    this.googleMapsApiKey,
  });

  final Destination destination;
  final VoidCallback onOpenDetail;
  final VoidCallback onOpenInExplore;
  final String? googleMapsApiKey;

  @override
  Widget build(BuildContext context) {
    final mapUrl = buildStaticMapImageUrl(
      latitude: destination.latitude,
      longitude: destination.longitude,
      googleMapsApiKey: googleMapsApiKey,
    );
    final hasCustomAsset = destination.assetPath != kHeroBannerAsset;

    return Card(
      elevation: 6,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 96,
                height: 82,
                child: hasCustomAsset
                    ? Image.asset(
                        destination.assetPath,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _MapFallbackTile(
                          lat: destination.latitude,
                          lng: destination.longitude,
                          url: mapUrl,
                        ),
                      )
                    : _MapFallbackTile(
                        lat: destination.latitude,
                        lng: destination.longitude,
                        url: mapUrl,
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    destination.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    destination.address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onPressed: onOpenDetail,
                        child: const Text('Detail'),
                      ),
                      const SizedBox(width: 6),
                      FilledButton.tonal(
                        style: FilledButton.tonalStyle(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onPressed: onOpenInExplore,
                        child: const Text('Jelajah'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapFallbackTile extends StatelessWidget {
  const _MapFallbackTile({
    required this.lat,
    required this.lng,
    this.url,
  });

  final double lat;
  final double lng;
  final String? url;

  @override
  Widget build(BuildContext context) {
    if (url != null) {
      return Image.network(
        url!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _CoordBadge(lat: lat, lng: lng),
      );
    }
    return _CoordBadge(lat: lat, lng: lng);
  }
}

class _CoordBadge extends StatelessWidget {
  const _CoordBadge({required this.lat, required this.lng});

  final double lat;
  final double lng;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.softMint,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.map_rounded, color: AppTheme.primaryGreen, size: 20),
          const SizedBox(height: 2),
          Text(
            '${lat.toStringAsFixed(2)}, ${lng.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.primaryGreen,
            ),
          ),
        ],
      ),
    );
  }
}

class ExploreMapSyncBanner extends StatelessWidget {
  const ExploreMapSyncBanner({
    super.key,
    required this.count,
    required this.onClear,
    required this.onReopenMap,
  });

  final int count;
  final VoidCallback onClear;
  final VoidCallback onReopenMap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.softMint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.pin_drop_rounded, color: AppTheme.primaryGreen, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Filter aktif dari Peta ($count pin)',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
                color: AppTheme.primaryGreen,
              ),
            ),
          ),
          TextButton(
            onPressed: onReopenMap,
            child: const Text('Peta'),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: onClear,
            icon: const Icon(Icons.close, size: 18),
          ),
        ],
      ),
    );
  }
}