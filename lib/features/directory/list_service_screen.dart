import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/hlp_theme.dart';
import 'directory_service.dart';

class ListServiceScreen extends StatefulWidget {
  const ListServiceScreen({super.key});

  @override
  State<ListServiceScreen> createState() => _ListServiceScreenState();
}

class _ListServiceScreenState extends State<ListServiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bizNameCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _cityCtrl = TextEditingController(text: 'Bengaluru');

  String _category = 'Clinics & Doctors';
  bool _includeDigitalMarketing = false;
  bool _acceptedTerms = true;
  bool _submitting = false;

  @override
  void dispose() {
    _bizNameCtrl.dispose();
    _mobileCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _submitting) return;
    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept the partner onboarding terms.'),
          backgroundColor: HlpColors.error,
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      await DirectoryService().submitLeadOrListing({
        'businessName': _bizNameCtrl.text.trim(),
        'category': _category,
        'city': _cityCtrl.text.trim(),
        'mobile': _mobileCtrl.text.trim(),
        'digitalMarketingRequested': _includeDigitalMarketing,
        'source': 'hlp-mobile',
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Service listing request submitted to HolistoPulse!'),
          backgroundColor: HlpColors.primary,
        ),
      );
      _bizNameCtrl.clear();
      _mobileCtrl.clear();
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

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'List your service',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        const Text(
          'Add your clinic, pharmacy, lab, or home care service so nearby families can reach you directly.',
          style: TextStyle(fontSize: 13, color: HlpColors.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _bizNameCtrl,
                    decoration: const InputDecoration(labelText: 'Clinic / Business Name *'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _category,
                    decoration: const InputDecoration(labelText: 'Service Category'),
                    items: const [
                      'Clinics & Doctors',
                      'Hospitals',
                      'Pharmacies',
                      'Labs & Diagnostics',
                      'Yoga & Wellness',
                      'Home Technicians',
                      '24x7 Ambulance',
                    ]
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => _category = v ?? 'Clinics & Doctors'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _cityCtrl,
                    decoration: const InputDecoration(labelText: 'City / Block *'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _mobileCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: '10-Digit Mobile Number *'),
                    validator: (v) => (v == null || v.trim().length < 10) ? 'Valid 10-digit mobile required' : null,
                  ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _includeDigitalMarketing,
                    onChanged: (v) => setState(() => _includeDigitalMarketing = v ?? false),
                    title: const Text(
                      'Include Digital Marketing & Growth Consultation',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _acceptedTerms,
                    onChanged: (v) => setState(() => _acceptedTerms = v ?? false),
                    title: const Text(
                      'I accept partner onboarding terms',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _submitting ? null : _submit,
                    child: _submitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Publish Service'),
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
