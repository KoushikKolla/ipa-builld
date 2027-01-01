import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/hlp_theme.dart';
import 'directory_service.dart';
import 'service_detail_screen.dart';

class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key});

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> {
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        DirectoryService().fetchServicesByType('ambulance').catchError((_) => <Map<String, dynamic>>[]),
        DirectoryService().fetchHospitals().catchError((_) => <Map<String, dynamic>>[]),
      ]);
      if (!mounted) return;
      final merged = [...results[0], ...results[1]];
      setState(() => _items = merged);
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
        title: const Text('24x7 Emergency & Ambulance'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _items.isEmpty
                  ? const Center(
                      child: Text('No emergency or ambulance listings returned from VPS.'),
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _items.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = _items[index];
                          final name = DirectoryService.displayName(item);
                          final area = DirectoryService.displayAddress(item);
                          final phone = DirectoryService.displayPhone(item);
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFFFEE2E2),
                                child: const Icon(Icons.emergency_outlined, color: Color(0xFFDC2626)),
                              ),
                              title: Text(
                                name.isNotEmpty ? name : '24x7 Hospital',
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(
                                [area, phone].where((s) => s.isNotEmpty).join(' • '),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (phone.isNotEmpty)
                                    IconButton(
                                      tooltip: 'Call',
                                      icon: const Icon(Icons.call_outlined, color: HlpColors.primary),
                                      onPressed: () => DirectoryService.launchCall(phone),
                                    ),
                                  IconButton(
                                    tooltip: 'Directions',
                                    icon: const Icon(Icons.directions_outlined, color: HlpColors.primary),
                                    onPressed: () => DirectoryService.launchDirections(item),
                                  ),
                                ],
                              ),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => ServiceDetailScreen(item: item)),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
