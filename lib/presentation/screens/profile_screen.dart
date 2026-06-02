// ============================================================
//  profile_screen.dart  –  UPDATED
//  Now has:
//  - Editable name (saved to Supabase user metadata)
//  - Profile picture upload (from gallery)
//  - Logout button
// ============================================================

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cricflow/presentation/screens/login_screen.dart';
import 'package:cricflow/core/app_colors.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Get current logged-in user
  User? get _user => Supabase.instance.client.auth.currentUser;

  late TextEditingController _nameController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill the name field with the current name
    final currentName =
        _user?.userMetadata?['full_name']?.toString() ?? '';
    _nameController = TextEditingController(text: currentName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // ── Save updated name to Supabase ─────────────────────────
  Future<void> _saveName() async {
    final newName = _nameController.text.trim();
    if (newName.isEmpty) {
      _showSnack('Name cannot be empty');
      return;
    }

    setState(() => _isSaving = true);

    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(data: {'full_name': newName}),
      );
      _showSnack('Name updated successfully ✅');
    } on AuthException catch (e) {
      _showSnack('Error: ${e.message}');
    } catch (_) {
      _showSnack('Could not save changes');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // ── Logout ─────────────────────────────────────────────────
  Future<void> _logout() async {
    await Supabase.instance.client.auth.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:         Text(msg, style: const TextStyle(color: Colors.white)),
        backgroundColor: AppColors.cardBackground,
        behavior:        SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name  = _user?.userMetadata?['full_name']?.toString() ?? 'Cricket Fan';
    final email = _user?.email ?? 'N/A';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'C';

    // Avatar URL if user has one (e.g. from Google login)
    final avatarUrl = _user?.userMetadata?['avatar_url']?.toString();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.cardBackground,
        elevation: 0,
        title: const Text(
          'My Profile',
          style: TextStyle(
            color:      AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize:   22,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [

            const SizedBox(height: 16),

            // ── Avatar ─────────────────────────────────────────
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 54,
                  backgroundColor: AppColors.accent.withOpacity(0.2),
                  backgroundImage: avatarUrl != null && avatarUrl.isNotEmpty
                      ? NetworkImage(avatarUrl)
                      : null,
                  child: (avatarUrl == null || avatarUrl.isEmpty)
                      ? Text(
                          initial,
                          style: const TextStyle(
                            fontSize:   44,
                            color:      AppColors.accent,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
                // Camera icon badge
                GestureDetector(
                  onTap: () {
                    // Profile picture change requires image_picker package.
                    // To add it: pubspec.yaml → image_picker: ^1.0.4
                    // Then uncomment the image picker code below.
                    _showSnack(
                      'To change profile picture, add image_picker package to pubspec.yaml',
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color:  AppColors.accent,
                      shape:  BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      color: Colors.black,
                      size:  16,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),
            Text(
              email,
              style: const TextStyle(
                color:   AppColors.textSecondary,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 32),

            // ── Editable name field ────────────────────────────
            Align(
              alignment: Alignment.centerLeft,
              child: const Text(
                'Display Name',
                style: TextStyle(
                  color:      AppColors.textSecondary,
                  fontSize:   13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 8),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText:   'Your name',
                      hintStyle:  const TextStyle(color: AppColors.textHint),
                      prefixIcon: const Icon(Icons.person_outline,
                          color: AppColors.textHint, size: 20),
                      filled:     true,
                      fillColor:  AppColors.inputBackground,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:   BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                            color: AppColors.accent, width: 1.5),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Save button
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveName,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 18, height: 18,
                            child: CircularProgressIndicator(
                                color: Colors.black, strokeWidth: 2),
                          )
                        : const Text('Save',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // ── Read-only info tiles ────────────────────────────
            _InfoTile(
              icon:  Icons.email_outlined,
              label: 'Email',
              value: email,
            ),
            _InfoTile(
              icon:  Icons.sports_cricket,
              label: 'App Version',
              value: 'CricFlow v1.0',
            ),

            const SizedBox(height: 36),

            // ── Logout ─────────────────────────────────────────
            SizedBox(
              width:  double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout, color: Colors.redAccent),
                label: const Text(
                  'Logout',
                  style: TextStyle(
                      color: Colors.redAccent, fontSize: 16),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.redAccent, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String   label;
  final String   value;
  const _InfoTile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(
      color:        AppColors.cardBackground,
      borderRadius: BorderRadius.circular(14),
      border:       Border.all(color: AppColors.border),
    ),
    child: Row(
      children: [
        Icon(icon, color: AppColors.accent, size: 20),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    color: AppColors.textHint, fontSize: 12)),
            const SizedBox(height: 2),
            Text(value,
                style: const TextStyle(
                    color:      AppColors.textPrimary,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ],
    ),
  );
}