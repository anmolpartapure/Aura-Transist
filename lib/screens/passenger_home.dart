import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../models/trip_model.dart';
import '../providers/auth_provider.dart';
import '../providers/trip_provider.dart';
import '../services/location_service.dart';

class PassengerHome extends StatefulWidget {
  const PassengerHome({super.key});

  @override
  State<PassengerHome> createState() => _PassengerHomeState();
}

class _PassengerHomeState extends State<PassengerHome> {
  int _selectedIndex = 0;
  Position? _passengerPosition;
  bool _isLoadingLocation = true;
  String? _locationError;

  // Premium Cyber-Luxe Color Palette
  final Color _bgDark = const Color(0xFF070B14);
  final Color _surfaceColor = const Color(0xFF151924);
  final Color _accentCyan = const Color(0xFF00F0FF);
  final Color _textSecondary = const Color(0xFF8B93A5);

  Future<void> _handleLogout() async {
    await context.read<AuthProvider>().signOut();
    if (!mounted) {
      return;
    }

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppConstants.loginRoute,
      (route) => false,
    );
  }

  @override
  void initState() {
    super.initState();
    _loadPassengerLocation();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDark,
      body: _buildBody(context),
      bottomNavigationBar: Theme(
        data: ThemeData(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: BottomNavigationBar(
          backgroundColor: _bgDark,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: _accentCyan,
          unselectedItemColor: _textSecondary,
          showSelectedLabels: true,
          showUnselectedLabels: false,
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: "Home"),
            BottomNavigationBarItem(icon: Icon(Icons.confirmation_number_outlined), label: "Tickets"),
            BottomNavigationBarItem(icon: Icon(Icons.map_outlined), label: "Routes"),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: "Profile"),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    switch (_selectedIndex) {
      case 1:
        return _buildTicketsPage();
      case 2:
        return _buildRoutesPage();
      case 3:
        return _buildProfilePage(context);
      default:
        return _buildHomePage(context);
    }
  }

  Widget _buildHomePage(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _greetingText(),
                      style: TextStyle(
                        color: _textSecondary,
                        fontSize: 14,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "Passenger.",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.exit_to_app, color: Colors.white),
                      tooltip: 'Log out',
                      onPressed: _handleLogout,
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, AppConstants.profileRoute);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _surfaceColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _accentCyan.withAlpha(77), width: 1),
                        ),
                        child: Icon(
                          Icons.person_outline,
                          color: _accentCyan,
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 32),
            TextField(
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Where to?",
                hintStyle: TextStyle(color: _textSecondary),
                prefixIcon: Icon(Icons.search, color: _textSecondary),
                suffixIcon: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _accentCyan.withAlpha(25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.tune, color: _accentCyan, size: 20),
                ),
                filled: true,
                fillColor: _surfaceColor,
                contentPadding: const EdgeInsets.symmetric(vertical: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: _accentCyan, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Nearby Transit",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, AppConstants.liveTrackingRoute);
                  },
                  child: Text(
                    "View Map",
                    style: TextStyle(
                      color: _accentCyan,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildNearbyBusSection(context),
            const SizedBox(height: 32),
            const Text(
              "Recent Routes",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildRouteCard("Downtown Express", "12 mins away", Icons.directions_bus),
            const SizedBox(height: 12),
            _buildRouteCard("Tech Park Loop", "25 mins away", Icons.directions_transit),
            const SizedBox(height: 12),
            _buildRouteCard("City Center Station", "Arriving now", Icons.subway_outlined),
          ],
        ),
      ),
    );
  }

  void _showFeatureMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _greetingText() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return 'Good Morning,';
    } else if (hour >= 12 && hour < 17) {
      return 'Good Afternoon,';
    } else {
      return 'Good Evening,';
    }
  }

  Future<void> _loadPassengerLocation() async {
    setState(() {
      _isLoadingLocation = true;
      _locationError = null;
    });

    final permission = await LocationService.instance.requestPermission();
    if (!mounted) return;

    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      setState(() {
        _locationError = 'Location permission required to show nearby buses.';
        _isLoadingLocation = false;
      });
      return;
    }

    final position = await LocationService.instance.getCurrentPosition();
    if (!mounted) return;

    setState(() {
      _passengerPosition = position;
      _isLoadingLocation = false;
      if (position == null) {
        _locationError = 'Unable to get location. Buses cannot be sorted by distance.';
      }
    });
  }

  String _distanceText(TripModel trip) {
    if (_passengerPosition == null || trip.currentLat == null || trip.currentLng == null) {
      return 'Distance unknown';
    }

    final meters = Geolocator.distanceBetween(
      _passengerPosition!.latitude,
      _passengerPosition!.longitude,
      trip.currentLat!,
      trip.currentLng!,
    );

    if (meters < 1000) {
      return '${meters.round()} m away';
    }
    return '${(meters / 1000).toStringAsFixed(1)} km away';
  }

  Widget _buildNearbyBusSection(BuildContext context) {
    return StreamBuilder<List<TripModel>>(
      stream: context.read<TripProvider>().activeTripsStream,
      builder: (context, snapshot) {
        if (_isLoadingLocation) {
          return _buildInfoCard(
            title: 'Finding nearby buses...',
            subtitle: 'Checking your location and active transit.',
          );
        }

        if (snapshot.hasError) {
          return _buildInfoCard(
            title: 'Unable to load buses',
            subtitle: 'Please try again later.',
          );
        }

        final buses = snapshot.data ?? [];
        if (buses.isEmpty) {
          return _buildInfoCard(
            title: 'No active buses found',
            subtitle: 'Please check back later or open the live map.',
          );
        }

        return Column(
          children: buses.map((trip) => _buildBusCard(trip)).toList(),
        );
      },
    );
  }

  Widget _buildInfoCard({
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _accentCyan.withAlpha(30), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(color: _textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _accentCyan,
                foregroundColor: _bgDark,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () {
                Navigator.pushNamed(context, AppConstants.liveTrackingRoute);
              },
              child: const Text('Open Live Map'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBusCard(TripModel trip) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppConstants.liveTrackingRoute,
          arguments: trip.tripId,
        );
      },
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: _surfaceColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _accentCyan.withAlpha(30), width: 1.5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _accentCyan.withAlpha(15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.directions_bus, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bus ${trip.busNumber}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    trip.routeName,
                    style: TextStyle(color: _textSecondary, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _distanceText(trip),
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white70),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketsPage() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Tickets',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.filter_list, color: Colors.white),
                  onPressed: () {
                    _showFeatureMessage('Ticket filtering is coming soon.');
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildPlaceholderCard(
              title: 'Monthly Pass',
              subtitle: 'Valid until 30 Jun 2026',
              icon: Icons.card_membership,
            ),
            const SizedBox(height: 12),
            _buildPlaceholderCard(
              title: 'Ride Credit',
              subtitle: '45 Trips available',
              icon: Icons.confirmation_number,
            ),
            const SizedBox(height: 12),
            _buildPlaceholderCard(
              title: 'Saved Routes',
              subtitle: '3 favorites saved',
              icon: Icons.star_border,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoutesPage() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Routes',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildPlaceholderCard(
              title: 'Route 51',
              subtitle: 'City Center → Tech Park',
              icon: Icons.alt_route,
            ),
            const SizedBox(height: 12),
            _buildPlaceholderCard(
              title: 'Route 12',
              subtitle: 'Suburban Loop',
              icon: Icons.bus_alert,
            ),
            const SizedBox(height: 12),
            _buildPlaceholderCard(
              title: 'Route 08',
              subtitle: 'Airport Express',
              icon: Icons.flight_takeoff,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfilePage(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final userModel = authProvider.userModel;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Profile',
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'View your account details and manage settings.',
              style: TextStyle(
                color: _textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            _buildDetailRow('Name', userModel?.name ?? 'Unknown'),
            const SizedBox(height: 12),
            _buildDetailRow('Email', userModel?.email ?? 'Unknown'),
            const SizedBox(height: 12),
            _buildDetailRow('Role', userModel?.role ?? 'Unknown'),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accentCyan,
                  foregroundColor: _bgDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _handleLogout,
                child: const Text('Sign Out'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String title, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      decoration: BoxDecoration(
        color: _surfaceColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: _textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios, color: _textSecondary, size: 16),
        ],
      ),
    );
  }

  Widget _buildPlaceholderCard({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, AppConstants.liveTrackingRoute);
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: _surfaceColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _accentCyan.withAlpha(15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: _accentCyan, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: _textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper widget for Route Cards
  Widget _buildRouteCard(String title, String subtitle, IconData icon) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, AppConstants.liveTrackingRoute);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _surfaceColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _bgDark,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: _textSecondary, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: subtitle.contains("now") ? _accentCyan : _textSecondary,
                      fontWeight: subtitle.contains("now") ? FontWeight.bold : FontWeight.normal,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: _textSecondary, size: 16),
          ],
        ),
      ),
    );
  }
}