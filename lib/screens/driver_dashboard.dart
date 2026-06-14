import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../providers/auth_provider.dart';

class DriverDashboard extends StatefulWidget {
  const DriverDashboard({super.key});

  @override
  State<DriverDashboard> createState() => _DriverDashboardState();
}

class _DriverDashboardState extends State<DriverDashboard> {
  bool _isOnline = true; // Toggle for driver status

  // Premium Cyber-Luxe Color Palette
  final Color _bgDark = const Color(0xFF070B14);
  final Color _surfaceColor = const Color(0xFF151924);
  final Color _accentCyan = const Color(0xFF00F0FF);
  final Color _textSecondary = const Color(0xFF8B93A5);
  final Color _accentRed = const Color(0xFFFF3366); // For offline/emergency states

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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDark,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              
              // 1. Premium Header & Status Toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Current Status",
                        style: TextStyle(
                          color: _textSecondary,
                          fontSize: 14,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: _isOnline ? _accentCyan : _accentRed,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: _isOnline 
                                      ? _accentCyan.withAlpha(128) 
                                      : _accentRed.withAlpha(128),
                                  blurRadius: 8,
                                )
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _isOnline ? "ONLINE" : "OFFLINE",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.person_outline, color: Colors.white),
                        tooltip: 'Profile',
                        onPressed: () {
                          Navigator.pushNamed(context, AppConstants.profileRoute);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.exit_to_app, color: Colors.white),
                        tooltip: 'Log out',
                        onPressed: _handleLogout,
                      ),
                      Switch(
                        value: _isOnline,
                        activeThumbColor: _accentCyan,
                        activeTrackColor: _accentCyan.withAlpha(77),
                        inactiveThumbColor: _textSecondary,
                        inactiveTrackColor: _surfaceColor,
                        onChanged: (value) {
                          setState(() {
                            _isOnline = value;
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // 2. Active Route Panel
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: _surfaceColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _isOnline ? _accentCyan.withAlpha(77) : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: _accentCyan.withAlpha(25),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            "ROUTE 42",
                            style: TextStyle(
                              color: _accentCyan,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                        Text(
                          "ETA: 4 Mins",
                          style: TextStyle(
                            color: _accentCyan,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "Next Stop",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Central Transit Hub • Platform 3",
                      style: TextStyle(
                        color: _textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 3. Live Trip Actions
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: _surfaceColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _accentCyan.withAlpha(38), width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Driver Actions",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Open the live trip screen to manage the active route and share driver location in real time.",
                      style: TextStyle(color: _textSecondary, fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pushNamed(context, AppConstants.activeTripRoute);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _accentCyan,
                              foregroundColor: _bgDark,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text('Manage Live Trip'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pushNamed(context, AppConstants.liveTrackingRoute);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _surfaceColor,
                              foregroundColor: _accentCyan,
                              side: BorderSide(color: _accentCyan.withAlpha(140)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text('View Live Map'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // 4. Quick Stats Grid
              const Text(
                "Shift Summary",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildStatCard("Trips", "12", Icons.directions_bus_outlined),
                  const SizedBox(width: 16),
                  _buildStatCard("Hours", "4.5", Icons.access_time),
                  const SizedBox(width: 16),
                  _buildStatCard("Rating", "4.9", Icons.star_border),
                ],
              ),

              const SizedBox(height: 40),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isOnline ? _accentCyan : _surfaceColor,
                    foregroundColor: _bgDark,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: _isOnline
                      ? () {
                          Navigator.pushNamed(context, AppConstants.activeTripRoute);
                        }
                      : null,
                  child: Text(
                    _isOnline ? 'START TRIP' : 'GO ONLINE TO START',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
              // 5. Emergency / Action Button
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _surfaceColor,
                    foregroundColor: _accentRed,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: _accentRed.withAlpha(77), width: 1.5),
                    ),
                  ),
                  onPressed: () {
                    _showFeatureMessage('Driver issue reporting is coming soon. Please contact support if urgent.');
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.warning_amber_rounded, color: _accentRed),
                      const SizedBox(width: 10),
                      const Text(
                        "REPORT ISSUE",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Helper widget for Stats row
  Widget _buildStatCard(String title, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        decoration: BoxDecoration(
          color: _surfaceColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: _textSecondary, size: 24),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                color: _textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFeatureMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}