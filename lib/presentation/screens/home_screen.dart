// ============================================================
//  home_screen.dart  –  UPDATED
//  Fixes:
//  1. AI chat icon (robot) added to AppBar ✅
//  2. Server offline → shows dummy matches automatically ✅
//  3. Shows a small "OFFLINE" banner when using dummy data ✅
//  4. Real news from server when online ✅
// ============================================================

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cricflow/presentation/widgets/match_card.dart';
import 'package:cricflow/data/models/match_model.dart';
import 'package:cricflow/data/services/api_service.dart';
import 'package:cricflow/data/services/dummy_matches.dart';
import 'package:cricflow/presentation/screens/news_screen.dart';
import 'package:cricflow/presentation/screens/rankings_screen.dart';
import 'package:cricflow/presentation/screens/ai_chat_screen.dart';
import 'package:cricflow/presentation/screens/profile_screen.dart';
import 'package:cricflow/presentation/screens/search_screen.dart';
import 'package:cricflow/core/app_colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    _MatchesPage(),
    NewsScreen(),
    RankingsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse},
      ),
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: IndexedStack(
          index:    _currentIndex,
          children: _pages,
        ),
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor:     AppColors.cardBackground,
          selectedItemColor:   AppColors.accent,
          unselectedItemColor: Colors.grey,
          type:                BottomNavigationBarType.fixed,
          currentIndex:        _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.home),      label: 'Home'),
            BottomNavigationBarItem(
                icon: Icon(Icons.article),   label: 'News'),
            BottomNavigationBarItem(
                icon: Icon(Icons.bar_chart), label: 'Stats'),
            BottomNavigationBarItem(
                icon: Icon(Icons.person),    label: 'Profile'),
          ],
        ),
      ),
    );
  }
}

// ── Matches page ─────────────────────────────────────────────────────────────

class _MatchesPage extends StatefulWidget {
  const _MatchesPage();

  @override
  State<_MatchesPage> createState() => _MatchesPageState();
}

class _MatchesPageState extends State<_MatchesPage> {
  // We track whether we're showing real or dummy data
  bool _isOffline = false;

  // The future that loads matches
  late Future<List<MatchModel>> _matchesFuture;

  @override
  void initState() {
    super.initState();
    _loadMatches();
  }

  void _loadMatches() {
    setState(() {
      _matchesFuture = _fetchWithFallback();
    });
  }

