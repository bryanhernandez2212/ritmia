import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';
import '../../services/firebase_service.dart';
import '../../theme/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _controller.forward();
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    // Wait for animation and a bit more
    await Future.delayed(const Duration(seconds: 3));
    
    if (!mounted) return;

    // Check auth status
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        // Fetch profile to see if it's completed
        final profile = await FirebaseService().getUserProfile(user.uid);
        
        if (!mounted) return;

        if (profile != null && profile.age != null && profile.skillLevel != null) {
          // Profile is complete, go to home
          Navigator.pushReplacementNamed(context, '/beginner');
        } else {
          // Profile incomplete, go to welcome
          Navigator.pushReplacementNamed(context, '/welcome');
        }
      } catch (e) {
        // Fallback to welcome if error
        if (mounted) Navigator.pushReplacementNamed(context, '/welcome');
      }
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Same as Login for smooth transition
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 180,
                width: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.vibrantPurple.withOpacity(0.2),
                      blurRadius: 30,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: Image.asset(
                  'assets/images/bap_logo.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.music_note,
                      size: 100,
                      color: Colors.white,
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.vibrantPurple),
                strokeWidth: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
