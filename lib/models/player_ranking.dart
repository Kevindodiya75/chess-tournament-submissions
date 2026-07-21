// The result for one player in a tournament: their name and number of wins.
// Used to build the final rankings list.
class PlayerRanking {
  final int playerId;
  final String playerName;
  final int wins;

  const PlayerRanking({
    required this.playerId,
    required this.playerName,
    required this.wins,
  });
}