  // Smart fetch: tries server, falls back to dummy
  Future<List<MatchModel>> _fetchWithFallback() async {
    final online = await ApiService().isServerOnline();
    setState(() => _isOffline = !online);

    if (online) {
      // Server is running → get real data
      return ApiService().getLiveMatches();
    } else {
      // Server is offline → return dummy data
      return [
        ...DummyMatches.live,
        ...DummyMatches.upcoming,
        ...DummyMatches.finished,
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.background,
        drawer: Drawer(
          backgroundColor: AppColors.cardBackground,
          child: const Center(
            child: Text('Drawer coming soon!',
                style: TextStyle(color: Colors.white, fontSize: 18)),
          ),
        ),
        appBar: AppBar(
          backgroundColor: AppColors.cardBackground,
          title: Row(
            children: [
              const Text(
                'CricFlow',
                style: TextStyle(
                  fontSize:   24,
                  fontWeight: FontWeight.bold,
                  color:      AppColors.textPrimary,
                ),
              ),
              // ✅ OFFLINE badge when server is down
              if (_isOffline) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color:        Colors.orange.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: Colors.orange.withOpacity(0.5)),
                  ),
                  child: const Text(
                    'OFFLINE',
                    style: TextStyle(
                        color:    Colors.orange,
                        fontSize: 10,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            // Search button
            IconButton(
              icon: const Icon(Icons.search, color: Colors.white),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SearchScreen()),
              ),
            ),
            // ✅ AI Chat button with robot icon
            IconButton(
              icon: const Icon(
                Icons.smart_toy_outlined,
                color: AppColors.accent,
              ),
              tooltip: 'CricBot AI',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AiChatScreen()),
              ),
            ),
          ],
          bottom: const TabBar(
            labelColor:           AppColors.accent,
            unselectedLabelColor: AppColors.textPrimary,
            indicatorColor:       AppColors.accent,
            tabs: [
              Tab(
                  text: 'Live',
                  icon: Icon(Icons.sports_cricket,
                      color: AppColors.accent)),
              Tab(
                  text: 'Upcoming',
                  icon: Icon(Icons.schedule, color: Colors.blue)),
              Tab(
                  text: 'Finished',
                  icon: Icon(Icons.check_circle, color: Colors.green)),
            ],
          ),
        ),
        body: FutureBuilder<List<MatchModel>>(
          future: _matchesFuture,
          builder: (context, snapshot) {

            // Loading
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: AppColors.accent),
                    SizedBox(height: 12),
                    Text('Loading matches...',
                        style:
                            TextStyle(color: AppColors.textSecondary)),
                  ],
                ),
              );
            }

            final all = snapshot.data ?? [
              ...DummyMatches.live,
              ...DummyMatches.upcoming,
              ...DummyMatches.finished,
            ];

            // ── Filter into 3 buckets ──────────────────────────
            final live = all.where((m) {
              final s = m.status?.toLowerCase() ?? '';
              // dummy live IDs + real server status words
              return m.id.startsWith('dummy_live') ||
                     s.contains('in progress')     ||
                     s.contains('live')             ||
                     s.contains('need')             ||
                     s.contains('runs in');
            }).toList();

            final finished = all.where((m) {
              final s = m.status?.toLowerCase() ?? '';
              return m.id.startsWith('dummy_fin') ||
                     s.contains('won')            ||
                     s.contains('lost')           ||
                     s.contains('drawn')          ||
                     s.contains('tied')           ||
                     s.contains('complete');
            }).toList();

            final upcoming = all.where((m) {
              final s = m.status?.toLowerCase() ?? '';
              final score = m.scoreA ?? '0/0';
              final hasNoScore = score == '0/0' || score == 'N/A';
              return m.id.startsWith('dummy_up') ||
                     (hasNoScore              &&
                      !s.contains('won')      &&
                      !s.contains('lost')     &&
                      !s.contains('live')     &&
                      !s.contains('need')     &&
                      !s.contains('in progress'));
            }).toList();

            return TabBarView(
              children: [

                // ── Tab 1: LIVE ─────────────────────────────────
                SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Offline info banner
                      if (_isOffline)
                        _OfflineBanner(onRetry: _loadMatches),

                      _sectionHeader(
                          Icons.sports_cricket, 'Live Matches',
                          AppColors.accent),

                      SizedBox(
                        height: 220,
                        child: live.isEmpty
                            ? const Center(
                                child: Text(
                                  'No live matches right now',
                                  style: TextStyle(
                                      color: AppColors.textHint),
                                ))
                            : ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount:       live.length,
                                itemBuilder: (_, i) =>
                                    MatchCard(match: live[i]),
                              ),
                      ),

                      _sectionHeader(
                          Icons.history, 'Recent Matches',
                          AppColors.accent),

                      finished.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.all(16),
                              child: Text('No recent matches',
                                  style: TextStyle(
                                      color: AppColors.textHint)))
                          : ListView.builder(
                              shrinkWrap: true,
                              physics:
                                  const NeverScrollableScrollPhysics(),
                              itemCount:  finished.length,
                              itemBuilder: (_, i) =>
                                  MatchCard(match: finished[i]),
                            ),
                    ],
                  ),
                ),

                // ── Tab 2: UPCOMING ─────────────────────────────
                upcoming.isEmpty
                    ? const Center(
                        child: Text('No upcoming matches',
                            style: TextStyle(
                                color: AppColors.textSecondary)))
                    : ListView.builder(
                        itemCount:  upcoming.length,
                        itemBuilder: (_, i) =>
                            MatchCard(match: upcoming[i]),
                      ),

                // ── Tab 3: FINISHED ─────────────────────────────
                finished.isEmpty
                    ? const Center(
                        child: Text('No finished matches',
                            style: TextStyle(
                                color: AppColors.textSecondary)))
                    : ListView.builder(
                        itemCount:  finished.length,
                        itemBuilder: (_, i) =>
                            MatchCard(match: finished[i]),
                      ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _sectionHeader(IconData icon, String title, Color color) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize:   20,
              fontWeight: FontWeight.bold,
              color:      AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Offline banner widget ────────────────────────────────────────────────────

class _OfflineBanner extends StatelessWidget {
  final VoidCallback onRetry;
  const _OfflineBanner({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin:  const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color:        Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border:       Border.all(color: Colors.orange.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off_rounded, color: Colors.orange, size: 18),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Server offline – showing demo matches',
              style: TextStyle(color: Colors.orange, fontSize: 13),
            ),
          ),
          GestureDetector(
            onTap: onRetry,
            child: const Text(
              'Retry',
              style: TextStyle(
                  color: Colors.orange, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}