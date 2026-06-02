// ============================================================
//  match_detail_screen.dart  –  Full scorecard, commentary, lineups
// ============================================================

import 'package:flutter/material.dart';
import 'package:cricflow/data/models/match_model.dart';
import 'package:cricflow/data/services/api_service.dart';
import 'package:cricflow/core/app_colors.dart';

class MatchDetailScreen extends StatefulWidget {
  const MatchDetailScreen({super.key, required this.match});
  final MatchModel match;
  @override State<MatchDetailScreen> createState() => _MatchDetailScreenState();
}

class _MatchDetailScreenState extends State<MatchDetailScreen>
    with SingleTickerProviderStateMixin {

  late TabController            _tabs;
  late Future<Map<String, dynamic>> _detailFuture;

  @override
  void initState() {
    super.initState();
    _tabs         = TabController(length: 3, vsync: this);
    _detailFuture = ApiService().getMatchDetails(widget.match.id);
  }

  @override
  void dispose() { _tabs.dispose(); super.dispose(); }

  bool get _isLive {
    final s = (widget.match.status ?? '').toLowerCase();
    return s.contains('need') || s.contains('live') || s.contains('batting');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FutureBuilder<Map<String, dynamic>>(
        future: _detailFuture,
        builder: (context, snapshot) {
          final innings = snapshot.data != null
              ? (snapshot.data!['innings'] as List? ?? [])
              : <dynamic>[];

          return NestedScrollView(
            headerSliverBuilder: (ctx, _) => [
              SliverAppBar(
                expandedHeight: 195,
                pinned: true,
                backgroundColor: AppColors.cardBackground,
                iconTheme: const IconThemeData(color: Colors.white),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.share_outlined, color: Colors.white),
                    onPressed: () {},
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: _Header(
                      match: widget.match, isLive: _isLive),
                ),
                bottom: TabBar(
                  controller: _tabs,
                  labelColor:           AppColors.accent,
                  unselectedLabelColor: AppColors.textSecondary,
                  indicatorColor:       AppColors.accent,
                  indicatorWeight:      2.5,
                  tabs: const [
                    Tab(text: 'Scorecard'),
                    Tab(text: 'Commentary'),
                    Tab(text: 'Lineups'),
                  ],
                ),
              ),
            ],
            body: snapshot.connectionState == ConnectionState.waiting
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.accent))
                : TabBarView(
                    controller: _tabs,
                    children: [
                      innings.isEmpty
                          ? const _Empty(Icons.analytics_outlined, 'Scorecard unavailable')
                          : _ScorecardTab(innings: innings),
                      _CommentaryTab(match: widget.match),
                      innings.isEmpty
                          ? const _Empty(Icons.people_outline, 'Lineup unavailable')
                          : _LineupsTab(innings: innings),
                    ],
                  ),
          );
        },
      ),
    );
  }
}

// ── Header ──────────────────────────────────────────────────────────────────
class _Header extends StatelessWidget {
  final MatchModel match;
  final bool       isLive;
  const _Header({required this.match, required this.isLive});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.cardBackground,
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 10),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        if (isLive)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.accent),
            ),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.circle, color: AppColors.accent, size: 7),
              SizedBox(width: 5),
              Text('LIVE',
                  style: TextStyle(color: AppColors.accent,
                      fontSize: 11, fontWeight: FontWeight.bold)),
            ]),
          ),

        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          _Score(name: match.teamA, score: match.scoreA ?? '–',
              overs: match.oversA ?? ''),
          const Text('vs',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
          _Score(name: match.teamB, score: match.scoreB ?? '–',
              overs: match.oversB ?? '', right: true),
        ]),

        const SizedBox(height: 8),
        Text(match.status ?? '',
            textAlign: TextAlign.center, maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isLive ? AppColors.accent : AppColors.textPrimary,
              fontSize: 12, fontWeight: FontWeight.w500,
            )),
        if ((match.venue ?? '').isNotEmpty) ...[
          const SizedBox(height: 4),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.location_on, color: AppColors.accentBlue, size: 12),
            const SizedBox(width: 3),
            Flexible(
              child: Text(match.venue ?? '',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: AppColors.accentBlue, fontSize: 11)),
            ),
          ]),
        ],
      ]),
    );
  }
}

