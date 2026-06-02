// ============================================================
//  match_card.dart  –  FIXED (withOpacity → withValues)
// ============================================================

import 'package:flutter/material.dart';
import 'package:cricflow/data/models/match_model.dart';
import 'package:cricflow/presentation/screens/match_detail_screen.dart';
import 'package:cricflow/core/app_colors.dart';

class MatchCard extends StatelessWidget {
  const MatchCard({super.key, required this.match});
  final MatchModel match;

  String _flagUrl(String? name) {
    if (name == null) return '';
    final n = name.toLowerCase();
    if (n.contains('india'))        return 'https://flagsapi.com/IN/flat/64.png';
    if (n.contains('australia'))    return 'https://flagsapi.com/AU/flat/64.png';
    if (n.contains('england'))      return 'https://flagsapi.com/GB/flat/64.png';
    if (n.contains('new zealand'))  return 'https://flagsapi.com/NZ/flat/64.png';
    if (n.contains('south africa')) return 'https://flagsapi.com/ZA/flat/64.png';
    if (n.contains('pakistan'))     return 'https://flagsapi.com/PK/flat/64.png';
    if (n.contains('sri lanka'))    return 'https://flagsapi.com/LK/flat/64.png';
    if (n.contains('bangladesh'))   return 'https://flagsapi.com/BD/flat/64.png';
    if (n.contains('afghanistan'))  return 'https://flagsapi.com/AF/flat/64.png';
    if (n.contains('zimbabwe'))     return 'https://flagsapi.com/ZW/flat/64.png';
    if (n.contains('ireland'))      return 'https://flagsapi.com/IE/flat/64.png';
    if (n.contains('oman'))         return 'https://flagsapi.com/OM/flat/64.png';
    if (n.contains('singapore'))    return 'https://flagsapi.com/SG/flat/64.png';
    if (n.contains('rwanda'))       return 'https://flagsapi.com/RW/flat/64.png';
    if (n.contains('botswana'))     return 'https://flagsapi.com/BW/flat/64.png';
    return '';
  }

  bool get _isLive {
    final s = (match.status ?? '').toLowerCase();
    return s.contains('need') || s.contains('live') || s.contains('batting');
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => MatchDetailScreen(match: match))),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            // FIX: withOpacity → withValues(alpha: ...)
            color: _isLive
                ? AppColors.accent.withValues(alpha: 0.3)
                : AppColors.border,
          ),
          boxShadow: _isLive
              ? [
                  BoxShadow(
                    // FIX: withOpacity → withValues(alpha: ...)
                    color:       AppColors.accent.withValues(alpha: 0.06),
                    blurRadius:  12,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Column(children: [
          _teamRow(match.teamA, match.scoreA, match.oversA),
          const SizedBox(height: 10),
          _teamRow(match.teamB, match.scoreB, match.oversB),
          const Divider(color: AppColors.border, height: 20),
          Row(children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              width: 8, height: 8,
              decoration: BoxDecoration(
                color:  _isLive ? AppColors.accent : Colors.white24,
                shape:  BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                match.status ?? 'Status',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _isLive ? AppColors.accent : AppColors.textSecondary,
                  fontSize: 13, fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if ((match.venue ?? '').isNotEmpty)
              Row(children: [
                const Icon(Icons.location_on,
                    color: AppColors.accentBlue, size: 11),
                const SizedBox(width: 2),
                SizedBox(
                  width: 110,
                  child: Text(match.venue ?? '',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: AppColors.accentBlue, fontSize: 11)),
                ),
              ]),
          ]),
        ]),
      ),
    );
  }

  Widget _teamRow(String? name, String? score, String? overs) {
    final url = _flagUrl(name);
    return Row(children: [
      CircleAvatar(
        radius: 18,
        backgroundColor: AppColors.inputBackground,
        child: url.isNotEmpty
            ? ClipOval(
                child: Image.network(url,
                    width: 36, height: 36, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _initial(name)),
              )
            : _initial(name),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name ?? 'Team',
              style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15, fontWeight: FontWeight.bold)),
          if ((overs ?? '').isNotEmpty)
            Text('$overs ov',
                style: const TextStyle(
                    color: AppColors.textHint, fontSize: 11)),
        ]),
      ),
      Text(score ?? '–',
          style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20, fontWeight: FontWeight.w900)),
    ]);
  }

  Widget _initial(String? name) => Text(
        (name ?? '?').isNotEmpty ? name![0].toUpperCase() : '?',
        style: const TextStyle(
            color: AppColors.accentBlue,
            fontWeight: FontWeight.bold, fontSize: 16),
      );
}