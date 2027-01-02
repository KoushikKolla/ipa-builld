import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/location/location_service.dart';
import '../../core/theme/hlp_theme.dart';
import '../auth/public_auth_screen.dart';
import '../auth/public_auth_service.dart';
import '../directory/emergency_screen.dart';
import '../directory/home_screen.dart';
import '../directory/list_service_screen.dart';
import '../directory/nearby_screen.dart';

class HlpShellScreen extends StatefulWidget {
  const HlpShellScreen({super.key});

  @override
  State<HlpShellScreen> createState() => _HlpShellScreenState();
}

class _HlpShellScreenState extends State<HlpShellScreen> {
  int _selectedIndex = 0;
  String _nearbyCategory = 'All Services';
  DetectedLocation? _userLocation;
  bool _detectingLocation = false;
  Map<String, dynamic>? _currentUser;

  static const _quickCities = <String, List<double>>{
    'All Locations': [17.3850, 78.4867],
    'Hyderabad': [17.3850, 78.4867],
    'Bengaluru': [12.9716, 77.5946],
    'Chennai': [13.0827, 80.2707],
    'Mumbai': [19.0760, 72.8777],
    'Delhi': [28.6139, 77.2090],
    'Pune': [18.5204, 73.8567],
  };

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  Future<void> _loadSession() async {
    final u = await PublicAuthService().getCurrentUser();
    if (mounted && u != null) {
      setState(() => _currentUser = u);
    }
  }

