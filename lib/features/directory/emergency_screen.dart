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
                          final name = (item['name'] ?? 'Emergency Service').toString();
                          final area = (item['area'] ?? item['city'] ?? '').toString();
                          final phone = (item['phone'] ?? item['contactNumber'] ?? '').toString();
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: HlpColors.secondaryContainer,
                                child: const Icon(Icons.emergency_outlined, color: HlpColors.primary),
                              ),
                              title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
                              subtitle: Text('$area${phone.isNotEmpty ? ' • $phone' : ''}'),
                              trailing: const Icon(Icons.chevron_right),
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
