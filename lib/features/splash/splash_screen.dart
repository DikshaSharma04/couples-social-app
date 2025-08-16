import 'package:flutter/material.dart';
import 'package:couples_social_app/services/supabase_service.dart';
import 'package:couples_social_app/theme/app_colors.dart';
import 'package:couples_social_app/features/auth/auth_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final SupabaseService _supabaseService = SupabaseService();

  @override
  void initState() {
    super.initState();
    _checkAuthState();
  }

  Future<void> _checkAuthState() async {
    // Simulate a loading delay for splash screen
    await Future.delayed(const Duration(seconds: 2));
    
    if (!mounted) return;
    
    // Check if user is logged in
    final user = _supabaseService.currentUser;
    
    if (user != null) {
      // Check if user has a profile
      final profile = await _supabaseService.getUserProfile(user.id);
      
      if (!mounted) return;
      
      if (profile != null) {
        // User has profile, navigate to home
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        // User is authenticated but has no profile
        // This can happen with Google sign-in or if profile creation failed
        // Navigate to auth screen to handle profile creation
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AuthScreen()),
        );
      }
    } else {
      // Navigate to auth screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const AuthScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App logo with animation
            AnimatedContainer(
              duration: const Duration(milliseconds: 800),
              curve: Curves.elasticOut,
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.favorite,
                color: Colors.white,
                size: 80,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Couples Social',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Connecting couples in the Gulf',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}