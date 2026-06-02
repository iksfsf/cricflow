// ============================================================
//  api_service.dart  –  UPDATED
//  Now has a smart fallback:
//    - If server is RUNNING  → fetch real data
//    - If server is DOWN     → return dummy data automatically
//  No more empty screens or error messages!
// ============================================================

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cricflow/data/models/match_model.dart';
import 'package:cricflow/data/services/dummy_matches.dart';

class ApiService {
  // Change to your machine's IP when testing on a real phone
  // Emulator: http://10.0.2.2:5000
  // Real device on same WiFi: http://192.168.1.X:5000
  static const String baseUrl = 'http://127.0.0.1:5000';

  // ── Server health check ────────────────────────────────────
  // Pings the home route to see if Flask is running.
  // Returns true if server replies, false if it's offline.
  Future<bool> isServerOnline() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/'))
          .timeout(const Duration(seconds: 4));  // short timeout
      return response.statusCode == 200;
    } catch (_) {
      return false;   // server is offline or unreachable
    }
  }

  // ── 1. MATCHES ─────────────────────────────────────────────
  // Returns ALL matches as one list.
  // HomeScreen filters them into Live / Upcoming / Finished tabs.
  //
  // If server is DOWN → returns dummy matches so screen is never empty.
  Future<List<MatchModel>> getLiveMatches() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/matches'))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);

        if (body['success'] == true) {
          final data = body['data'] as Map<String, dynamic>;

          // Merge all three server buckets into one list
          final List allRaw = [
            ...data['live']     ?? [],
            ...data['upcoming'] ?? [],
            ...data['finished'] ?? [],
          ];

          final serverMatches = allRaw
              .map((item) => MatchModel.fromJson(item as Map<String, dynamic>))
              .toList();

          // If server returned real data → use it
          if (serverMatches.isNotEmpty) return serverMatches;
        }
      }
    } catch (_) {
      // Server is offline – fall through to dummy data below
    }

    // ── FALLBACK: server offline or empty response ─────────
    // Combine all dummy buckets into one list for HomeScreen to filter
    return [
      ...DummyMatches.live,
      ...DummyMatches.upcoming,
      ...DummyMatches.finished,
    ];
  }

  // ── 2. MATCH DETAILS / SCORECARD ──────────────────────────
  Future<Map<String, dynamic>> getMatchDetails(String matchId) async {
    // Dummy matches don't have real scorecard IDs – skip the API call
    if (matchId.startsWith('dummy_')) return {};

    try {
      final response = await http
          .get(Uri.parse('$baseUrl/match-details/$matchId'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        if (body['success'] == true) return body;
      }
      return {};
    } catch (e) {
      return {};
    }
  }

  // ── 3. NEWS ────────────────────────────────────────────────
  // Real news from server, dummy news as fallback.
  Future<List<Map<String, dynamic>>> getNews() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/news'))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        if (body['success'] == true) {
          final list = body['data'] as List? ?? [];
          final news = list.map((e) => e as Map<String, dynamic>).toList();
          if (news.isNotEmpty) return news;
        }
      }
    } catch (_) {
      // server offline
    }

    // Fallback: return dummy news
    return DummyMatches.news
        .map((n) => Map<String, dynamic>.from(n))
        .toList();
  }

  // ── 4. RANKINGS ────────────────────────────────────────────
  Future<Map<String, dynamic>> getRankings({String format = 'test'}) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/rankings?format=$format'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        if (body['success'] == true) {
          return body['data'] as Map<String, dynamic>? ?? {};
        }
      }
      return {};
    } catch (e) {
      return {};
    }
  }

  // ── 5. SERIES ──────────────────────────────────────────────
  Future<Map<String, List<dynamic>>> getSeries() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/series'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        if (body['success'] == true) {
          final d = body['data'] as Map<String, dynamic>? ?? {};
          return {
            'ongoing':  d['ongoing']  as List? ?? [],
            'upcoming': d['upcoming'] as List? ?? [],
            'archive':  d['archive']  as List? ?? [],
          };
        }
      }
      return {'ongoing': [], 'upcoming': [], 'archive': []};
    } catch (e) {
      return {'ongoing': [], 'upcoming': [], 'archive': []};
    }
  }

  // ── 6. SEARCH PLAYERS ─────────────────────────────────────
  Future<List<Map<String, dynamic>>> searchPlayers(String query) async {
    if (query.trim().isEmpty) return [];
    try {
      final encoded = Uri.encodeComponent(query.trim());
      final response = await http
          .get(Uri.parse('$baseUrl/search?q=$encoded'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        if (body['success'] == true) {
          final list = body['data'] as List? ?? [];
          return list.map((e) => e as Map<String, dynamic>).toList();
        }
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}