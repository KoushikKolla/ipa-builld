import 'package:flutter/material.dart';

import '../../core/location/location_service.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/hlp_theme.dart';
import 'directory_service.dart';
import 'emergency_screen.dart';
import 'instant_video_screen.dart';
import 'service_detail_screen.dart';
import 'service_subcategories_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<String> onCategorySelected;
  final VoidCallback onListServiceTap;
  final DetectedLocation? userLocation;

  const HomeScreen({
    super.key,
    required this.onCategorySelected,
    required this.onListServiceTap,
    this.userLocation,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _gridItems = [
    _ServiceTileData('Instant Video Call', 'Doctors online', Icons.videocam_rounded, 'InstantVideo', Color(0xFF0D9488), Color(0xFFCCFBF1)),
    _ServiceTileData('Clinics & Doctors', 'OPD & specialists', Icons.local_hospital_rounded, 'Clinics', Color(0xFF0284C7), Color(0xFFE0F2FE)),
    _ServiceTileData('Pharmacies', '24x7 medical stores', Icons.local_pharmacy_rounded, 'Pharmacies', Color(0xFF16A34A), Color(0xFFDCFCE7)),
    _ServiceTileData('Yoga & Wellness', 'Holistic batches', Icons.self_improvement_rounded, 'Yoga', Color(0xFF9333EA), Color(0xFFF3E8FF)),
    _ServiceTileData('Hospitals', 'Multi-specialty', Icons.apartment_rounded, 'Hospitals', Color(0xFF2563EB), Color(0xFFDBEAFE)),
    _ServiceTileData('Labs & Tests', 'Blood & scans', Icons.science_rounded, 'Labs', Color(0xFF7C3AED), Color(0xFFEDE9FE)),
    _ServiceTileData('24x7 Emergency', 'Urgent & ambulance', Icons.emergency_rounded, 'Emergency', Color(0xFFDC2626), Color(0xFFFEE2E2)),
    _ServiceTileData('Home Nurses', 'Bedside care', Icons.volunteer_activism_rounded, 'Nurses', Color(0xFFDB2777), Color(0xFFFCE7F3)),
    _ServiceTileData('Physiotherapy', 'Rehab & ortho', Icons.accessibility_new_rounded, 'Physios', Color(0xFFD97706), Color(0xFFFEF3C7)),
    _ServiceTileData('Insurance', 'Cashless plans', Icons.verified_user_rounded, 'Insurance', Color(0xFF0F766E), Color(0xFFCCFBF1)),
  ];

  final _yogaNameCtrl = TextEditingController();
  final _yogaMobileCtrl = TextEditingController();
  bool _yogaSending = false;
  String? _yogaStatusMsg;
  bool _yogaStatusError = false;

  bool _loadingLive = true;
  String? _liveError;
  List<Map<String, dynamic>> _liveListings = const [];

  @override
  void initState() {
    super.initState();
    _loadLiveFromDb();
  }

  @override
  void dispose() {
    _yogaNameCtrl.dispose();
    _yogaMobileCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitYogaLead() async {
    final name = _yogaNameCtrl.text.trim();
    final digits = _yogaMobileCtrl.text
        .replaceAll(RegExp(r'\D'), '')
        .replaceFirst(RegExp(r'^91(?=\d{10}$)'), '')
        .replaceFirst(RegExp(r'^0(?=\d{10}$)'), '');
    if (name.isEmpty || !RegExp(r'^[6-9]\d{9}$').hasMatch(digits)) {
      setState(() {
        _yogaStatusError = true;
        _yogaStatusMsg = 'Enter your name and valid 10-digit mobile (starts with 6-9).';
      });
      return;
    }
    setState(() {
      _yogaSending = true;
      _yogaStatusMsg = null;
    });
    try {
      await DirectoryService().submitYogaLead(name: name, mobileNumber: digits);
      if (!mounted) return;
      _yogaNameCtrl.clear();
      _yogaMobileCtrl.clear();
      setState(() {
        _yogaStatusError = false;
        _yogaStatusMsg = 'Thank you! Our yoga team will call you back shortly.';
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _yogaStatusError = true;
        _yogaStatusMsg = ApiClient.formatError(err);
      });
    } finally {
      if (mounted) setState(() => _yogaSending = false);
    }
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userLocation?.city != widget.userLocation?.city) {
      _loadLiveFromDb();
    }
  }

  Future<void> _loadLiveFromDb() async {
    setState(() {
      _loadingLive = true;
      _liveError = null;
    });
    try {
      final list = await DirectoryService().fetchHospitals(
        city: widget.userLocation?.city,
      );
      if (!mounted) return;
      setState(() => _liveListings = list);
    } catch (err) {
      if (!mounted) return;
      setState(() => _liveError = ApiClient.formatError(err));
    } finally {
      if (mounted) setState(() => _loadingLive = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadLiveFromDb,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Healthcare, wellness & home services',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              height: 1.15,
              color: HlpColors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Find local clinics, hospitals, pharmacies, diagnostic labs, and emergency care near you.',
            style: TextStyle(fontSize: 13, color: HlpColors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: () => widget.onCategorySelected('All Services'),
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: HlpColors.surfaceLow,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: HlpColors.outlineVariant),
              ),
              child: const Row(
                children: [
                  Icon(Icons.search, color: HlpColors.outline),
                  SizedBox(width: 10),
                  Text(
                    'Search clinics, hospitals, pharmacies, labs...',
                    style: TextStyle(color: HlpColors.outline, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Browse all services',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              TextButton(
                onPressed: () => widget.onCategorySelected('All Services'),
                child: const Text('View all'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
            ),
            clipBehavior: Clip.antiAlias,
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _gridItems.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                mainAxisSpacing: 1,
                crossAxisSpacing: 1,
                childAspectRatio: 0.78,
              ),
              itemBuilder: (context, index) {
                final item = _gridItems[index];
                return Material(
                  color: Colors.white,
                  child: InkWell(
                    onTap: () {
                      if (item.categoryKey == 'InstantVideo') {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const InstantVideoScreen()),
                        );
                      } else if (item.categoryKey == 'Emergency') {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const EmergencyScreen()),
                        );
                      } else {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ServiceSubcategoriesScreen(
                              categoryKey: item.categoryKey,
                              title: item.title,
                              userLocation: widget.userLocation,
                            ),
                          ),
                        );
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: item.bgColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(item.icon, color: item.iconColor, size: 20),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.title,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.5,
                              height: 1.15,
                              fontWeight: FontWeight.w600,
                              color: HlpColors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFECFDF5), Color(0xFFE0F2FE)],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFBAE6FD)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'YOGA & HOLISTIC WELLNESS',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: Color(0xFF0369A1),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Yoga Classes — Morning, Evening & Therapeutic Batches',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Share your details for a callback from certified local & online yoga instructors.',
                  style: TextStyle(fontSize: 12, color: HlpColors.onSurfaceVariant),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _yogaNameCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Your Name *',
                          isDense: true,
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _yogaMobileCtrl,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        decoration: const InputDecoration(
                          hintText: '10-digit Mobile *',
                          counterText: '',
                          isDense: true,
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _yogaSending ? null : _submitYogaLead,
                    child: Text(_yogaSending ? 'Sending...' : 'Request Callback'),
                  ),
                ),
                if (_yogaStatusMsg != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _yogaStatusMsg!,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _yogaStatusError ? HlpColors.error : const Color(0xFF0F766E),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Open nearby now',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              Text(
                widget.userLocation?.city.isNotEmpty == true
                    ? widget.userLocation!.city
                    : 'Live DB',
                style: const TextStyle(fontSize: 12, color: HlpColors.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_loadingLive)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_liveError != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Text(_liveError!, style: const TextStyle(fontSize: 12)),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: _loadLiveFromDb,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          else if (_liveListings.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No listings returned from the database for this area.',
                  style: TextStyle(fontSize: 13, color: HlpColors.onSurfaceVariant),
                ),
              ),
            )
          else
            ..._liveListings.where((item) => DirectoryService.displayName(item).isNotEmpty).take(6).map((item) {
              final name = DirectoryService.displayName(item);
              final loc = DirectoryService.displayAddress(item);
              final phone = DirectoryService.displayPhone(item);
              final spec = (item['hospitalType'] ?? item['category'] ?? item['serviceType'] ?? '').toString().trim();
              final timings = (item['opdTimings'] ?? (item['isEmergencyAvailable'] == true ? '24x7 Open' : '')).toString().trim();
              final dist = DirectoryService.distanceKm(
                item,
                widget.userLocation?.latitude,
                widget.userLocation?.longitude,
              );
              final isVerified = item['verified'] == true;
              final subLine = [spec, loc].where((s) => s.isNotEmpty).join(' · ');
              final metaLine = [
                if (dist != null) '${dist.toStringAsFixed(1)} km',
                if (timings.isNotEmpty) timings,
              ].join(' · ');

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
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
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(
                                  color: isVerified ? HlpColors.secondaryContainer : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  isVerified ? 'Open Now' : 'Listed',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: isVerified ? HlpColors.onSecondaryContainer : HlpColors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (subLine.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              subLine,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: HlpColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                          if (metaLine.isNotEmpty || isVerified) ...[
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    metaLine,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: HlpColors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                Text(
                                  isVerified ? 'Verified' : 'Pending Review',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: HlpColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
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
                ),
              );
            }),
          const SizedBox(height: 12),
          Card(
            color: HlpColors.surfaceLow,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Run a clinic, pharmacy, or lab?',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Add your service to HolistoPulse so nearby families can call or book directly.',
                    style: TextStyle(fontSize: 13, color: HlpColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: widget.onListServiceTap,
                    icon: const Icon(Icons.add_business_outlined, size: 18),
                    label: const Text('List Your Service'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceTileData {
  final String title;
  final String subtitle;
  final IconData icon;
  final String categoryKey;
  final Color iconColor;
  final Color bgColor;

  const _ServiceTileData(
    this.title,
    this.subtitle,
    this.icon,
    this.categoryKey,
    this.iconColor,
    this.bgColor,
  );
}
