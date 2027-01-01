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
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String _selectedSlot = '10:00 AM';
  int _activeTab = 0;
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

  void _copyText(String value, String label) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copied'), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final name = DirectoryService.displayName(item);
    final isDoc = (item['doctorCode'] ?? '').toString().isNotEmpty;
    final category = (item['specialization'] ?? item['hospitalType'] ?? item['category'] ?? item['serviceType'] ?? 'Healthcare').toString();
    final address = DirectoryService.displayAddress(item);
    final fullAddress = (item['completeAddress'] ?? item['address'] ?? address).toString();
    final phone = DirectoryService.displayPhone(item);
    final verified = item['verified'] == true;
    final isVideo = (item['instantVideoCall'] ?? '').toString().toUpperCase() == 'Y';
    final timings = (item['opdTimings'] ?? item['availableTime'] ?? '09:00 AM - 08:00 PM').toString();
    final fee = item['consultationFee'] != null ? '₹${item['consultationFee']}' : '₹499';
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

    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: HlpColors.secondaryContainer,
                        child: Text(
                          initials.isEmpty ? 'HP' : initials,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: HlpColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    name,
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                                  ),
                                ),
                                if (verified)
                                  const Icon(Icons.verified, color: Color(0xFF1D9BF0), size: 20),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              category,
                              style: const TextStyle(
                                color: HlpColors.primary,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            if (isVideo) ...[
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFCCFBF1),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Text(
                                  'Available for Instant Video Call',
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF0F766E)),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (fullAddress.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on_outlined, size: 17, color: HlpColors.onSurfaceVariant),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            dist != null ? '$fullAddress (${dist.toStringAsFixed(1)} km away)' : fullAddress,
                            style: const TextStyle(fontSize: 13, color: HlpColors.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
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
                      if (phone.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        IconButton.outlined(
                          tooltip: 'WhatsApp',
                          onPressed: () => DirectoryService.launchWhatsApp(phone, name),
                          icon: const Icon(Icons.chat_outlined, size: 18),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(value: 0, label: Text('Overview')),
                      ButtonSegment(value: 1, label: Text('Facility')),
                      ButtonSegment(value: 2, label: Text('Directions')),
                      ButtonSegment(value: 3, label: Text('Verify')),
                    ],
                    selected: {_activeTab},
                    onSelectionChanged: (s) => setState(() => _activeTab = s.first),
                    showSelectedIcon: false,
                  ),
                  const SizedBox(height: 12),
                  _buildTabBody(isDoc, timings, fee, verified, dist, phone, fullAddress, item),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isVideo ? 'Book 15-min Instant Video / Consultation' : 'Book Consultation / Request Callback',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickDate,
                            icon: const Icon(Icons.calendar_today_outlined, size: 16),
                            label: Text(
                              '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildTabBody(
    bool isDoc,
    String timings,
    String fee,
    bool verified,
    double? dist,
    String phone,
    String fullAddress,
    Map<String, dynamic> item,
  ) {
    switch (_activeTab) {
      case 1:
        if (isDoc) {
          return Text(
            'Qualification: ${item['qualification'] ?? 'MBBS / Specialist'}\n'
            'Department: ${item['department'] ?? 'Clinical OPD'}\n'
            'Experience: ${item['experienceYears'] ?? '-'} years\n'
            'Hospital: ${item['hospitalName'] ?? '-'}\n'
            'Consultation Fee: $fee',
            style: const TextStyle(fontSize: 13, height: 1.5),
          );
        }
        return Text(
          'Total Beds: ${item['totalBedCapacity'] ?? '-'}\n'
          'ICU Beds: ${item['icuBeds'] ?? '-'}\n'
          '24x7 Emergency: ${item['isEmergencyAvailable'] == true ? 'Available' : 'Day OPD'}\n'
          'Consultation Fee: $fee',
          style: const TextStyle(fontSize: 13, height: 1.5),
        );
      case 2:
        final walkMin = dist != null ? (dist * 12).round().clamp(2, 180) : null;
        final bikeMin = dist != null ? (dist * 3).round().clamp(2, 120) : null;
        final carMin = dist != null ? (dist * 2.5).round().clamp(2, 120) : null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (dist != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Distance: ${dist.toStringAsFixed(1)} km · Walk ~$walkMin min · Bike ~$bikeMin min · Car ~$carMin min',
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
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => DirectoryService.launchDirections(item),
                icon: const Icon(Icons.map_outlined, size: 17),
                label: const Text('Open in Google Maps'),
              ),
            ),
          ],
        );
      case 3:
        return Text(
          verified
              ? 'Verified by HolistoPulse Administrative Review.'
              : 'Pending administrative verification review.',
          style: const TextStyle(fontSize: 13, height: 1.5),
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Timings: $timings\n'
              'Consultation Fee: $fee\n'
              'Available Days: ${item['availableDays'] ?? 'Mon - Sat'}\n'
              'Location: ${DirectoryService.displayAddress(item)}',
              style: const TextStyle(fontSize: 13, height: 1.5),
            ),
            if (phone.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Direct Phone: $phone',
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
              ),
          ],
        );
    }
  }
}
