class MatchModel {
  final int? id;
  final int tournamentId;
  final int round;
  final int player1Id;
  final int? player2Id; // null = bye (odd player out, auto win)
  final int? winnerId;
  final bool isCompleted;

  const MatchModel({
    this.id,
    required this.tournamentId,
    required this.round,
    required this.player1Id,
    this.player2Id,
    this.winnerId,
    this.isCompleted = false,
  });

  MatchModel copyWith({
    int? id,
    int? tournamentId,
    int? round,
    int? player1Id,
    int? player2Id,
    int? winnerId,
    bool? isCompleted,
  }) {
    return MatchModel(
      id: id ?? this.id,
      tournamentId: tournamentId ?? this.tournamentId,
      round: round ?? this.round,
      player1Id: player1Id ?? this.player1Id,
      player2Id: player2Id ?? this.player2Id,
      winnerId: winnerId ?? this.winnerId,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tournamentId': tournamentId,
      'round': round,
      'player1Id': player1Id,
      'player2Id': player2Id,
      'winnerId': winnerId,
      'isCompleted': isCompleted ? 1 : 0,
    };
  }

  factory MatchModel.fromMap(Map<String, dynamic> map) {
    return MatchModel(
      id: map['id'] as int?,
      tournamentId: map['tournamentId'] as int,
      round: map['round'] as int,
      player1Id: map['player1Id'] as int,
      player2Id: map['player2Id'] as int?,
      winnerId: map['winnerId'] as int?,
      isCompleted: (map['isCompleted'] as int? ?? 0) == 1,
    );
  }
}
