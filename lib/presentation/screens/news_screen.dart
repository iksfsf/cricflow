// ============================================================
//  news_screen.dart
//  Shows cricket news fetched from our Flask /news endpoint.
//  Each card shows title, description, and time.
// ============================================================

import 'package:flutter/material.dart';
import 'package:cricflow/data/services/api_service.dart';
import 'package:cricflow/core/app_colors.dart';

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  // Convert epoch milliseconds string to a readable date
  String _formatTime(String? timeStr) {
    if (timeStr == null || timeStr == 'N/A' || timeStr.isEmpty) return 'N/A';
    try {
      // Google News RSS gives a formatted string like "Mon, 01 Jun 2026 10:30:00 GMT"
      // Cricbuzz gives epoch ms like "1780249610000"
      final ms = int.tryParse(timeStr);
      if (ms != null) {
        final dt = DateTime.fromMillisecondsSinceEpoch(ms);
        return '${dt.day}/${dt.month}/${dt.year}  ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
      }
      // Already a readable string – return as is (trimmed)
      return timeStr.length > 30 ? timeStr.substring(0, 30) : timeStr;
    } catch (_) {
      return timeStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.cardBackground,
        elevation: 0,
        title: const Text(
          'Cricket News',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.sports_cricket, color: AppColors.accent),
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: ApiService().getNews(),
        builder: (context, snapshot) {

          // ── Loading ─────────────────────────────────────────
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            );
          }

          // ── Error ────────────────────────────────────────────
          if (snapshot.hasError) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.wifi_off_rounded, color: Colors.redAccent, size: 52),
                  SizedBox(height: 12),
                  Text('Could not load news', style: TextStyle(color: AppColors.textSecondary)),
                ],
              ),
            );
          }

          // ── Empty ────────────────────────────────────────────
          final news = snapshot.data ?? [];
          if (news.isEmpty) {
            return const Center(
              child: Text('No news available', style: TextStyle(color: AppColors.textSecondary)),
            );
          }

          // ── News list ─────────────────────────────────────────
          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: news.length,
            itemBuilder: (context, index) {
              final item = news[index];
              return _NewsCard(
                title:       item['title']?.toString()       ?? 'N/A',
                description: item['description']?.toString() ?? '',
                time:        _formatTime(item['time']?.toString()),
                source:      item['source']?.toString()      ?? '',
              );
            },
          );
        },
      ),
    );
  }
}

// ── One news card ───────────────────────────────────────────────────────────

class _NewsCard extends StatelessWidget {
  final String title;
  final String description;
  final String time;
  final String source;

  const _NewsCard({
    required this.title,
    required this.description,
    required this.time,
    required this.source,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Source badge ─────────────────────────────────
            if (source.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  source,
                  style: const TextStyle(
                    color: AppColors.accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

            if (source.isNotEmpty) const SizedBox(height: 10),

            // ── Title ─────────────────────────────────────────
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.bold,
                height: 1.4,
              ),
            ),

            // ── Description ───────────────────────────────────
            if (description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],

            const SizedBox(height: 12),

            // ── Time row ──────────────────────────────────────
            Row(
              children: [
                const Icon(Icons.access_time_rounded, color: AppColors.accentBlue, size: 14),
                const SizedBox(width: 4),
                Text(
                  time,
                  style: const TextStyle(
                    color: AppColors.accentBlue,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}