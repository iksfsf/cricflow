// ============================================================
//  login_screen.dart  –  UPDATED
//  Fixes:
//  1. Removed Google Sign-In button (it needs extra Supabase config)
//  2. "Email not confirmed" → handled gracefully with a resend button
//  3. Clean email + password only login
// ============================================================

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cricflow/presentation/screens/home_screen.dart';
import 'package:cricflow/presentation/screens/signup_screen.dart';
import 'package:cricflow/core/app_colors.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController    = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading      = false;
  bool _passwordHidden = true;

  // Whether to show "Resend confirmation email" button
  bool _showResendButton = false;

  Future<void> _login() async {
    final email    = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showSnack('Please fill in all fields');
      return;
    }

    setState(() {
      _isLoading         = true;
      _showResendButton  = false;
    });

    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email:    email,
        password: password,
      );

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (_) => false,
      );

    } on AuthException catch (e) {
      final msg = e.message.toLowerCase();

      // "Email not confirmed" error – show resend button
      if (msg.contains('email not confirmed') ||
          msg.contains('not confirmed')) {
        setState(() => _showResendButton = true);
        _showSnack(
          'Please confirm your email first. Check your inbox.',
          duration: const Duration(seconds: 4),
        );
      } else {
        _showSnack(e.message);
      }
    } catch (_) {
      _showSnack('Something went wrong. Try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Resend confirmation email to the user
  Future<void> _resendConfirmation() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showSnack('Enter your email first');
      return;
    }

    try {
      await Supabase.instance.client.auth.resend(
        type:  OtpType.signup,
        email: email,
      );
      _showSnack(
        'Confirmation email resent! Check your inbox.',
        duration: const Duration(seconds: 4),
      );
    } catch (e) {
      _showSnack('Could not resend. Try again later.');
    }
  }

  void _showSnack(String msg, {Duration? duration}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(color: Colors.white)),
        backgroundColor: AppColors.cardBackground,
        behavior:        SnackBarBehavior.floating,
        duration:        duration ?? const Duration(seconds: 3),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Logo ─────────────────────────────────────────
              Center(
                child: Column(
                  children: const [
                    Icon(Icons.sports_cricket, size: 72, color: AppColors.accent),
                    SizedBox(height: 12),
                    Text(
                      'CricFlow',
                      style: TextStyle(
                        fontSize:   32,
                        fontWeight: FontWeight.bold,
                        color:      AppColors.textPrimary,
                        letterSpacing: 1,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Your cricket companion',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 48),

              const Text(
                'Welcome back 👋',
                style: TextStyle(
                  color:      AppColors.textPrimary,
                  fontSize:   24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Login to continue',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),

              const SizedBox(height: 32),

              // ── Email ─────────────────────────────────────────
              _buildLabel('Email'),
              const SizedBox(height: 8),
              _buildTextField(
                controller:   _emailController,
                hint:         'you@email.com',
                icon:         Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),

              const SizedBox(height: 20),

              // ── Password ──────────────────────────────────────
              _buildLabel('Password'),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _passwordController,
                hint:       '••••••••',
                icon:       Icons.lock_outline,
                obscure:    _passwordHidden,
                suffixIcon: IconButton(
                  icon: Icon(
                    _passwordHidden ? Icons.visibility_off : Icons.visibility,
                    color: AppColors.textHint,
                  ),
                  onPressed: () =>
                      setState(() => _passwordHidden = !_passwordHidden),
                ),
              ),

              const SizedBox(height: 32),

              // ── Login button ──────────────────────────────────
              SizedBox(
                width:  double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 22, height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.black, strokeWidth: 2.5),
                        )
                      : const Text(
                          'Login',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),

              // ── "Email not confirmed" helper ───────────────────
              if (_showResendButton) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.orange.withOpacity(0.4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.mail_outline,
                              color: Colors.orange, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'Email not confirmed',
                            style: TextStyle(
                              color:      Colors.orange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Check your inbox and click the confirmation link. '
                        "Didn't receive it?",
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 13),
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: _resendConfirmation,
                        child: const Text(
                          'Resend confirmation email →',
                          style: TextStyle(
                            color:      Colors.orange,
                            fontWeight: FontWeight.bold,
                            fontSize:   14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // ── Go to signup ──────────────────────────────────
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Don't have an account? ",
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const SignupScreen()),
                      ),
                      child: const Text(
                        'Sign up',
                        style: TextStyle(
                          color:      AppColors.accent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Text(
    text,
    style: const TextStyle(
      color:      AppColors.textSecondary,
      fontSize:   13,
      fontWeight: FontWeight.w600,
    ),
  );

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffixIcon,
  }) {
    return TextField(
      controller:   controller,
      obscureText:  obscure,
      keyboardType: keyboardType,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText:   hint,
        hintStyle:  const TextStyle(color: AppColors.textHint),
        prefixIcon: Icon(icon, color: AppColors.textHint, size: 20),
        suffixIcon: suffixIcon,
        filled:     true,
        fillColor:  AppColors.inputBackground,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:   BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: AppColors.accent, width: 1.5),
        ),
      ),
    );
  }
}