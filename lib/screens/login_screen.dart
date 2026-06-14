import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../providers/auth_provider.dart';
import '../widgets/neon_button.dart';
import '../widgets/neon_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  bool _isObscure = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() {
        _errorMessage = 'Please fill in all fields';
      });
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) {
      return;
    }

    if (success) {
      final role = authProvider.userModel?.role;
      final route = _routeForRole(role);
      if (route != null) {
        Navigator.pushReplacementNamed(context, route);
      } else {
        setState(() {
          _errorMessage = authProvider.errorMessage ?? 'Unable to determine account role.';
        });
      }
    } else {
      setState(() {
        _errorMessage = authProvider.errorMessage ?? 'Login failed';
      });
    }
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

  Future<void> _handleForgotPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter your email address to reset your password.';
      });
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.sendPasswordResetEmail(email: email);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password reset email sent. Please check your inbox.'),
        ),
      );
    } else {
      setState(() {
        _errorMessage = authProvider.errorMessage ?? 'Unable to send password reset email.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Icon
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.accentCyan.withAlpha(77),
                        width: 1,
                      ),
                    ),
                    child: const Icon(
                      Icons.directions_transit,
                      size: 28,
                      color: AppColors.accentCyan,
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // High-End Typography
                const Text(
                  "Welcome Back",
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.w300,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 5),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -1.0,
                    ),
                    children: [
                      const TextSpan(
                        text: "Aura",
                        style: TextStyle(color: Colors.white),
                      ),
                      TextSpan(
                        text: "Transit.",
                        style: TextStyle(color: AppColors.accentCyan),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 50),

                // Email Field
                NeonTextField(
                  hintText: "Email Address",
                  icon: Icons.email_outlined,
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                ),

                const SizedBox(height: 20),

                // Password Field
                NeonTextField(
                  hintText: "Password",
                  icon: Icons.lock_outline,
                  obscureText: _isObscure,
                  controller: _passwordController,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isObscure ? Icons.visibility_off : Icons.visibility,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () {
                      setState(() {
                        _isObscure = !_isObscure;
                      });
                    },
                  ),
                ),

                const SizedBox(height: 15),

                // Forgot Password Link
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _handleForgotPassword,
                    child: Text(
                      "Forgot Password?",
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // Error Message
                if (_errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withAlpha(25),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.danger.withAlpha(77),
                      ),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontSize: 14,
                      ),
                    ),
                  ),

                const SizedBox(height: 25),

                // Login Button
                Consumer<AuthProvider>(
                  builder: (context, authProvider, _) {
                    return NeonButton(
                      label: authProvider.isLoading ? "LOGGING IN..." : "LOG IN",
                      onPressed: authProvider.isLoading ? () {} : _handleLogin,
                    );
                  },
                ),

                const SizedBox(height: 30),

                // Sign Up Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Don't have an account? ",
                      style: TextStyle(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, AppConstants.registerRoute);
                      },
                      child: Text(
                        "Sign Up",
                        style: TextStyle(
                          color: AppColors.accentCyan,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
