// ============================================================
//  splash_screen.dart  –  FIXED (withOpacity → withValues)
// ============================================================

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cricflow/presentation/screens/home_screen.dart';
import 'package:cricflow/presentation/screens/login_screen.dart';
import 'package:cricflow/core/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _ctrl;
  late Animation<double>   _fadeAnim;
  late Animation<double>   _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _fadeAnim  = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _scaleAnim = Tween<double>(begin: 0.8, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack));
    _ctrl.forward();
    _navigate();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    final session = Supabase.instance.client.auth.currentSession;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder:        (_, __, ___) =>
            session != null ? const HomeScreen() : const LoginScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: ScaleTransition(
            scale: _scaleAnim,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 120, height: 120,
                  decoration: BoxDecoration(
                    color:  AppColors.cardBackground,
                    shape:  BoxShape.circle,
                    border: Border.all(color: AppColors.accent, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        // FIX: withOpacity → withValues(alpha: ...)
                        color:       AppColors.accent.withValues(alpha: 0.25),
                        blurRadius:  30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.sports_cricket_rounded,
                    size: 60, color: AppColors.accent,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'CricFlow',
                  style: TextStyle(
                    fontSize: 38, fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary, letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Your Cricket Companion',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                ),
                const SizedBox(height: 50),
                const SizedBox(
                  width: 36, height: 36,
                  child: CircularProgressIndicator(
                    color: AppColors.accent, strokeWidth: 2.5,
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