class _Score extends StatelessWidget {
  final String name, score, overs;
  final bool right;
  const _Score({required this.name, required this.score,
      required this.overs, this.right = false});
  @override
  Widget build(BuildContext context) {
    final align = right ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    return Column(crossAxisAlignment: align, children: [
      Text(name,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      Text(score,
          style: const TextStyle(
              color: AppColors.accent, fontSize: 26, fontWeight: FontWeight.bold)),
      if (overs.isNotEmpty)
        Text('($overs ov)',
            style: const TextStyle(color: AppColors.textHint, fontSize: 11)),
    ]);
  }
}

// ── Scorecard tab ────────────────────────────────────────────────────────────
class _ScorecardTab extends StatelessWidget {
  final List innings;
  const _ScorecardTab({required this.innings});
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: innings.length,
      itemBuilder: (_, i) {
        final inn     = innings[i] as Map<String, dynamic>;
        return _InningsCard(
          team:    inn['battingTeam']?.toString() ?? 'Innings ${i+1}',
          total:   inn['total']?.toString()       ?? 'N/A',
          overs:   inn['overs']?.toString()       ?? 'N/A',
          extras:  inn['extras']?.toString()      ?? '0',
          batsmen: inn['batsmen']  as List? ?? [],
          bowlers: inn['bowlers']  as List? ?? [],
        );
      },
    );
  }
}

class _InningsCard extends StatelessWidget {
  final String team, total, overs, extras;
  final List   batsmen, bowlers;
  const _InningsCard({required this.team, required this.total,
      required this.overs, required this.extras,
      required this.batsmen, required this.bowlers});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.07),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16))),
          child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
            Text(team, style: const TextStyle(
                color: AppColors.accent, fontWeight: FontWeight.bold,
                fontSize: 15)),
            Text('$total  ($overs ov)', style: const TextStyle(
                color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
          ]),
        ),

        // Batting
        if (batsmen.isNotEmpty) ...[
          _sectionLabel(Icons.analytics_outlined, 'Batting', AppColors.accent),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: DataTable(
              columnSpacing: 12,
              headingRowHeight: 28,
              dataRowMinHeight: 36, dataRowMaxHeight: 56,
              headingTextStyle: const TextStyle(
                  color: AppColors.textHint, fontSize: 11,
                  fontWeight: FontWeight.w600),
              columns: const [
                DataColumn(label: Text('Batsman')),
                DataColumn(label: Text('Dismissal')),
                DataColumn(label: Text('R')),
                DataColumn(label: Text('B')),
                DataColumn(label: Text('4s')),
                DataColumn(label: Text('6s')),
                DataColumn(label: Text('SR')),
              ],
              rows: batsmen.map<DataRow>((b) {
                final desc = b['outDesc']?.toString() ?? '';
                final dnb  = desc.contains('did not bat') ||
                             desc.contains('yet to bat');
                final no   = desc.contains('not out') ||
                             desc.contains('batting');
                return DataRow(cells: [
                  DataCell(SizedBox(width: 105,
                      child: Text(b['name']?.toString() ?? '',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: dnb ? AppColors.textHint
                                  : AppColors.textPrimary,
                              fontSize: 13,
                              fontWeight: no
                                  ? FontWeight.bold : FontWeight.normal)))),
                  DataCell(SizedBox(width: 135,
                      child: Text(desc, maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: no ? Colors.greenAccent
                                  : AppColors.textSecondary,
                              fontSize: 11,
                              fontStyle: no ? FontStyle.italic
                                  : FontStyle.normal)))),
                  DataCell(Text(dnb ? '–' : '${b['runs'] ?? 0}',
                      style: TextStyle(
                          color: dnb ? AppColors.textHint
                              : AppColors.textPrimary,
                          fontWeight: FontWeight.bold))),
                  DataCell(Text(dnb ? '–' : '${b['balls'] ?? 0}',
                      style: const TextStyle(
                          color: AppColors.textSecondary))),
                  DataCell(Text(dnb ? '–' : '${b['fours'] ?? 0}',
                      style: const TextStyle(
                          color: AppColors.textSecondary))),
                  DataCell(Text(dnb ? '–' : '${b['sixes'] ?? 0}',
                      style: const TextStyle(
                          color: AppColors.textSecondary))),
                  DataCell(Text(dnb ? '–' : '${b['strikeRate'] ?? '0.0'}',
                      style: const TextStyle(
                          color: AppColors.accentBlue, fontSize: 12))),
                ]);
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text('Extras: $extras',
                style: const TextStyle(
                    color: AppColors.textHint, fontSize: 12)),
          ),
        ],

        const Divider(color: AppColors.border, height: 1),

        // Bowling
        if (bowlers.isNotEmpty) ...[
          _sectionLabel(Icons.sports_cricket, 'Bowling', AppColors.accentBlue),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
            child: DataTable(
              columnSpacing: 12,
              headingRowHeight: 28,
              dataRowMinHeight: 36, dataRowMaxHeight: 48,
              headingTextStyle: const TextStyle(
                  color: AppColors.textHint, fontSize: 11,
                  fontWeight: FontWeight.w600),
              columns: const [
                DataColumn(label: Text('Bowler')),
                DataColumn(label: Text('O')),
                DataColumn(label: Text('M')),
                DataColumn(label: Text('R')),
                DataColumn(label: Text('W')),
                DataColumn(label: Text('Eco')),
              ],
              rows: bowlers.map<DataRow>((b) => DataRow(cells: [
                DataCell(SizedBox(width: 120,
                    child: Text(b['name']?.toString() ?? '',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: AppColors.textPrimary, fontSize: 13)))),
                DataCell(Text('${b['overs'] ?? '0'}',
                    style: const TextStyle(
                        color: AppColors.textSecondary))),
                DataCell(Text('${b['maidens'] ?? '0'}',
                    style: const TextStyle(
                        color: AppColors.textSecondary))),
                DataCell(Text('${b['runs'] ?? '0'}',
                    style: const TextStyle(
                        color: AppColors.textSecondary))),
                DataCell(Text('${b['wickets'] ?? '0'}',
                    style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold))),
                DataCell(Text('${b['economy'] ?? '0.0'}',
                    style: const TextStyle(
                        color: AppColors.accentBlue, fontSize: 12))),
              ])).toList(),
            ),
          ),
        ],
      ]),
    );
  }

  Widget _sectionLabel(IconData icon, String label, Color color) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: Row(children: [
        Icon(icon, color: color, size: 15),
        const SizedBox(width: 6),
        Text(label,
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold, fontSize: 13)),
      ]),
    );
  }
}

