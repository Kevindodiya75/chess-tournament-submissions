// A single match between two players inside a tournament.
// The winnerId is the id of the player who won the match.
class GameMatch {
  final int? id;
  final int tournamentId;
  final int playerOneId;
  final int playerTwoId;
  final int winnerId;

  const GameMatch({
    this.id,
    required this.tournamentId,
    required this.playerOneId,
    required this.playerTwoId,
    required this.winnerId,
  });

  // Convert this match into a map for the database.
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'tournament_id': tournamentId,
      'player_one_id': playerOneId,
      'player_two_id': playerTwoId,
      'winner_id': winnerId,
    };
  }

  // Build a match from a database row.
  factory GameMatch.fromMap(Map<String, Object?> map) {
    return GameMatch(
      id: map['id'] as int?,
      tournamentId: map['tournament_id'] as int,
      playerOneId: map['player_one_id'] as int,
      playerTwoId: map['player_two_id'] as int,
      winnerId: map['winner_id'] as int,
    );
  }
}
