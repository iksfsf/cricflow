// ============================================================
//  leaderboard_screen.dart
//  Shows ongoing, upcoming, and archive cricket series/tournaments.
//  Fetches from Flask /series endpoint.
// ============================================================

import 'package:flutter/material.dart';
import 'package:cricflow/data/services/api_service.dart';
import 'package:cricflow/core/app_colors.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen>
    with SingleTickerProviderStateMixin {

  late TabController _tabController;
  late Future<Map<String, List<dynamic>>> _seriesFuture;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _seriesFuture  = ApiService().getSeries();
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
          'Series & Tournaments',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        bottom: TabBar(
          controller:             _tabController,
          labelColor:             AppColors.accent,
          unselectedLabelColor:   AppColors.textSecondary,
          indicatorColor:         AppColors.accent,
          tabs: const [
            Tab(text: 'Ongoing'),
            Tab(text: 'Upcoming'),
            Tab(text: 'Archive'),
          ],
        ),
      ),
      body: FutureBuilder<Map<String, List<dynamic>>>(
        future: _seriesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Could not load series',
                  style: TextStyle(color: AppColors.textSecondary)),
            );
          }

          final data     = snapshot.data ?? {};
          final ongoing  = data['ongoing']  ?? [];
          final upcoming = data['upcoming'] ?? [];
          final archive  = data['archive']  ?? [];

          return TabBarView(
            controller: _tabController,
            children: [
              _SeriesList(items: ongoing,  emptyMsg: 'No ongoing series'),
              _SeriesList(items: upcoming, emptyMsg: 'No upcoming series'),
              _SeriesList(items: archive,  emptyMsg: 'No archive series'),
            ],
          );
        },
      ),
    );
  }
}

// ── Series list for one tab ─────────────────────────────────────────────────

class _SeriesList extends StatelessWidget {
  final List<dynamic> items;
  final String        emptyMsg;

  const _SeriesList({required this.items, required this.emptyMsg});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.event_note, color: AppColors.textHint, size: 52),
            const SizedBox(height: 12),
            Text(emptyMsg, style: const TextStyle(color: AppColors.textHint)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final s = items[index] as Map<String, dynamic>;
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              // Trophy icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.emoji_events, color: AppColors.accent, size: 24),
              ),
              const SizedBox(width: 14),

              // Series name + dates
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s['name']?.toString() ?? 'N/A',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color:      AppColors.textPrimary,
                        fontSize:   14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today,
                            color: AppColors.accentBlue, size: 12),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            s['dateLabel']?.toString() ?? s['startDate']?.toString() ?? 'N/A',
                            style: const TextStyle(
                              color:   AppColors.accentBlue,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if ((s['category']?.toString() ?? '').isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        s['category'].toString(),
                        style: const TextStyle(
                          color:   AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const Icon(Icons.chevron_right, color: AppColors.divider),
            ],
          ),
        );
      },
    );
  }
}