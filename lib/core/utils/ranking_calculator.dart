import '../../models/match.dart';
import '../../models/player.dart';

class RankingCalculator {
  RankingCalculator._();

  static List<Player> calculateRanking(
    List<Player> players,
    List<MatchModel> matches,
  ) {
    final Map<int, int> wins = {};

    for (final player in players) {
      wins[player.id!] = 0;
    }

    for (final match in matches) {
      wins[match.winnerId] = (wins[match.winnerId] ?? 0) + 1;
    }

    players.sort(
      (a, b) =>
          (wins[b.id] ?? 0).compareTo(
            wins[a.id] ?? 0,
          ),
    );

    return players;
  }
}