// ── Commentary tab ───────────────────────────────────────────────────────────
class _CommentaryTab extends StatelessWidget {
  final MatchModel match;
  const _CommentaryTab({required this.match});

  List<Map<String, dynamic>> _commentary() {
    if (match.id == 'demo_1') {
      return [
        {'over':'45.2','runs':'OUT','text':"Starc to Maxwell. Full toss, drives it straight to mid-off. Australia all out!",'w':true},
        {'over':'45.1','runs':'4',  'text':"Starc to Maxwell. Short ball, pulls it over square leg for FOUR!",'w':false},
        {'over':'44.6','runs':'0',  'text':"Bumrah to Cummins. Yorker, digs it out to the bowler.",'w':false},
        {'over':'44.5','runs':'OUT','text':"Bumrah to Hazlewood. Pitched up, clean bowled! Bumrah gets his 4th!",'w':true},
        {'over':'44.4','runs':'1',  'text':"Bumrah to Hazlewood. Good length, pushed to mid-on for a single.",'w':false},
        {'over':'44.3','runs':'6',  'text':"Bumrah to Cummins. MASSIVE SIX! Hooks it over deep square leg!",'w':false},
        {'over':'44.2','runs':'OUT','text':"Bumrah to Starc. Knocked him over! India close in.",'w':true},
        {'over':'44.1','runs':'0',  'text':"Bumrah to Starc. Excellent outswinger, plays and misses.",'w':false},
        {'over':'43.6','runs':'1',  'text':"Shami to Green. Full on the off, pushed to cover for one.",'w':false},
        {'over':'43.5','runs':'OUT','text':"Shami to Inglis. Edges it to Rohit at first slip! Big wicket!",'w':true},
      ];
    }
    if (match.id == 'demo_3') {
      return [
        {'over':'12.4','runs':'OUT','text':"Haris to Williamson. Angled in sharply, struck on the pad. LBW! Third wicket down!",'w':true},
        {'over':'12.3','runs':'4',  'text':"Haris to Williamson. Driven beautifully through extra cover for FOUR!",'w':false},
        {'over':'12.2','runs':'0',  'text':"Haris to Phillips. Dot ball, plays to mid-wicket.",'w':false},
        {'over':'12.1','runs':'6',  'text':"Haris to Phillips. WHAT A SHOT! Over long-on for a maximum!",'w':false},
        {'over':'11.6','runs':'1',  'text':"Shadab to Williamson. Flighted delivery, pushed to long-on for a single.",'w':false},
        {'over':'11.5','runs':'4',  'text':"Shadab to Conway. Swept fine, races to the boundary!",'w':false},
        {'over':'11.4','runs':'OUT','text':"Shadab to Conway. Caught at mid-wicket! NZ 2 down!",'w':true},
      ];
    }
    return [
      {'over':'–','runs':'','text':'Commentary not available for this match.','w':false},
    ];
  }

