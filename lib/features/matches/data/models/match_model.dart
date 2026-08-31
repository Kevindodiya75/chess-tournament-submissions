class MatchModel {
  final int? id;
  final int tournamentId;
  final int player1Id;
  final int player2Id;
  final String player1Name;
  final String player2Name;
  final int? winnerId; // Null means either unplayed or ended in a Tie/Draw
  final bool isPlayed;

  MatchModel({
    this.id,
    required this.tournamentId,
    required this.player1Id,
    required this.player2Id,
    required this.player1Name,
    required this.player2Name,
    this.winnerId,
    this.isPlayed = false,
  });

  factory MatchModel.fromMap(Map<String, dynamic> map) {
    return MatchModel(
      id: map['id'] as int?,
      tournamentId: map['tournament_id'] as int,
      player1Id: map['player1_id'] as int,
      player2Id: map['player2_id'] as int,
      player1Name: map['player1_name'] as String? ?? 'Player 1',
      player2Name: map['player2_name'] as String? ?? 'Player 2',
      winnerId: map['winner_id'] as int?,
      isPlayed: (map['is_played'] as int) == 1,
    );
  }
}