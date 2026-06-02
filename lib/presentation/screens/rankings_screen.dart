// ============================================================
//  rankings_screen.dart
//  Shows ICC team rankings and top batsman rankings.
//  Fetches from Flask /rankings endpoint.
//  Has tabs for TEST / ODI / T20.
// ============================================================

import 'package:flutter/material.dart';
import 'package:cricflow/data/services/api_service.dart';
import 'package:cricflow/core/app_colors.dart';

class RankingsScreen extends StatefulWidget {
  const RankingsScreen({super.key});

  @override
  State<RankingsScreen> createState() => _RankingsScreenState();
}

class _RankingsScreenState extends State<RankingsScreen>
    with SingleTickerProviderStateMixin {

  // Tab controller for TEST / ODI / T20
  late TabController _tabController;

  // We store a Future for each format
  late Future<Map<String, dynamic>> _testFuture;
  late Future<Map<String, dynamic>> _odiFuture;
  late Future<Map<String, dynamic>> _t20Future;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    // Trigger the API calls immediately
    _testFuture = ApiService().getRankings(format: 'test');
    _odiFuture  = ApiService().getRankings(format: 'odi');
    _t20Future  = ApiService().getRankings(format: 't20');
  }

  @override
  void dispose() {
    _tabController.dispose();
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
          'ICC Rankings',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor:         AppColors.accent,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor:     AppColors.accent,
          tabs: const [
            Tab(text: 'TEST'),
            Tab(text: 'ODI'),
            Tab(text: 'T20'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _RankingsTab(future: _testFuture),
          _RankingsTab(future: _odiFuture),
          _RankingsTab(future: _t20Future),
        ],
      ),
    );
  }
}

// ── One tab (shows team + player rankings) ─────────────────────────────────

class _RankingsTab extends StatelessWidget {
  final Future<Map<String, dynamic>> future;
  const _RankingsTab({required this.future});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: future,
      builder: (context, snapshot) {

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.accent),
          );
        }

        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.wifi_off, color: Colors.redAccent, size: 48),
                SizedBox(height: 12),
                Text('Could not load rankings',
                    style: TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          );
        }

        final data            = snapshot.data!;
        final teamRankings    = data['teamRankings']   as List? ?? [];
        final playerRankings  = data['playerRankings'] as List? ?? [];

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Team rankings section ──────────────────────
              _sectionHeader(Icons.groups, 'Team Rankings'),
              const SizedBox(height: 12),

              if (teamRankings.isEmpty)
                const _EmptyChip(label: 'No team data')
              else
                ...teamRankings.asMap().entries.map(
                  (e) => _RankRow(
                    rank:    e.value['rank']?.toString()   ?? '${e.key + 1}',
                    name:    e.value['name']?.toString()   ?? 'N/A',
                    rating:  e.value['rating']?.toString() ?? 'N/A',
                    points:  e.value['points']?.toString() ?? '',
                    isFirst: e.key == 0,
                  ),
                ),

              const SizedBox(height: 28),

              // ── Top batsmen section ────────────────────────
              _sectionHeader(Icons.sports_cricket, 'Top Batsmen'),
              const SizedBox(height: 12),

              if (playerRankings.isEmpty)
                const _EmptyChip(label: 'No player data')
              else
                ...playerRankings.asMap().entries.map(
                  (e) => _RankRow(
                    rank:    e.value['rank']?.toString()    ?? '${e.key + 1}',
                    name:    e.value['name']?.toString()    ?? 'N/A',
                    rating:  e.value['rating']?.toString()  ?? 'N/A',
                    points:  e.value['country']?.toString() ?? '',
                    isFirst: e.key == 0,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: AppColors.accent, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

// ── One ranking row ─────────────────────────────────────────────────────────

class _RankRow extends StatelessWidget {
  final String rank;
  final String name;
  final String rating;
  final String points;
  final bool   isFirst;

  const _RankRow({
    required this.rank,
    required this.name,
    required this.rating,
    required this.points,
    required this.isFirst,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isFirst
            ? AppColors.accent.withOpacity(0.12)
            : AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isFirst ? AppColors.accent.withOpacity(0.4) : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          // Rank number in a circle
          CircleAvatar(
            radius: 16,
            backgroundColor: isFirst
                ? AppColors.accent.withOpacity(0.3)
                : AppColors.inputBackground,
            child: Text(
              rank,
              style: TextStyle(
                color:      isFirst ? AppColors.accent : AppColors.textSecondary,
                fontSize:   12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Name + sub-label
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color:      isFirst ? AppColors.accent : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize:   14,
                  ),
                ),
                if (points.isNotEmpty)
                  Text(
                    points,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),

          // Rating badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.inputBackground,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              rating,
              style: const TextStyle(
                color: AppColors.accentBlue,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyChip extends StatelessWidget {
  final String label;
  const _EmptyChip({required this.label});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(label, style: const TextStyle(color: AppColors.textHint)),
  );
}