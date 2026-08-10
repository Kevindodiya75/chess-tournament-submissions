import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/database_helper.dart';
import '../models/player.dart';
import '../models/tournament.dart';
import '../models/match.dart';
import '../services/tournament_service.dart';

final databaseProvider = Provider((ref) => DatabaseHelper.instance);
final tournamentServiceProvider = Provider((ref) => TournamentService(ref.watch(databaseProvider)));

final playersProvider = FutureProvider<List<Player>>((ref) async {
  final rows = await ref.watch(databaseProvider).query('players', orderBy: 'name COLLATE NOCASE ASC');
  return rows.map(Player.fromMap).toList();
});

final tournamentsProvider = FutureProvider<List<Tournament>>((ref) async {
  final rows = await ref.watch(databaseProvider).query('tournaments', orderBy: 'date DESC');
  return rows.map(Tournament.fromMap).toList();
});

final tournamentPlayersProvider = FutureProvider.family<List<Player>, int>((ref, tournamentId) async {
  final rows = await ref.watch(databaseProvider).tournamentPlayers(tournamentId);
  return rows.map(Player.fromMap).toList();
});

final matchesProvider = FutureProvider.family<List<MatchResult>, int>((ref, tournamentId) async {
  final rows = await ref.watch(databaseProvider).matchesForTournament(tournamentId);
  return rows.map(MatchResult.fromMap).toList();
});

final rankingsProvider = FutureProvider.family<List<Map<String, Object?>>, int>((ref, tournamentId) async {
  final db = ref.watch(databaseProvider);
  return (await db.database).rawQuery('''
    SELECT p.id, p.name, p.rating, COUNT(m.id) AS wins
    FROM players p
    JOIN tournament_players tp ON tp.player_id = p.id AND tp.tournament_id = ?
    LEFT JOIN matches m ON m.tournament_id = ? AND m.winner_id = p.id
    GROUP BY p.id, p.name, p.rating
    ORDER BY wins DESC, p.rating DESC, p.name ASC
  ''', [tournamentId, tournamentId]);
});

void refreshAll(Ref ref) {
  ref.invalidate(playersProvider);
  ref.invalidate(tournamentsProvider);
}
