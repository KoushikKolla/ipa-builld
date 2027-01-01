import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/location/location_service.dart';
import '../../core/theme/hlp_theme.dart';
import 'directory_service.dart';
import 'service_detail_screen.dart';

class NearbyMapView extends StatefulWidget {
  final List<Map<String, dynamic>> listings;
  final DetectedLocation? userLocation;

  const NearbyMapView({
    super.key,
    required this.listings,
    this.userLocation,
  });

  @override
  State<NearbyMapView> createState() => _NearbyMapViewState();
}

class _NearbyMapViewState extends State<NearbyMapView> {
  Map<String, dynamic>? _selectedItem;

  LatLng? _extractCoords(Map<String, dynamic> item) {
    final rawLat = item['latitude'] ?? item['lat'];
    final rawLng = item['longitude'] ?? item['lng'] ?? item['lon'];
    final lat = rawLat is num ? rawLat.toDouble() : double.tryParse(rawLat?.toString() ?? '');
    final lng = rawLng is num ? rawLng.toDouble() : double.tryParse(rawLng?.toString() ?? '');
    if (lat == null || lng == null || (lat == 0 && lng == 0)) return null;
    return LatLng(lat, lng);
  }

  @override
  Widget build(BuildContext context) {
    final mappable = <({Map<String, dynamic> item, LatLng point})>[];
    for (final item in widget.listings) {
      final pt = _extractCoords(item);
      if (pt != null) {
        mappable.add((item: item, point: pt));
      }
    }

    final initialCenter = widget.userLocation != null
        ? LatLng(widget.userLocation!.latitude, widget.userLocation!.longitude)
        : (mappable.isNotEmpty ? mappable.first.point : const LatLng(17.3850, 78.4867));

    return Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: initialCenter,
            initialZoom: 12.5,
            onTap: (_, _) => setState(() => _selectedItem = null),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.holistopulse.hlp.hlp_mobile',
            ),
            MarkerLayer(
              markers: [
                if (widget.userLocation != null)
                  Marker(
                    point: LatLng(
                      widget.userLocation!.latitude,
                      widget.userLocation!.longitude,
                    ),
                    width: 24,
                    height: 24,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.blueAccent,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                    ),
                  ),
                ...mappable.map(
                  (entry) => Marker(
                    point: entry.point,
                    width: 40,
                    height: 40,
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedItem = entry.item),
                      child: const Icon(
                        Icons.location_on,
                        color: HlpColors.primary,
                        size: 36,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        if (mappable.isEmpty)
          Positioned(
            top: 12,
            left: 16,
            right: 16,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Showing ${widget.userLocation?.displayLabel ?? 'map'}. '
                  'No listings in this filter include latitude/longitude coordinates.',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ),
        if (_selectedItem != null)
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DirectoryService.displayName(_selectedItem!),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DirectoryService.displayAddress(_selectedItem!),
                      style: const TextStyle(
                        fontSize: 12,
                        color: HlpColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ServiceDetailScreen(
                                    item: _selectedItem!,
                                    userLocation: widget.userLocation,
                                  ),
                                ),
                              );
                            },
                            child: const Text('View Profile'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () => DirectoryService.launchDirections(_selectedItem!),
                          icon: const Icon(Icons.directions_outlined, size: 17),
                          label: const Text('Directions'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
