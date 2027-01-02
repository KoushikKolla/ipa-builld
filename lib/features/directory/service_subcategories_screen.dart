import 'package:flutter/material.dart';

import '../../core/location/location_service.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/hlp_theme.dart';
import 'directory_service.dart';
import 'service_detail_screen.dart';

class ServiceSubcategoriesScreen extends StatefulWidget {
  final String categoryKey;
  final String title;
  final DetectedLocation? userLocation;

  const ServiceSubcategoriesScreen({
    super.key,
    required this.categoryKey,
    required this.title,
    this.userLocation,
  });

  @override
  State<ServiceSubcategoriesScreen> createState() => _ServiceSubcategoriesScreenState();
}

class _ServiceSubcategoriesScreenState extends State<ServiceSubcategoriesScreen> {
  static const Map<String, List<_SubCategoryItem>> _taxonomy = {
    'Hospitals': [
      _SubCategoryItem('All Hospitals', '', Icons.apartment_rounded, Color(0xFF2563EB)),
      _SubCategoryItem('Super Speciality', 'Super', Icons.stars_rounded, Color(0xFF7C3AED)),
      _SubCategoryItem('Multi-Speciality', 'Multi', Icons.local_hospital_rounded, Color(0xFF0284C7)),
      _SubCategoryItem('Corporate Hospitals', 'Corporate', Icons.business_rounded, Color(0xFF0F766E)),
      _SubCategoryItem('Children Hospitals', 'Child', Icons.child_care_rounded, Color(0xFFDB2777)),
      _SubCategoryItem('Maternity Hospitals', 'Maternity', Icons.pregnant_woman_rounded, Color(0xFFBE123C)),
      _SubCategoryItem('Cardiac Hospitals', 'Cardiac', Icons.favorite_rounded, Color(0xFFDC2626)),
      _SubCategoryItem('Eye Hospitals', 'Eye', Icons.visibility_rounded, Color(0xFF0369A1)),
      _SubCategoryItem('Dental Hospitals', 'Dental', Icons.medical_services_rounded, Color(0xFF0D9488)),
      _SubCategoryItem('Cancer Hospitals', 'Cancer', Icons.healing_rounded, Color(0xFF9333EA)),
      _SubCategoryItem('Orthopaedic', 'Ortho', Icons.accessibility_new_rounded, Color(0xFFD97706)),
      _SubCategoryItem('Public Hospitals', 'Public', Icons.account_balance_rounded, Color(0xFF1D4ED8)),
      _SubCategoryItem('Private Hospitals', 'Private', Icons.domain_rounded, Color(0xFF0F766E)),
      _SubCategoryItem('Nursing Homes', 'Nursing', Icons.bed_rounded, Color(0xFF0284C7)),
      _SubCategoryItem('Trauma & ICU', 'Trauma', Icons.emergency_rounded, Color(0xFFDC2626)),
    ],
    'Clinics': [
      _SubCategoryItem('All Clinics & Doctors', '', Icons.local_hospital_rounded, Color(0xFF0284C7)),
      _SubCategoryItem('General Physicians', 'General', Icons.medical_services_rounded, Color(0xFF0369A1)),
      _SubCategoryItem('Cardiologists', 'Cardiolog', Icons.favorite_rounded, Color(0xFFBE123C)),
      _SubCategoryItem('Diabetologists', 'Diabet', Icons.bloodtype_rounded, Color(0xFF1D4ED8)),
      _SubCategoryItem('Dermatologists', 'Dermat', Icons.auto_awesome_rounded, Color(0xFFDB2777)),
      _SubCategoryItem('Pediatricians', 'Pediatric', Icons.child_care_rounded, Color(0xFFD97706)),
      _SubCategoryItem('Gynecologists', 'Gynec', Icons.pregnant_woman_rounded, Color(0xFF9333EA)),
      _SubCategoryItem('ENT Specialists', 'ENT', Icons.hearing_rounded, Color(0xFF0F766E)),
      _SubCategoryItem('Dental Clinics', 'Dental', Icons.health_and_safety_rounded, Color(0xFF0D9488)),
    ],
    'Pharmacies': [
      _SubCategoryItem('All Pharmacies', '', Icons.local_pharmacy_rounded, Color(0xFF16A34A)),
      _SubCategoryItem('24x7 Medical Stores', '24x7', Icons.schedule_rounded, Color(0xFF0D9488)),
      _SubCategoryItem('Generic Medicine', 'Generic', Icons.medication_rounded, Color(0xFF0284C7)),
      _SubCategoryItem('Ayurvedic & Herbal', 'Ayurved', Icons.spa_rounded, Color(0xFF15803D)),
      _SubCategoryItem('Surgical & Oxygen', 'Surgical', Icons.medical_information_rounded, Color(0xFF2563EB)),
      _SubCategoryItem('Home Delivery', 'Delivery', Icons.local_shipping_rounded, Color(0xFFD97706)),
    ],
    'Yoga': [
      _SubCategoryItem('All Yoga & Wellness', '', Icons.self_improvement_rounded, Color(0xFF9333EA)),
      _SubCategoryItem('Morning & Evening', 'Morning', Icons.wb_sunny_rounded, Color(0xFFD97706)),
      _SubCategoryItem('Therapeutic Yoga', 'Therapeutic', Icons.healing_rounded, Color(0xFF0F766E)),
      _SubCategoryItem('Pranayama', 'Pranayama', Icons.air_rounded, Color(0xFF0284C7)),
      _SubCategoryItem('Pre-Natal Yoga', 'Natal', Icons.pregnant_woman_rounded, Color(0xFFDB2777)),
      _SubCategoryItem('Ayurveda & Detox', 'Ayurved', Icons.spa_rounded, Color(0xFF16A34A)),
    ],
    'Labs': [
      _SubCategoryItem('All Labs & Tests', '', Icons.science_rounded, Color(0xFF7C3AED)),
      _SubCategoryItem('Blood Tests & CBC', 'Blood', Icons.bloodtype_rounded, Color(0xFFDC2626)),
      _SubCategoryItem('Thyroid & Diabetes', 'Thyroid', Icons.biotech_rounded, Color(0xFF0284C7)),
      _SubCategoryItem('Full Body Checkup', 'Checkup', Icons.fact_check_rounded, Color(0xFF0F766E)),
      _SubCategoryItem('MRI & CT Scan', 'MRI', Icons.monitor_heart_rounded, Color(0xFF7C3AED)),
      _SubCategoryItem('X-Ray & Ultrasound', 'X-Ray', Icons.medical_information_rounded, Color(0xFF2563EB)),
    ],
    'Nurses': [
      _SubCategoryItem('All Home Nurses', '', Icons.volunteer_activism_rounded, Color(0xFFDB2777)),
      _SubCategoryItem('ICU Trained Nurse', 'ICU', Icons.monitor_heart_rounded, Color(0xFFDC2626)),
      _SubCategoryItem('Elder Care', 'Elder', Icons.elderly_rounded, Color(0xFF0284C7)),
      _SubCategoryItem('Post-Surgery Care', 'Surgery', Icons.healing_rounded, Color(0xFF0F766E)),
      _SubCategoryItem('Mother & Baby Care', 'Baby', Icons.child_friendly_rounded, Color(0xFFD97706)),
      _SubCategoryItem('Injection & Dressing', 'Dressing', Icons.vaccines_rounded, Color(0xFF7C3AED)),
    ],
    'Physios': [
      _SubCategoryItem('All Physiotherapy', '', Icons.accessibility_new_rounded, Color(0xFFD97706)),
      _SubCategoryItem('Ortho & Spine', 'Ortho', Icons.healing_rounded, Color(0xFF0284C7)),
      _SubCategoryItem('Sports Injury', 'Sports', Icons.directions_run_rounded, Color(0xFF16A34A)),
      _SubCategoryItem('Neuro Rehab', 'Neuro', Icons.psychology_rounded, Color(0xFF7C3AED)),
      _SubCategoryItem('Home Visit Physio', 'Home', Icons.home_rounded, Color(0xFF0F766E)),
    ],
    'Insurance': [
      _SubCategoryItem('All Insurance', '', Icons.verified_user_rounded, Color(0xFF0F766E)),
      _SubCategoryItem('Family Floater', 'Family', Icons.family_restroom_rounded, Color(0xFF0284C7)),
      _SubCategoryItem('Senior Citizen', 'Senior', Icons.elderly_rounded, Color(0xFFD97706)),
      _SubCategoryItem('Cashless TPA Desk', 'TPA', Icons.credit_card_rounded, Color(0xFF2563EB)),
      _SubCategoryItem('Critical Illness', 'Critical', Icons.shield_rounded, Color(0xFFDC2626)),
    ],
  };

