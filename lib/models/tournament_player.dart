import 'player.dart';

/// Represents a player's participation + stats inside ONE tournament.
/// This is the join between `players` and `tournaments`.
class TournamentPlayer {
  final int? id; // tournament_players row id
  final int tournamentId;
  final int playerId;
  final int wins;
  final int losses;
  final int points;
  final Player? player; // populated via SQL join, not stored in this table

  const TournamentPlayer({
    this.id,
    required this.tournamentId,
    required this.playerId,
    this.wins = 0,
    this.losses = 0,
    this.points = 0,
    this.player,
  });

  TournamentPlayer copyWith({
    int? id,
    int? tournamentId,
    int? playerId,
    int? wins,
    int? losses,
    int? points,
    Player? player,
  }) {
    return TournamentPlayer(
      id: id ?? this.id,
      tournamentId: tournamentId ?? this.tournamentId,
      playerId: playerId ?? this.playerId,
      wins: wins ?? this.wins,
      losses: losses ?? this.losses,
      points: points ?? this.points,
      player: player ?? this.player,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tournamentId': tournamentId,
      'playerId': playerId,
      'wins': wins,
      'losses': losses,
      'points': points,
    };
  }

  factory TournamentPlayer.fromMap(Map<String, dynamic> map, {Player? player}) {
    return TournamentPlayer(
      id: map['id'] as int?,
      tournamentId: map['tournamentId'] as int,
      playerId: map['playerId'] as int,
      wins: map['wins'] as int? ?? 0,
      losses: map['losses'] as int? ?? 0,
      points: map['points'] as int? ?? 0,
      player: player,
    );
  }
}
