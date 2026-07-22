class TournamentPlayer {
  final int? id;
  final int tournamentId;
  final int playerId;

  const TournamentPlayer({
    this.id,
    required this.tournamentId,
    required this.playerId,
  });

  TournamentPlayer copyWith({
    int? id,
    int? tournamentId,
    int? playerId,
  }) {
    return TournamentPlayer(
      id: id ?? this.id,
      tournamentId: tournamentId ?? this.tournamentId,
      playerId: playerId ?? this.playerId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tournament_id': tournamentId,
      'player_id': playerId,
    };
  }

  factory TournamentPlayer.fromMap(Map<String, dynamic> map) {
    return TournamentPlayer(
      id: map['id'],
      tournamentId: map['tournament_id'],
      playerId: map['player_id'],
    );
  }

  @override
  String toString() {
    return 'TournamentPlayer(id: $id, tournamentId: $tournamentId, playerId: $playerId)';
  }
}