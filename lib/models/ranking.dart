import 'player.dart';

class Ranking {
  final Player player;
  final int wins;
  final int losses;
  final int rank;

  const Ranking({
    required this.player,
    required this.wins,
    required this.losses,
    required this.rank,
  });

  Ranking copyWith({
    Player? player,
    int? wins,
    int? losses,
    int? rank,
  }) {
    return Ranking(
      player: player ?? this.player,
      wins: wins ?? this.wins,
      losses: losses ?? this.losses,
      rank: rank ?? this.rank,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'playerId': player.id,
      'wins': wins,
      'losses': losses,
      'rank': rank,
    };
  }

  factory Ranking.fromMap(
    Map<String, dynamic> map,
    Player player,
  ) {
    return Ranking(
      player: player,
      wins: map['wins'] ?? 0,
      losses: map['losses'] ?? 0,
      rank: map['rank'] ?? 0,
    );
  }
}