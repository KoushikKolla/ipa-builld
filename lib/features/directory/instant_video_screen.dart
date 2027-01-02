import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/hlp_theme.dart';
import 'directory_service.dart';
import 'service_detail_screen.dart';

class InstantVideoScreen extends StatefulWidget {
  const InstantVideoScreen({super.key});

  @override
  State<InstantVideoScreen> createState() => _InstantVideoScreenState();
}

class _InstantVideoScreenState extends State<InstantVideoScreen> {
  static const _subcategories = [
    _VideoSubItem('Instant Consult', '', Icons.videocam_outlined, Color(0xFF0F766E)),
    _VideoSubItem('General Physicians', 'General', Icons.medical_services_outlined, Color(0xFF0369A1)),
    _VideoSubItem('Cardiologists', 'Cardiolog', Icons.favorite_outline, Color(0xFFBE123C)),
    _VideoSubItem('Diabetologists', 'Diabet', Icons.bloodtype_outlined, Color(0xFF1D4ED8)),
    _VideoSubItem('Dermatologists', 'Dermat', Icons.auto_awesome_outlined, Color(0xFFDB2777)),
    _VideoSubItem('ENT Specialists', 'ENT', Icons.hearing_outlined, Color(0xFF0F766E)),
    _VideoSubItem('Pediatricians', 'Pediatric', Icons.child_care_outlined, Color(0xFFD97706)),
    _VideoSubItem('Gynecologists', 'Gynec', Icons.pregnant_woman_outlined, Color(0xFF9333EA)),
    _VideoSubItem('Mental Health & Counseling', 'Psych', Icons.psychology_outlined, Color(0xFFBE185D)),
  ];

  String? _selectedTitle;
  bool _loading = false;
  String? _error;
  List<Map<String, dynamic>> _doctors = const [];

  Future<void> _loadDoctors(_VideoSubItem sub) async {
    setState(() {
      _selectedTitle = sub.title;
      _loading = true;
      _error = null;
    });
    try {
      final list = await DirectoryService().fetchDoctors(
        specialty: sub.specialtyQuery.isEmpty ? null : sub.specialtyQuery,
        instantVideoOnly: true,
      );
      if (!mounted) return;
      setState(() => _doctors = list);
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
        title: Text(_selectedTitle ?? 'Instant Video Call'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_selectedTitle != null) {
              setState(() {
                _selectedTitle = null;
                _doctors = const [];
                _error = null;
              });
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: _selectedTitle == null ? _buildSubcategories() : _buildDoctorsList(),
    );
  }

  Widget _buildSubcategories() {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final cols = screenWidth >= 600 ? 4 : (screenWidth < 340 ? 2 : 3);
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final boxHeight = textScale > 1.0 ? 96.0 * textScale : 96.0;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      children: [
        const Text(
          'Select a Doctor specialty for Instant Video Call by HolistoPulse',
          style: TextStyle(fontSize: 13, color: HlpColors.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _subcategories.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            mainAxisExtent: boxHeight,
          ),
          itemBuilder: (context, idx) {
            final sub = _subcategories[idx];
            return Material(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Color(0xFFCBD5E1), width: 1),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _loadDoctors(sub),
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

  Widget _buildDoctorsList() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_error!, textAlign: TextAlign.center),
        ),
      );
    }
    if (_doctors.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No verified doctors are currently enabled for Instant Video Call in this specialty.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _doctors.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, idx) {
        final doc = _doctors[idx];
        final name = DirectoryService.displayName(doc);
        final spec = (doc['specialization'] ?? doc['department'] ?? 'Specialist').toString();
        final hosp = (doc['hospitalName'] ?? '').toString();
        final fee = doc['consultationFee'] != null ? '₹${doc['consultationFee']}' : '';
        final phone = DirectoryService.displayPhone(doc);
        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => ServiceDetailScreen(item: doc)),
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
                          name,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFCCFBF1),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'Instant Video',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF0F766E)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    [spec, hosp, fee].where((s) => s.isNotEmpty).join(' · '),
                    style: const TextStyle(fontSize: 12.5, color: HlpColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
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
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => ServiceDetailScreen(item: doc)),
                          ),
                          icon: const Icon(Icons.videocam_outlined, size: 17),
                          label: const Text('Book Video'),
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

class _VideoSubItem {
  final String title;
  final String specialtyQuery;
  final IconData icon;
  final Color color;

  const _VideoSubItem(this.title, this.specialtyQuery, this.icon, this.color);
}
