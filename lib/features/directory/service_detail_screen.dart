import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/location/location_service.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/hlp_theme.dart';
import 'directory_service.dart';

class ServiceDetailScreen extends StatefulWidget {
  final Map<String, dynamic> item;
  final DetectedLocation? userLocation;

  const ServiceDetailScreen({
    super.key,
    required this.item,
    this.userLocation,
  });

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bookingSectionKey = GlobalKey();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String _selectedSlot = '10:00 AM';
  bool _submitting = false;

  static const _slots = [
    '09:00 AM',
    '10:00 AM',
    '11:30 AM',
    '04:00 PM',
    '05:30 PM',
    '07:00 PM',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _copyText(String value, String label) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copied'), duration: const Duration(seconds: 2)),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _bookConsultation() async {
    if (!_formKey.currentState!.validate() || _submitting) return;
    setState(() => _submitting = true);

    final isDoc = (widget.item['doctorCode'] ?? '').toString().isNotEmpty;
    final name = DirectoryService.displayName(widget.item);
    final dateIso =
        '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';

    try {
      final res = await DirectoryService().submitConsultationBooking({
        if (isDoc) 'doctorCode': widget.item['doctorCode'],
        if (isDoc) 'doctorName': name,
        if (!isDoc) 'hospitalCode': widget.item['hospitalCode'],
        'hospitalName': (widget.item['hospitalName'] ?? widget.item['officialHospitalName'] ?? name).toString(),
        'specialty': (widget.item['specialization'] ?? widget.item['hospitalType'] ?? widget.item['category'] ?? 'General').toString(),
        'patientName': _nameCtrl.text.trim(),
        'mobileNumber': _phoneCtrl.text.trim(),
        'preferredDate': dateIso,
        'preferredTimeSlot': _selectedSlot,
        'notes': _notesCtrl.text.trim().isEmpty
            ? 'Consultation request from HolistoPulse Mobile'
            : _notesCtrl.text.trim(),
      });
      if (!mounted) return;
      final ref = (res['bookingRef'] ?? '').toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ref.isNotEmpty ? 'Booked! Reference: $ref' : 'Consultation request submitted!'),
          backgroundColor: HlpColors.primary,
        ),
      );
      _notesCtrl.clear();
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ApiClient.formatError(err)),
          backgroundColor: HlpColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _scrollToBooking() {
    final ctx = _bookingSectionKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    }
  }

  List<String> _parseTags(dynamic raw) {
    if (raw == null) return const [];
    if (raw is List) {
      return raw.map((e) => e.toString().trim()).where((s) => s.isNotEmpty).toList();
    }
    final txt = raw.toString().trim();
    if (txt.isEmpty || txt == '[]') return const [];
    final cleaned = txt.replaceAll('[', '').replaceAll(']', '').replaceAll('"', '');
    return cleaned.split(',').map((e) => e.trim()).where((s) => s.isNotEmpty).toList();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final name = DirectoryService.displayName(item);
    final isDoc = (item['doctorCode'] ?? '').toString().isNotEmpty;
    final headline = isDoc
        ? [item['specialization'], item['qualification']].where((e) => e != null && e.toString().trim().isNotEmpty).join(' · ')
        : (item['hospitalType'] ?? item['category'] ?? item['serviceType'] ?? 'Healthcare Facility').toString();
    final address = DirectoryService.displayAddress(item);
    final fullAddress = (item['completeAddress'] ?? item['address'] ?? address).toString();
    final phone = DirectoryService.displayPhone(item);
    final verified = item['verified'] == true;
    final isVideo = (item['instantVideoCall'] ?? '').toString().toUpperCase() == 'Y';
    final timings = (item['opdTimings'] ?? item['availableTime'] ?? '09:00 AM - 08:00 PM').toString();
    final fee = item['consultationFee'] != null ? '₹${item['consultationFee']}' : '₹499';
    final code = (item['doctorCode'] ?? item['hospitalCode'] ?? '').toString();
    final dist = DirectoryService.distanceKm(
      item,
      widget.userLocation?.latitude,
      widget.userLocation?.longitude,
    );
    final initials = name
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();
    final tags = _parseTags(item['specialties']);
    final walkMin = dist != null ? (dist * 12).round().clamp(2, 180) : null;
    final bikeMin = dist != null ? (dist * 3).round().clamp(2, 120) : null;
    final carMin = dist != null ? (dist * 2.5).round().clamp(2, 120) : null;

    return Scaffold(
      appBar: AppBar(title: Text(isDoc ? 'Doctor Profile' : 'Provider Profile')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // LinkedIn-style Cover Banner + Overlapping Circular Avatar
          Card(
            margin: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 96,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF003352), Color(0xFF02689F), Color(0xFF0D9488)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      alignment: Alignment.topRight,
                      padding: const EdgeInsets.all(12),
                      child: code.isNotEmpty
                          ? Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                code,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontFamily: 'monospace',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            )
                          : null,
                    ),
                    Positioned(
                      left: 16,
                      bottom: -36,
                      child: Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: HlpColors.secondaryContainer,
                          border: Border.all(color: Colors.white, width: 3.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.10),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: isDoc
                            ? Text(
                                initials.isEmpty ? 'DR' : initials,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: HlpColors.primary,
                                ),
                              )
                            : const Icon(Icons.local_hospital_rounded, size: 32, color: HlpColors.primary),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 44, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                            ),
                          ),
                          if (verified)
                            const Padding(
                              padding: EdgeInsets.only(left: 6),
                              child: Icon(Icons.verified, color: Color(0xFF1D9BF0), size: 22),
                            ),
                        ],
                      ),
                      if (headline.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          headline,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: HlpColors.onSurface,
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        [
                          if (address.isNotEmpty) address,
                          if (dist != null) '${dist.toStringAsFixed(1)} km away',
                          if (isDoc && item['experienceYears'] != null) '${item['experienceYears']} yrs exp',
                        ].join(' · '),
                        style: const TextStyle(fontSize: 12.5, color: HlpColors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _badge(
                            verified ? 'Verified Profile' : 'Listed Provider',
                            verified ? const Color(0xFFE0F2FE) : const Color(0xFFF1F5F9),
                            verified ? const Color(0xFF0369A1) : HlpColors.onSurfaceVariant,
                          ),
                          if (isVideo)
                            _badge(
                              'Available for Instant Video Call',
                              const Color(0xFFCCFBF1),
                              const Color(0xFF0F766E),
                            ),
                          _badge('Fee: $fee', const Color(0xFFF4F8FC), HlpColors.primary),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _scrollToBooking,
                              icon: Icon(isVideo ? Icons.videocam_outlined : Icons.calendar_today_outlined, size: 17),
                              label: Text(isVideo ? 'Book Video' : 'Book Slot'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (phone.isNotEmpty)
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => DirectoryService.launchCall(phone),
                                icon: const Icon(Icons.call_outlined, size: 17),
                                label: const Text('Call'),
                              ),
                            ),
                          if (phone.isNotEmpty) const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: () => DirectoryService.launchDirections(item),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(48, 48),
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                            ),
                            child: const Icon(Icons.directions_outlined, size: 20),
                          ),
                          if (phone.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            OutlinedButton(
                              onPressed: () => DirectoryService.launchWhatsApp(phone, name),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(48, 48),
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                              ),
                              child: const Icon(Icons.chat_outlined, size: 19),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // LinkedIn-style About / Overview Card
          _sectionCard(
            title: 'About',
            icon: Icons.info_outline,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isDoc
                      ? '$name practices ${item['department'] ?? 'clinical medicine'}'
                          '${item['hospitalName'] != null ? ' at ${item['hospitalName']}' : ''}. '
                          'Consultation timings: $timings (${item['availableDays'] ?? 'Mon - Sat'}).'
                      : '$name is a ${item['hospitalType'] ?? 'healthcare facility'} located in ${address.isNotEmpty ? address : 'your area'}. '
                          'OPD Timings: $timings.',
                  style: const TextStyle(fontSize: 13.5, height: 1.45),
                ),
                if (phone.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Direct Contact: $phone',
                          style: const TextStyle(fontSize: 13, fontFamily: 'monospace'),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _copyText(phone, 'Phone number'),
                        icon: const Icon(Icons.copy, size: 15),
                        label: const Text('Copy'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // LinkedIn-style Experience / Facility & Specialties Card
          _sectionCard(
            title: isDoc ? 'Experience & Credentials' : 'Facility & Specialties',
            icon: isDoc ? Icons.workspace_premium_outlined : Icons.apartment_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isDoc) ...[
                  _infoRow('Hospital / Clinic', (item['hospitalName'] ?? '-').toString()),
                  _infoRow('Department', (item['department'] ?? '-').toString()),
                  _infoRow('Qualification', (item['qualification'] ?? 'MBBS / Specialist').toString()),
                  _infoRow('Experience', '${item['experienceYears'] ?? '-'} years'),
                  _infoRow('Available', '${item['availableDays'] ?? 'Mon - Sat'} · $timings'),
                ] else ...[
                  _infoRow('Total Beds', '${item['totalBedCapacity'] ?? '-'}'),
                  _infoRow('ICU Beds', '${item['icuBeds'] ?? '-'}'),
                  _infoRow('Emergency Care', item['isEmergencyAvailable'] == true ? '24x7 Active' : 'Day OPD'),
                  _infoRow('OPD Timings', timings),
                ],
                if (tags.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: tags
                        .take(10)
                        .map((t) => _badge(t, const Color(0xFFEBF3FA), HlpColors.primary))
                        .toList(),
                  ),
                ],
              ],
            ),
          ),

          // Location & Directions Card
          _sectionCard(
            title: 'Location & Directions',
            icon: Icons.location_on_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (dist != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      '${dist.toStringAsFixed(1)} km · Walk ~$walkMin min · Bike ~$bikeMin min · Car ~$carMin min',
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: HlpColors.primary),
                    ),
                  ),
                if (fullAddress.isNotEmpty)
                  Row(
                    children: [
                      Expanded(child: Text(fullAddress, style: const TextStyle(fontSize: 13))),
                      TextButton.icon(
                        onPressed: () => _copyText(fullAddress, 'Address'),
                        icon: const Icon(Icons.copy, size: 15),
                        label: const Text('Copy'),
                      ),
                    ],
                  ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => DirectoryService.launchDirections(item),
                    icon: const Icon(Icons.map_outlined, size: 17),
                    label: const Text('Open in Google Maps'),
                  ),
                ),
              ],
            ),
          ),

          // Booking Form Card
          Container(
            key: _bookingSectionKey,
            child: _sectionCard(
              title: isVideo ? 'Book 15-min Instant Video Consultation' : 'Book Consultation / Request Callback',
              icon: Icons.event_available_outlined,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today_outlined, size: 16),
                      label: Text('${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}'),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _slots.map((slot) {
                        final sel = _selectedSlot == slot;
                        return ChoiceChip(
                          label: Text(slot, style: const TextStyle(fontSize: 12)),
                          selected: sel,
                          selectedColor: HlpColors.primary,
                          labelStyle: TextStyle(color: sel ? Colors.white : HlpColors.onSurface),
                          onSelected: (_) => setState(() => _selectedSlot = slot),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(labelText: 'Patient / Your Name *'),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter your name' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      decoration: const InputDecoration(
                        labelText: '10-digit Mobile Number *',
                        counterText: '',
                      ),
                      validator: (v) {
                        final d = (v ?? '').replaceAll(RegExp(r'\D'), '');
                        if (!RegExp(r'^[6-9]\d{9}$').hasMatch(d)) {
                          return 'Enter valid 10-digit mobile (starts with 6-9)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _notesCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(labelText: 'Symptoms or Notes (Optional)'),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: _submitting ? null : _bookConsultation,
                      child: _submitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('Confirm Booking / Callback'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: HlpColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const Divider(height: 18),
            child,
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12.5, color: HlpColors.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
