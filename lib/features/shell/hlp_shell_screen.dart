import 'package:flutter/material.dart';

import '../../core/location/location_service.dart';
import '../../core/theme/hlp_theme.dart';
import '../auth/public_auth_screen.dart';
import '../auth/public_auth_service.dart';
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
    } finally {
      if (mounted) setState(() => _detectingLocation = false);
    }
  }

  Future<void> _openAuth() async {
    final user = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(builder: (_) => const PublicAuthScreen()),
    );
    if (mounted && user != null) {
      setState(() => _currentUser = user);
    }
  }

  Future<void> _logout() async {
    await PublicAuthService().logout();
    if (mounted) setState(() => _currentUser = null);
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

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.asset(
                'assets/images/holistopulse_logo.jpg',
                width: 30,
                height: 30,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'HolistoPulse',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          ActionChip(
            avatar: _detectingLocation
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location, size: 15, color: HlpColors.primary),
            label: Text(
              _userLocation?.city.isNotEmpty == true
                  ? _userLocation!.city
                  : (_userLocation?.displayLabel ?? 'Detect'),
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11),
            ),
            backgroundColor: HlpColors.surfaceLow,
            onPressed: _detectLocation,
          ),
          const SizedBox(width: 6),
          if (userName == null)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: ActionChip(
                avatar: const Icon(Icons.person_outline, size: 15, color: HlpColors.primary),
                label: const Text('Sign In', style: TextStyle(fontSize: 11)),
                backgroundColor: HlpColors.secondaryContainer,
                onPressed: _openAuth,
              ),
            )
          else
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'logout') _logout();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'logout', child: Text('Sign Out')),
              ],
              child: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Chip(
                  avatar: const Icon(Icons.person, size: 15, color: HlpColors.primary),
                  label: Text(userName, style: const TextStyle(fontSize: 11)),
                  backgroundColor: HlpColors.secondaryContainer,
                ),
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
    );
  }
}
