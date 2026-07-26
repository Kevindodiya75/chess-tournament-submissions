class ChessMatch {
  final int? id;
  final int tournamentId;
  final String player1;
  final String player2;
  final String? winner;
  final String round;

  ChessMatch({
    this.id,
    required this.tournamentId,
    required this.player1,
    required this.player2,
    this.winner,
    required this.round,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tournamentId': tournamentId,
      'player1': player1,
      'player2': player2,
      'winner': winner,
      'round': round,
    };
  }

  factory ChessMatch.fromMap(Map<String, dynamic> map) {
    return ChessMatch(
      id: map['id'],
      tournamentId: map['tournamentId'],
      player1: map['player1'],
      player2: map['player2'],
      winner: map['winner'],
      round: map['round'],
    );
  }
}
