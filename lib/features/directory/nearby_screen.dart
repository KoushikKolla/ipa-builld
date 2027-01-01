import 'package:flutter/material.dart';

import '../../core/location/location_service.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/hlp_theme.dart';
import 'directory_service.dart';
import 'nearby_map_view.dart';
import 'service_detail_screen.dart';

class NearbyScreen extends StatefulWidget {
  final String initialCategory;
  final DetectedLocation? userLocation;

  const NearbyScreen({
    super.key,
    this.initialCategory = 'All Services',
    this.userLocation,
  });

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  final _searchCtrl = TextEditingController();
  late String _selectedCategory = widget.initialCategory;
  bool _mapView = false;
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _listings = const [];

  static const _categories = [
    'All Services',
    'Clinics',
    'Pharmacies',
    'Yoga',
    'Labs',
    'Hospitals',
    'Doctors',
    'Nurses',
    'Physios',
    'Insurance',
    'Video Call',
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant NearbyScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userLocation?.city != widget.userLocation?.city) {
      _load();
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final service = DirectoryService();
      final city = widget.userLocation?.city;
      List<Map<String, dynamic>> list;
      switch (_selectedCategory) {
        case 'Clinics':
          list = await service.fetchServicesByType('clinic');
          break;
        case 'Pharmacies':
          list = await service.fetchServicesByType('pharmacy');
          break;
        case 'Labs':
          list = await service.fetchServicesByType('diagnostic');
          break;
        case 'Yoga':
          list = await service.fetchServicesByType('yoga');
          break;
        case 'Doctors':
          list = await service.fetchDoctors(city: city, instantVideoOnly: false);
          break;
        case 'Nurses':
          list = await service.fetchServicesByType('nurse');
          break;
        case 'Physios':
          list = await service.fetchServicesByType('physio');
          break;
        case 'Insurance':
          list = await service.fetchServicesByType('insurance');
          break;
        case 'Video Call':
          list = await service.fetchDoctors(instantVideoOnly: true);
          break;
        default:
          list = await service.fetchHospitals(city: city);
      }
      if (!mounted) return;
      setState(() => _listings = list);
    } catch (err) {
      if (!mounted) return;
      setState(() => _error = ApiClient.formatError(err));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered = q.isEmpty
        ? _listings
        : _listings.where((item) {
            final text = [
              DirectoryService.displayName(item),
              DirectoryService.displayAddress(item),
              item['specialization'],
              item['hospitalType'],
              item['category'],
              item['serviceType'],
            ].where((e) => e != null).join(' ').toLowerCase();
            return text.contains(q);
          }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Nearby services',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '${filtered.length} listed',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: HlpColors.onSurfaceVariant,
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(width: 8),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, icon: Icon(Icons.list, size: 18)),
                  ButtonSegment(value: true, icon: Icon(Icons.map_outlined, size: 18)),
                ],
                selected: {_mapView},
                onSelectionChanged: (s) => setState(() => _mapView = s.first),
                showSelectedIcon: false,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Filter by name, area, or specialty...',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final cat = _categories[index];
              final selected = _selectedCategory == cat;
              return ChoiceChip(
                label: Text(cat),
                selected: selected,
                selectedColor: HlpColors.primary,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : HlpColors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) {
                  setState(() => _selectedCategory = cat);
                  _load();
                },
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_error!, textAlign: TextAlign.center),
                            const SizedBox(height: 12),
                            ElevatedButton(onPressed: _load, child: const Text('Retry')),
                          ],
                        ),
                      ),
                    )
                  : _mapView
                      ? NearbyMapView(
                          listings: filtered,
                          userLocation: widget.userLocation,
                        )
                      : filtered.isEmpty
                          ? const Center(
                              child: Text('No services found in this category.'),
                            )
                          : RefreshIndicator(
                              onRefresh: _load,
                              child: ListView.separated(
                                padding: const EdgeInsets.all(16),
                                itemCount: filtered.length,
                                separatorBuilder: (_, _) => const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final item = filtered[index];
                                  final name = DirectoryService.displayName(item);
                                  final address = DirectoryService.displayAddress(item);
                                  final phone = DirectoryService.displayPhone(item);
                                  final spec = (item['specialization'] ??
                                          item['hospitalType'] ??
                                          item['category'] ??
                                          item['serviceType'] ??
                                          'Healthcare')
                                      .toString();
                                  final timings = (item['opdTimings'] ??
                                          item['availableTime'] ??
                                          (item['isEmergencyAvailable'] == true ? '24x7 Open' : ''))
                                      .toString();
                                  final dist = DirectoryService.distanceKm(
                                    item,
                                    widget.userLocation?.latitude,
                                    widget.userLocation?.longitude,
                                  );
                                  final isVerified = item['verified'] == true;
                                  final isVideo = (item['instantVideoCall'] ?? '').toString().toUpperCase() == 'Y';

                                  return Card(
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(14),
                                      onTap: () => Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => ServiceDetailScreen(
                                            item: item,
                                            userLocation: widget.userLocation,
                                          ),
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(14),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    name,
                                                    style: const TextStyle(
                                                      fontSize: 15.5,
                                                      fontWeight: FontWeight.w700,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                                  decoration: BoxDecoration(
                                                    color: isVideo
                                                        ? const Color(0xFFCCFBF1)
                                                        : (isVerified ? HlpColors.secondaryContainer : const Color(0xFFF1F5F9)),
                                                    borderRadius: BorderRadius.circular(999),
                                                  ),
                                                  child: Text(
                                                    isVideo ? 'Instant Video' : (isVerified ? 'Open · Verified' : 'Listed'),
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.w700,
                                                      color: isVideo
                                                          ? const Color(0xFF0F766E)
                                                          : (isVerified ? HlpColors.onSecondaryContainer : HlpColors.onSurfaceVariant),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              [spec, address].where((s) => s.isNotEmpty).join(' · '),
                                              style: const TextStyle(
                                                fontSize: 12.5,
                                                color: HlpColors.onSurfaceVariant,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  [
                                                    if (dist != null) '${dist.toStringAsFixed(1)} km',
                                                    if (timings.isNotEmpty) timings,
                                                  ].join(' · '),
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color: HlpColors.onSurfaceVariant,
                                                  ),
                                                ),
                                                Text(
                                                  isVerified ? 'Verified Profile' : 'Pending Review',
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                    color: HlpColors.primary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 12),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: ElevatedButton.icon(
                                                    onPressed: phone.isNotEmpty
                                                        ? () => DirectoryService.launchCall(phone)
                                                        : () => Navigator.of(context).push(
                                                              MaterialPageRoute(
                                                                builder: (_) => ServiceDetailScreen(
                                                                  item: item,
                                                                  userLocation: widget.userLocation,
                                                                ),
                                                              ),
                                                            ),
                                                    icon: Icon(phone.isNotEmpty ? Icons.call_outlined : Icons.person_outline, size: 17),
                                                    label: Text(phone.isNotEmpty ? 'Call' : 'Profile'),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: OutlinedButton.icon(
                                                    onPressed: () => DirectoryService.launchDirections(item),
                                                    icon: const Icon(Icons.directions_outlined, size: 17),
                                                    label: const Text('Directions'),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
        ),
      ],
    );
  }
}
