// ============================================================
//  player_profile_screen.dart
//  Opens when user taps a player in the search results.
//  Shows name, country, role, and player stats.
// ============================================================

import 'package:flutter/material.dart';
import 'package:cricflow/core/app_colors.dart';

class PlayerProfileScreen extends StatelessWidget {
  // The full player map from our search API:
  // { "id": "8359", "name": "Babar Azam", "teamName": "Pakistan", "position": "Batsman" }
  final Map<String, dynamic> player;

  const PlayerProfileScreen({super.key, required this.player});

  @override
  Widget build(BuildContext context) {
    final name     = player['name']?.toString()     ?? 'Unknown Player';
    final team     = player['teamName']?.toString() ?? 'Unknown Team';
    final role     = player['position']?.toString() ?? 'Cricketer';
    final playerId = player['id']?.toString()       ?? '0';

    // First letter of name for the avatar
    final initial  = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.cardBackground,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          name,
          style: const TextStyle(
            color:      AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize:   18,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [

            // ── Hero section (avatar + name + team) ───────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 36),
              decoration: const BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.only(
                  bottomLeft:  Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  // Big circular avatar with initial
                  CircleAvatar(
                    radius: 56,
                    backgroundColor: AppColors.accent.withOpacity(0.2),
                    child: Text(
                      initial,
                      style: const TextStyle(
                        fontSize:   52,
                        color:      AppColors.accent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Player name
                  Text(
                    name,
                    style: const TextStyle(
                      color:      AppColors.textPrimary,
                      fontSize:   24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Team name with flag-like chip
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color:        AppColors.accent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      team,
                      style: const TextStyle(
                        color:      AppColors.accent,
                        fontWeight: FontWeight.w600,
                        fontSize:   14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Role badge
                  if (role != 'N/A' && role.isNotEmpty)
                    Text(
                      role,
                      style: const TextStyle(
                        color:   AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Info cards ─────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const _SectionHeader(title: 'Player Info'),
                  const SizedBox(height: 12),

                  _InfoCard(icon: Icons.person_outline,     label: 'Full Name',  value: name),
                  _InfoCard(icon: Icons.flag_outlined,      label: 'Country',    value: team),
                  _InfoCard(icon: Icons.sports_cricket,     label: 'Role',       value: role == 'N/A' ? 'Cricketer' : role),
                  _InfoCard(icon: Icons.tag,                label: 'Player ID',  value: playerId),

                  const SizedBox(height: 24),

                  // ── Quick stats placeholder ──────────────────
                  // These will be real when you wire up a player stats endpoint
                  const _SectionHeader(title: 'Career Overview'),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(child: _StatBox(label: 'Matches', value: '—')),
                      const SizedBox(width: 12),
                      Expanded(child: _StatBox(label: 'Runs',    value: '—')),
                      const SizedBox(width: 12),
                      Expanded(child: _StatBox(label: 'Average', value: '—')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _StatBox(label: 'Wickets',  value: '—')),
                      const SizedBox(width: 12),
                      Expanded(child: _StatBox(label: 'Strike R', value: '—')),
                      const SizedBox(width: 12),
                      Expanded(child: _StatBox(label: '100s',     value: '—')),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // ── Note about stats ─────────────────────────
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color:        AppColors.accentBlue.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border:       Border.all(color: AppColors.accentBlue.withOpacity(0.3)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline, color: AppColors.accentBlue, size: 18),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Detailed career statistics will appear here once the player stats endpoint is connected.',
                            style: TextStyle(
                              color:   AppColors.accentBlue,
                              fontSize: 13,
                              height:  1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Small reusable widgets ───────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});
  @override
  Widget build(BuildContext context) => Text(
    title,
    style: const TextStyle(
      color:      AppColors.textPrimary,
      fontSize:   16,
      fontWeight: FontWeight.bold,
    ),
  );
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String   label;
  final String   value;
  const _InfoCard({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color:        AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border:       Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.accent, size: 18),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(color: AppColors.textHint, fontSize: 11)),
              const SizedBox(height: 2),
              Text(value,
                  style: const TextStyle(
                      color:      AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                      fontSize:   14)),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color:        AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border:       Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color:      AppColors.accent,
              fontSize:   20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color:   AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}