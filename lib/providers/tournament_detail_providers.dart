import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database_helper.dart';
import '../models/game_match.dart';
import '../models/player.dart';
import '../models/player_ranking.dart';

// These providers read the details of one tournament. Each one takes the
// tournament id as its argument (that is what ".family" means).

// The players taking part in the tournament.
final tournamentPlayersProvider =
    FutureProvider.family<List<Player>, int>((ref, tournamentId) {
  return DatabaseHelper.instance.getPlayersInTournament(tournamentId);
});

// The matches that have been played in the tournament.
final tournamentMatchesProvider =
    FutureProvider.family<List<GameMatch>, int>((ref, tournamentId) {
  return DatabaseHelper.instance.getMatches(tournamentId);
});

// The final rankings (players ordered by number of wins).
final tournamentRankingsProvider =
    FutureProvider.family<List<PlayerRanking>, int>((ref, tournamentId) {
  return DatabaseHelper.instance.getRankings(tournamentId);
});
