import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/trip_provider.dart';
import 'screens/active_trip_screen.dart';
import 'screens/driver_dashboard.dart';
import 'screens/live_tracking_screen.dart';
import 'screens/login_screen.dart';
import 'screens/passenger_home.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const AuraTransitApp());
}

class AuraTransitApp extends StatelessWidget {
  const AuraTransitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TripProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: AppConstants.appName,
        theme: AppTheme.darkTheme,
        initialRoute: AppConstants.splashRoute,
        routes: {
          AppConstants.splashRoute: (context) => const SplashScreen(),
          AppConstants.loginRoute: (context) => const LoginScreen(),
          AppConstants.registerRoute: (context) => const RegisterScreen(),
          AppConstants.driverDashboardRoute: (context) => const DriverDashboard(),
          AppConstants.passengerHomeRoute: (context) => const PassengerHome(),
          AppConstants.profileRoute: (context) => const ProfileScreen(),
          AppConstants.activeTripRoute: (context) => const ActiveTripScreen(),
          AppConstants.liveTrackingRoute: (context) => const LiveTrackingScreen(),
        },
      ),
    );
  }
}