  Future<void> _detectLocation() async {
    if (_detectingLocation) return;
    setState(() => _detectingLocation = true);
    try {
      final loc = await LocationService.detectCurrentLocation();
      if (!mounted) return;
      setState(() => _userLocation = loc);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Location detected: ${loc.displayLabel}'),
          backgroundColor: HlpColors.primary,
        ),
      );
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err.toString().replaceFirst('Exception: ', '')),
          backgroundColor: HlpColors.error,
        ),
      );
      _showLocationSheet();
    } finally {
      if (mounted) setState(() => _detectingLocation = false);
    }
  }

  void _showLocationSheet() {
    final manualCtrl = TextEditingController(text: _userLocation?.city ?? '');
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Select Location',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      _detectLocation();
                    },
                    icon: const Icon(Icons.my_location, size: 18),
                    label: const Text('Detect My GPS Location'),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: manualCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          hintText: 'Enter city manually (e.g. Bengaluru)',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        onPressed: () {
                          final city = manualCtrl.text.trim();
                          setState(() {
                            _userLocation = city.isEmpty
                                ? null
                                : DetectedLocation(
                                    latitude: 17.3850,
                                    longitude: 78.4867,
                                    city: city,
                                    displayLabel: city,
                                  );
                          });
                          Navigator.of(ctx).pop();
                        },
                        child: const Text('Apply'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _quickCities.entries.map((e) {
                    final isAll = e.key == 'All Locations';
                    return ActionChip(
                      label: Text(e.key),
                      onPressed: () {
                        setState(() {
                          _userLocation = isAll
                              ? null
                              : DetectedLocation(
                                  latitude: e.value[0],
                                  longitude: e.value[1],
                                  city: e.key,
                                  displayLabel: e.key,
                                );
                        });
                        Navigator.of(ctx).pop();
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openAuth({bool resetOnly = false}) async {
    final mob = (_currentUser?['mobileNumber'] ?? '').toString();
    final user = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
        builder: (_) => PublicAuthScreen(
          openResetDirectly: resetOnly,
          initialMobile: mob.isNotEmpty ? mob : null,
        ),
      ),
    );
    if (user != null && mounted) {
      setState(() => _currentUser = user);
    }
  }

  Future<bool> _confirmExitApp() async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Exit HolistoPulse?'),
        content: const Text('Do you want to close the HolistoPulse app?'),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: const Text('Stay'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: const Text('Exit'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    return shouldExit == true;
  }

  Future<void> _logout() async {
    await PublicAuthService().logout();
    if (!mounted) return;
    setState(() => _currentUser = null);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Signed out of HolistoPulse')),
    );
  }

  Widget _buildDrawer(String? userName) {
    final locSubtitle = _userLocation != null
        ? '${_userLocation!.city.isNotEmpty ? _userLocation!.city : _userLocation!.displayLabel} · Detect GPS'
        : 'All Locations · Detect GPS';

    return Drawer(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              16,
              MediaQuery.of(context).padding.top + 16,
              12,
              16,
            ),
            color: const Color(0xFF00426B),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFBAE6FD), width: 1.5),
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/holistopulse_logo.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'HolistoPulse',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Healthcare & Home Services',
                        style: TextStyle(color: Color(0xFFBAE6FD), fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline, color: HlpColors.primary),
                  title: Text(
                    userName ?? 'Sign in',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    userName != null ? 'Signed in · Tap to sign out' : 'Save clinics & manage listings',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).pop();
                    if (userName != null) {
                      _logout();
                    } else {
                      _openAuth();
                    }
                  },
                ),
                if (userName != null) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.lock_reset_outlined, color: HlpColors.primary),
                    title: const Text('Change Password', style: TextStyle(fontWeight: FontWeight.w600)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).pop();
                      _openAuth(resetOnly: true);
                    },
                  ),
                ],
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.my_location, color: HlpColors.primary),
                  title: const Text('Select Location', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    locSubtitle,
                    style: const TextStyle(fontSize: 12, color: HlpColors.primary),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).pop();
                    _showLocationSheet();
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.grid_view_outlined, color: HlpColors.primary),
                  title: const Text('Provider Dashboard', style: TextStyle(fontWeight: FontWeight.w600)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).pop();
                    setState(() => _selectedIndex = 2);
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.emergency, color: Color(0xFFDC2626)),
                  title: const Text('24x7 Emergency (108)', style: TextStyle(fontWeight: FontWeight.w600)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const EmergencyScreen()),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.notifications_none, color: HlpColors.onSurfaceVariant),
                  title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.w600)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('No new notifications right now.')),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.system_update_outlined, color: HlpColors.primary),
                  title: const Text('Download Latest APK', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Get newest build directly on phone', style: TextStyle(fontSize: 11.5)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).pop();
                    launchUrl(
                      Uri.parse('https://dev.pulsesquare.tech/downloads/HolistoPulse.apk'),
                      mode: LaunchMode.externalApplication,
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.share_outlined, color: HlpColors.onSurfaceVariant),
                  title: const Text('Share & rate', style: TextStyle(fontWeight: FontWeight.w600)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).pop();
                    Clipboard.setData(const ClipboardData(text: 'https://dev.pulsesquare.tech'));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('HolistoPulse link copied to share!')),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.help_outline, color: HlpColors.onSurfaceVariant),
                  title: const Text('Help & Support', style: TextStyle(fontWeight: FontWeight.w600)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).pop();
                    showDialog<void>(
                      context: context,
                      builder: (dCtx) => AlertDialog(
                        title: const Text('Help & Support'),
                        content: const Text(
                          'For assistance with bookings, clinics, or provider listings, write to no-reply@holistopulse.com or visit dev.pulsesquare.tech.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(dCtx).pop(),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          const Padding(
            padding: EdgeInsets.all(14),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'HolistoPulse APK v1.0.0\ndev.pulsesquare.tech',
                style: TextStyle(
                  fontSize: 11.5,
                  fontFamily: 'monospace',
                  color: HlpColors.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        userLocation: _userLocation,
        onCategorySelected: (cat) {
          setState(() {
            _nearbyCategory = cat;
            _selectedIndex = 1;
          });
        },
        onListServiceTap: () => setState(() => _selectedIndex = 2),
      ),
      NearbyScreen(
        key: ValueKey('$_nearbyCategory-${_userLocation?.city ?? ''}'),
        initialCategory: _nearbyCategory,
        userLocation: _userLocation,
      ),
      const ListServiceScreen(),
    ];

    final userName = _currentUser != null
        ? (_currentUser!['fullName'] ?? _currentUser!['mobileNumber'] ?? 'Account').toString()
        : null;

    final locChipLabel = _userLocation != null
        ? (_userLocation!.city.isNotEmpty ? _userLocation!.city : _userLocation!.displayLabel)
        : 'Detect Location';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (_selectedIndex != 0) {
          setState(() => _selectedIndex = 0);
          return;
        }
        final exit = await _confirmExitApp();
        if (exit) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        drawer: _buildDrawer(userName),
        appBar: AppBar(
          titleSpacing: 4,
          title: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFCBD5E1), width: 1),
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/holistopulse_logo.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Flexible(
                child: Text(
                  'HolistoPulse',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: ActionChip(
                shape: const StadiumBorder(
                  side: BorderSide(color: Color(0xFFCBD5E1)),
                ),
                avatar: _detectingLocation
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.location_on_outlined, size: 16, color: Color(0xFF02689F)),
                label: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 130),
                  child: Text(
                    locChipLabel,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
                backgroundColor: const Color(0xFFF1F5F9),
                onPressed: _detectLocation,
              ),
            ),
          ],
        ),
        body: pages[_selectedIndex],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (i) => setState(() => _selectedIndex = i),
          backgroundColor: HlpColors.surface,
          indicatorColor: HlpColors.secondaryContainer,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore),
              label: 'Nearby',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_circle_outline),
              selectedIcon: Icon(Icons.add_circle),
              label: 'List Service',
            ),
          ],
        ),
      ),
    );
  }
}
