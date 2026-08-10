class MatchResult {
  final int? id;
  final int tournamentId;
  final int player1Id;
  final int player2Id;
  final int winnerId;
  final int round;
  final String playedAt;

  const MatchResult({
    this.id,
    required this.tournamentId,
    required this.player1Id,
    required this.player2Id,
    required this.winnerId,
    required this.round,
    required this.playedAt,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'tournament_id': tournamentId,
        'player1_id': player1Id,
        'player2_id': player2Id,
        'winner_id': winnerId,
        'round': round,
        'played_at': playedAt,
      };

  factory MatchResult.fromMap(Map<String, Object?> map) => MatchResult(
        id: map['id'] as int?,
        tournamentId: map['tournament_id'] as int,
        player1Id: map['player1_id'] as int,
        player2Id: map['player2_id'] as int,
        winnerId: map['winner_id'] as int,
        round: map['round'] as int,
        playedAt: map['played_at'] as String,
      );
}
