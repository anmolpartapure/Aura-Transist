import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../providers/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  // Premium Cyber-Luxe Color Palette
  final Color _bgDark = const Color(0xFF070B14);
  final Color _surfaceColor = const Color(0xFF151924);
  final Color _accentCyan = const Color(0xFF00F0FF);
  final Color _textSecondary = const Color(0xFF8B93A5);

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic, // Slightly smoother curve for premium feel
    );

    _animationController.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) => _navigateAfterSplash());
  }

  Future<void> _navigateAfterSplash() async {
    final authProvider = context.read<AuthProvider>();
    final navigator = Navigator.of(context);

    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) {
      return;
    }

    final isAuthed = await authProvider.reloadUser();
    final role = authProvider.userModel?.role;
    final route = _routeForRole(role);

    if (isAuthed && route != null) {
      navigator.pushReplacementNamed(route);
      return;
    }

    navigator.pushReplacementNamed(AppConstants.loginRoute);
  }

  String? _routeForRole(String? role) {
    if (role == 'Driver') {
      return AppConstants.driverDashboardRoute;
    }
    if (role == 'Passenger') {
      return AppConstants.passengerHomeRoute;
    }
    return null;
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDark,
      body: Center(
        child: FadeTransition(
          opacity: _animation,
          child: ScaleTransition(
            scale: _animation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                
                // Glowing Cyber-Luxe Logo
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: _surfaceColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _accentCyan.withAlpha(77), 
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _accentCyan.withAlpha(38),
                        blurRadius: 40,
                        spreadRadius: 5,
                      )
                    ],
                  ),
                  child: Icon(
                    Icons.directions_transit,
                    size: 70,
                    color: _accentCyan,
                  ),
                ),

                const SizedBox(height: 30),

                // Signature Two-Tone Typography
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 46,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -1.0,
                    ),
                    children: [
                      const TextSpan(
                        text: 'Aura',
                        style: TextStyle(color: Colors.white),
                      ),
                      TextSpan(
                        text: 'Transit.',
                        style: TextStyle(color: _accentCyan),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Subtitle
                Text(
                  'Real-Time Transport Tracking',
                  style: TextStyle(
                    color: _textSecondary,
                    fontSize: 16,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}