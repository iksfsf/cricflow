// ============================================================
//  dummy_matches.dart
//  Fake cricket matches shown when the Flask server is offline.
//  Used as a fallback so the app never shows an empty screen.
// ============================================================

import 'package:cricflow/data/models/match_model.dart';

class DummyMatches {
  DummyMatches._();   // prevent creating objects of this class

  // ── LIVE matches ─────────────────────────────────────────
  static final List<MatchModel> live = [
    const MatchModel(
      id:      'dummy_live_1',
      teamA:   'India',
      teamB:   'Pakistan',
      scoreA:  '185/4',
      scoreB:  '142/6',
      oversA:  '18.2',
      oversB:  '16.4',
      status:  'India need 44 runs in 22 balls',
      venue:   'Wankhede Stadium, Mumbai',
    ),
    const MatchModel(
      id:      'dummy_live_2',
      teamA:   'Australia',
      teamB:   'England',
      scoreA:  '260/8',
      scoreB:  '198/5',
      oversA:  '50.0',
      oversB:  '38.3',
      status:  'England need 63 runs in 69 balls',
      venue:   'MCG, Melbourne',
    ),
    const MatchModel(
      id:      'dummy_live_3',
      teamA:   'South Africa',
      teamB:   'New Zealand',
      scoreA:  '312/6',
      scoreB:  '89/2',
      oversA:  '50.0',
      oversB:  '22.1',
      status:  'New Zealand need 224 runs',
      venue:   'Newlands, Cape Town',
    ),
  ];

  // ── UPCOMING matches ──────────────────────────────────────
  static final List<MatchModel> upcoming = [
    const MatchModel(
      id:      'dummy_up_1',
      teamA:   'West Indies',
      teamB:   'Sri Lanka',
      scoreA:  '0/0',
      scoreB:  '0/0',
      oversA:  '0.0',
      oversB:  '0.0',
      status:  'Match starts at 2:30 PM IST',
      venue:   'Kensington Oval, Barbados',
    ),
    const MatchModel(
      id:      'dummy_up_2',
      teamA:   'Bangladesh',
      teamB:   'Afghanistan',
      scoreA:  '0/0',
      scoreB:  '0/0',
      oversA:  '0.0',
      oversB:  '0.0',
      status:  'Match starts at 6:00 PM IST',
      venue:   'Shere Bangla National Stadium',
    ),
    const MatchModel(
      id:      'dummy_up_3',
      teamA:   'Pakistan',
      teamB:   'Australia',
      scoreA:  '0/0',
      scoreB:  '0/0',
      oversA:  '0.0',
      oversB:  '0.0',
      status:  'Tomorrow - 3:30 PM IST',
      venue:   'Gaddafi Stadium, Lahore',
    ),
  ];

  // ── FINISHED matches ──────────────────────────────────────
  static final List<MatchModel> finished = [
    const MatchModel(
      id:      'dummy_fin_1',
      teamA:   'India',
      teamB:   'England',
      scoreA:  '287/5',
      scoreB:  '241/10',
      oversA:  '50.0',
      oversB:  '45.3',
      status:  'India won by 46 runs',
      venue:   'Lord\'s Cricket Ground, London',
    ),
    const MatchModel(
      id:      'dummy_fin_2',
      teamA:   'Pakistan',
      teamB:   'New Zealand',
      scoreA:  '168/10',
      scoreB:  '169/3',
      oversA:  '37.4',
      oversB:  '32.1',
      status:  'New Zealand won by 7 wickets',
      venue:   'Eden Park, Auckland',
    ),
    const MatchModel(
      id:      'dummy_fin_3',
      teamA:   'Australia',
      teamB:   'South Africa',
      scoreA:  '352/7',
      scoreB:  '189/10',
      oversA:  '50.0',
      oversB:  '38.2',
      status:  'Australia won by 163 runs',
      venue:   'SCG, Sydney',
    ),
    const MatchModel(
      id:      'dummy_fin_4',
      teamA:   'West Indies',
      teamB:   'Sri Lanka',
      scoreA:  '143/10',
      scoreB:  '144/4',
      oversA:  '28.5',
      oversB:  '22.3',
      status:  'Sri Lanka won by 6 wickets',
      venue:   'R. Premadasa Stadium, Colombo',
    ),
  ];

  // ── Dummy NEWS ────────────────────────────────────────────
  static final List<Map<String, String>> news = [
    {
      'title':       'India clinch T20 series against Pakistan 2-1',
      'description': 'A thrilling final match saw India chase down 185 in the last over.',
      'time':        'Today',
      'source':      'CricFlow',
    },
    {
      'title':       'Joe Root breaks another batting record in Test cricket',
      'description': 'Root becomes the highest run-scorer in Test history for England.',
      'time':        'Yesterday',
      'source':      'CricFlow',
    },
    {
      'title':       'IPL 2026: Top 5 players to watch this season',
      'description': 'From Virat Kohli to Jasprit Bumrah, these stars will decide the title.',
      'time':        '2 days ago',
      'source':      'CricFlow',
    },
    {
      'title':       'Australia announce squad for upcoming Ashes series',
      'description': 'Pat Cummins leads a strong squad as Australia prepare for England tour.',
      'time':        '3 days ago',
      'source':      'CricFlow',
    },
    {
      'title':       'Babar Azam returns to form with brilliant century',
      'description': 'Pakistan captain Babar scored 112* against New Zealand in 2nd ODI.',
      'time':        '4 days ago',
      'source':      'CricFlow',
    },
  ];
}