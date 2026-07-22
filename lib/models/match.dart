class MatchModel {
  final int? id;
  final int tournamentId;
  final int playerOneId;
  final int playerTwoId;
  final int winnerId;
  final int round;

  const MatchModel({
    this.id,
    required this.tournamentId,
    required this.playerOneId,
    required this.playerTwoId,
    required this.winnerId,
    required this.round,
  });

  MatchModel copyWith({
    int? id,
    int? tournamentId,
    int? playerOneId,
    int? playerTwoId,
    int? winnerId,
    int? round,
  }) {
    return MatchModel(
      id: id ?? this.id,
      tournamentId: tournamentId ?? this.tournamentId,
      playerOneId: playerOneId ?? this.playerOneId,
      playerTwoId: playerTwoId ?? this.playerTwoId,
      winnerId: winnerId ?? this.winnerId,
      round: round ?? this.round,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tournament_id': tournamentId,
      'player_one_id': playerOneId,
      'player_two_id': playerTwoId,
      'winner_id': winnerId,
      'round': round,
    };
  }

  factory MatchModel.fromMap(Map<String, dynamic> map) {
    return MatchModel(
      id: map['id'],
      tournamentId: map['tournament_id'],
      playerOneId: map['player_one_id'],
      playerTwoId: map['player_two_id'],
      winnerId: map['winner_id'],
      round: map['round'],
    );
  }

  @override
  String toString() {
    return 'MatchModel(id: $id, tournamentId: $tournamentId, playerOneId: $playerOneId, playerTwoId: $playerTwoId, winnerId: $winnerId, round: $round)';
  }
}