  String? _selectedSubTitle;
  bool _loading = false;
  String? _error;
  List<Map<String, dynamic>> _items = const [];

  Future<void> _loadSubcategory(_SubCategoryItem sub) async {
    setState(() {
      _selectedSubTitle = sub.title;
      _loading = true;
      _error = null;
    });
    try {
      final service = DirectoryService();
      final city = widget.userLocation?.city;
      List<Map<String, dynamic>> raw;
      switch (widget.categoryKey) {
        case 'Hospitals':
          raw = await service.fetchHospitals(city: city);
          break;
        case 'Clinics':
          final docs = await service.fetchDoctors(city: city, specialty: sub.filterKeyword.isEmpty ? null : sub.filterKeyword);
          final clinics = await service.fetchServicesByType('clinic');
          raw = [...docs, ...clinics];
          break;
        case 'Pharmacies':
          raw = await service.fetchServicesByType('pharmacy');
          break;
        case 'Yoga':
          raw = await service.fetchServicesByType('yoga');
          break;
        case 'Labs':
          raw = await service.fetchServicesByType('diagnostic');
          break;
        case 'Nurses':
          raw = await service.fetchServicesByType('nurse');
          break;
        case 'Physios':
          raw = await service.fetchServicesByType('physio');
          break;
        case 'Insurance':
          raw = await service.fetchServicesByType('insurance');
          break;
        default:
          raw = await service.fetchHospitals(city: city);
      }

      final kw = sub.filterKeyword.trim().toLowerCase();
      final filtered = kw.isEmpty
          ? raw
          : raw.where((item) {
              final hay = [
                DirectoryService.displayName(item),
                item['hospitalType'],
                item['category'],
                item['specialization'],
                item['department'],
                item['serviceType'],
                item['specialties'],
              ].where((e) => e != null).join(' ').toLowerCase();
              return hay.contains(kw);
            }).toList();

      if (!mounted) return;
      setState(() => _items = filtered.isNotEmpty ? filtered : (kw.isEmpty ? raw : const []));
    } catch (err) {
      if (!mounted) return;
      setState(() => _error = ApiClient.formatError(err));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedSubTitle ?? widget.title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_selectedSubTitle != null) {
              setState(() {
                _selectedSubTitle = null;
                _items = const [];
                _error = null;
              });
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: _selectedSubTitle == null ? _buildGrid() : _buildListings(),
    );
  }

