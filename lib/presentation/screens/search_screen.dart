// ============================================================
//  search_screen.dart  –  UPDATED
//  Now navigates to PlayerProfileScreen when you tap a player.
// ============================================================

import 'package:flutter/material.dart';
import 'package:cricflow/data/services/api_service.dart';
import 'package:cricflow/core/app_colors.dart';
import 'package:cricflow/presentation/screens/player_profile_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();

  Future<List<Map<String, dynamic>>>? _resultsFuture;

  void _search() {
    final q = _controller.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _resultsFuture = ApiService().searchPlayers(q);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.cardBackground,
        elevation: 0,
        title: const Text(
          'Player Search',
          style: TextStyle(
            color:      AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize:   22,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // ── Search bar ──────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller:      _controller,
              style:           const TextStyle(color: AppColors.textPrimary),
              textInputAction: TextInputAction.search,
              onSubmitted:     (_) => _search(),
              decoration: InputDecoration(
                hintText:  'Search player name…',
                hintStyle: const TextStyle(color: AppColors.textHint),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search_rounded, color: AppColors.accentBlue),
                  onPressed: _search,
                ),
                filled:     true,
                fillColor:  AppColors.inputBackground,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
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
            ),
          ),

          // ── Results ─────────────────────────────────────────
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  Widget _buildResults() {
    // No search yet – show prompt
    if (_resultsFuture == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.sports_cricket_rounded,
                color: AppColors.accentBlue, size: 52),
            SizedBox(height: 14),
            Text(
              'Type a player name\nand press Search',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: AppColors.textHint, fontSize: 15, height: 1.6),
            ),
          ],
        ),
      );
    }

    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _resultsFuture,
      builder: (context, snapshot) {
        // Loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.accent),
          );
        }

        // Error
        if (snapshot.hasError) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.wifi_off_rounded,
                    color: Colors.redAccent, size: 48),
                SizedBox(height: 12),
                Text('Could not reach server',
                    style: TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          );
        }

        final players = snapshot.data ?? [];

        // No results
        if (players.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off_rounded,
                    color: AppColors.textHint, size: 48),
                SizedBox(height: 12),
                Text(
                  'No players found.\nTry a different name.',
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(color: AppColors.textHint, fontSize: 15),
                ),
              ],
            ),
          );
        }

        // Player list
        return ListView.separated(
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: players.length,
          separatorBuilder: (_, __) =>
              const Divider(color: AppColors.divider, height: 1),
          itemBuilder: (context, index) {
            final p = players[index];
            return Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),

                // ✅ FIX: Navigate to PlayerProfileScreen on tap
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PlayerProfileScreen(player: p),
                    ),
                  );
                },

                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.inputBackground,
                      child: Text(
                        (p['name']?.toString() ?? '?').isNotEmpty
                            ? p['name'].toString()[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          color:      AppColors.accentBlue,
                          fontWeight: FontWeight.bold,
                          fontSize:   18,
                        ),
                      ),
                    ),
                    title: Text(
                      p['name']?.toString() ?? 'N/A',
                      style: const TextStyle(
                        color:      AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize:   15,
                      ),
                    ),
                    subtitle: Text(
                      p['teamName']?.toString() ?? '',
                      style: const TextStyle(
                        color:   AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: AppColors.divider,
                      size: 16,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}