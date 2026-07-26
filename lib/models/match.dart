class Match {
  final int? id;
  final int tournamentId;
  final int round;
  final String matchType;

  final int player1Id;
  final int player2Id;

  final int? winnerId;
  final int? loserId;

  Match({
    this.id,
    required this.tournamentId,
    required this.round,
    required this.matchType,
    required this.player1Id,
    required this.player2Id,
    this.winnerId,
    this.loserId,
  });

  Match copyWith({
    int? id,
    int? tournamentId,
    int? round,
    String? matchType,
    int? player1Id,
    int? player2Id,
    int? winnerId,
    int? loserId,
  }) {
    return Match(
      id: id ?? this.id,
      tournamentId: tournamentId ?? this.tournamentId,
      round: round ?? this.round,
      matchType: matchType ?? this.matchType,
      player1Id: player1Id ?? this.player1Id,
      player2Id: player2Id ?? this.player2Id,
      winnerId: winnerId ?? this.winnerId,
      loserId: loserId ?? this.loserId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tournamentId': tournamentId,
      'round': round,
      'matchType': matchType,
      'player1': player1Id,
      'player2': player2Id,
      'winner': winnerId,
      'loser': loserId,
    };
  }

  factory Match.fromMap(Map<String, dynamic> map) {
    return Match(
      id: map['id'],
      tournamentId: map['tournamentId'],
      round: map['round'],
      matchType: map['matchType'] ?? 'Round',
      player1Id: map['player1'],
      player2Id: map['player2'],
      winnerId: map['winner'],
      loserId: map['loser'],
    );
  }
}