  @override
  Widget build(BuildContext context) {
    final items = _commentary();
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final c      = items[i];
        final wicket = c['w'] == true;
        final four   = c['runs'] == '4';
        final six    = c['runs'] == '6';
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: wicket
                ? Colors.red.withOpacity(0.08)
                : six ? AppColors.accent.withOpacity(0.06)
                : AppColors.cardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: wicket ? Colors.red.withOpacity(0.3)
                  : (four || six)
                      ? AppColors.accent.withOpacity(0.3)
                      : AppColors.border,
            ),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Column(children: [
              Text(c['over']?.toString() ?? '',
                  style: const TextStyle(
                      color: AppColors.textHint, fontSize: 11,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              if ((c['runs'] as String).isNotEmpty)
                Container(
                  width: 26, height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: wicket ? Colors.red.withOpacity(0.2)
                        : (four || six)
                            ? AppColors.accent.withOpacity(0.2)
                            : AppColors.inputBackground,
                    shape: BoxShape.circle,
                  ),
                  child: Text(c['runs'].toString(),
                      style: TextStyle(
                        color: wicket ? Colors.redAccent
                            : (four || six) ? AppColors.accent
                            : AppColors.textSecondary,
                        fontSize: 11, fontWeight: FontWeight.bold,
                      )),
                ),
            ]),
            const SizedBox(width: 12),
            Expanded(
              child: Text(c['text']?.toString() ?? '',
                  style: TextStyle(
                    color: wicket ? Colors.redAccent : AppColors.textSecondary,
                    fontSize: 13, height: 1.5,
                    fontWeight:
                        wicket ? FontWeight.w600 : FontWeight.normal,
                  )),
            ),
          ]),
        );
      },
    );
  }
}

// ── Lineups tab ──────────────────────────────────────────────────────────────
class _LineupsTab extends StatelessWidget {
  final List innings;
  const _LineupsTab({required this.innings});

  String _role(int index) {
    if (index == 0 || index == 1)       return 'Opener';
    if (index >= 2 && index <= 4)       return 'Batsman';
    if (index == 5 || index == 6)       return 'All-rounder';
    if (index == 7)                     return 'Wicket-keeper';
    return 'Bowler';
  }

  Color _roleColor(int index) {
    if (index <= 4)  return AppColors.accent;
    if (index <= 6)  return AppColors.accentBlue;
    if (index == 7)  return Colors.orangeAccent;
    return Colors.purpleAccent;
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: innings.length,
      itemBuilder: (_, i) {
        final inn     = innings[i] as Map<String, dynamic>;
        final batsmen = inn['batsmen'] as List? ?? [];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Text(inn['battingTeam']?.toString() ?? 'Team ${i+1}',
                  style: const TextStyle(
                      color: AppColors.accent,
                      fontWeight: FontWeight.bold, fontSize: 15)),
            ),
            const Divider(color: AppColors.border, height: 1),
            ...batsmen.asMap().entries.map((e) {
              final p    = e.value as Map<String, dynamic>;
              final dnb  = (p['outDesc']?.toString() ?? '')
                  .contains('did not bat');
              return Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 11),
                decoration: BoxDecoration(
                  border: e.key < batsmen.length - 1
                      ? const Border(bottom: BorderSide(
                          color: AppColors.border, width: 0.5))
                      : null,
                ),
                child: Row(children: [
                  // Number badge
                  Container(
                    width: 26, height: 26,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                        color: AppColors.inputBackground,
                        shape: BoxShape.circle),
                    child: Text('${e.key + 1}',
                        style: const TextStyle(
                            color: AppColors.textHint, fontSize: 11)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(p['name']?.toString() ?? 'N/A',
                        style: TextStyle(
                          color: dnb
                              ? AppColors.textHint
                              : AppColors.textPrimary,
                          fontSize: 14, fontWeight: FontWeight.w500,
                        )),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _roleColor(e.key).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(_role(e.key),
                        style: TextStyle(
                            color: _roleColor(e.key), fontSize: 10)),
                  ),
                ]),
              );
            }),
          ]),
        );
      },
    );
  }
}

// ── Empty placeholder ────────────────────────────────────────────────────────
class _Empty extends StatelessWidget {
  final IconData icon;
  final String   msg;
  const _Empty(this.icon, this.msg);
  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: AppColors.textHint, size: 52),
          const SizedBox(height: 12),
          Text(msg, style: const TextStyle(color: AppColors.textHint)),
        ]),
      );
}