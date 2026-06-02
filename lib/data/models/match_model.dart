// ============================================================
//  match_model.dart  –  Blueprint for one cricket match
// ============================================================

import 'package:equatable/equatable.dart';

class MatchModel extends Equatable {
  final String  id;
  final String  teamA;
  final String  teamB;
  final String? scoreA;
  final String? scoreB;
  final String? status;
  final String? oversA;
  final String? oversB;
  final String? venue;

  const MatchModel({
    required this.id,
    required this.teamA,
    required this.teamB,
    this.scoreA,
    this.scoreB,
    this.status,
    this.oversA,
    this.oversB,
    this.venue,
  });

  factory MatchModel.fromJson(Map<String, dynamic> json) {
    return MatchModel(
      id:     json['id']?.toString()     ?? '0',
      teamA:  json['teamA']?.toString()  ?? 'Team A',
      teamB:  json['teamB']?.toString()  ?? 'Team B',
      scoreA: json['scoreA']?.toString() ?? '0/0',
      scoreB: json['scoreB']?.toString() ?? '0/0',
      status: json['status']?.toString() ?? 'N/A',
      oversA: json['oversA']?.toString(),
      oversB: json['oversB']?.toString(),
      venue:  json['venue']?.toString()  ?? 'N/A',
    );
  }

  @override
  List<Object?> get props =>
      [id, teamA, teamB, scoreA, scoreB, status, oversA, oversB, venue];
}