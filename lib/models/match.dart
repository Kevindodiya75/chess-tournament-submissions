class MatchResult {
  int? id;
  int player1;
  int player2;
  int winner;
  int tournamentId;

  MatchResult({
    this.id,
    required this.player1,
    required this.player2,
    required this.winner,
    required this.tournamentId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'player1': player1,
      'player2': player2,
      'winner': winner,
      'tournamentId': tournamentId,
    };
  }

  factory MatchResult.fromMap(Map<String, dynamic> map) {
    return MatchResult(
      id: map['id'],
      player1: map['player1'],
      player2: map['player2'],
      winner: map['winner'],
      tournamentId: map['tournamentId'],
    );
  }
}