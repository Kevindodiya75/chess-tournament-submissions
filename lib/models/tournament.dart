class Tournament {
  int? id;
  String name;
  String location;
  String date;

  Tournament({
    this.id,
    required this.name,
    required this.location,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'date': date,
    };
  }

  factory Tournament.fromMap(Map<String, dynamic> map) {
    return Tournament(
      id: map['id'],
      name: map['name'],
      location: map['location'],
      date: map['date'],
    );
  }
}
class TournamentPlayer {
  int? id;
  int tournamentId;
  int playerId;

  TournamentPlayer({
    this.id,
    required this.tournamentId,
    required this.playerId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tournamentId': tournamentId,
      'playerId': playerId,
    };
  }

  factory TournamentPlayer.fromMap(Map<String, dynamic> map) {
    return TournamentPlayer(
      id: map['id'],
      tournamentId: map['tournamentId'],
      playerId: map['playerId'],
    );
  }
}