  Widget _buildGrid() {
    final subs = _taxonomy[widget.categoryKey] ?? const [];
    final screenWidth = MediaQuery.sizeOf(context).width;
    final cols = screenWidth >= 600 ? 4 : (screenWidth < 340 ? 2 : 3);
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final boxHeight = textScale > 1.0 ? 96.0 * textScale : 96.0;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      children: [
        Text(
          'Select a ${widget.title} category to view matching providers',
          style: const TextStyle(fontSize: 13, color: HlpColors.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: subs.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            mainAxisExtent: boxHeight,
          ),
          itemBuilder: (context, idx) {
            final sub = subs[idx];
            return Material(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Color(0xFFCBD5E1), width: 1),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _loadSubcategory(sub),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: sub.color.withValues(alpha: 0.12),
                        ),
                        alignment: Alignment.center,
                        child: Icon(sub.icon, color: sub.color, size: 20),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        sub.title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildListings() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_error!, textAlign: TextAlign.center),
        ),
      );
    }
    if (_items.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No providers found in the database for this subcategory.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: _items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, idx) {
        final item = _items[idx];
        final name = DirectoryService.displayName(item);
        final address = DirectoryService.displayAddress(item);
        final phone = DirectoryService.displayPhone(item);
        final spec = (item['hospitalType'] ?? item['specialization'] ?? item['category'] ?? '').toString();
        final isVerified = item['verified'] == true;
        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ServiceDetailScreen(item: item, userLocation: widget.userLocation),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name.isNotEmpty ? name : widget.title,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: isVerified ? HlpColors.secondaryContainer : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          isVerified ? 'Verified' : 'Listed',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isVerified ? HlpColors.onSecondaryContainer : HlpColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (spec.isNotEmpty || address.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      [spec, address].where((s) => s.isNotEmpty).join(' · '),
                      style: const TextStyle(fontSize: 12.5, color: HlpColors.onSurfaceVariant),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (phone.isNotEmpty)
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => DirectoryService.launchCall(phone),
                            icon: const Icon(Icons.call_outlined, size: 17),
                            label: const Text('Call'),
                          ),
                        ),
                      if (phone.isNotEmpty) const SizedBox(width: 8),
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
    );
  }
}

class _SubCategoryItem {
  final String title;
  final String filterKeyword;
  final IconData icon;
  final Color color;

  const _SubCategoryItem(this.title, this.filterKeyword, this.icon, this.color);
}
