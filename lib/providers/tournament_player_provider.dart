import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';

class TournamentPlayerNotifier extends StateNotifier<List<int>> {
  TournamentPlayerNotifier() : super([]);

  Future<void> loadPlayers(int tournamentId) async {
    final Database db = await DatabaseHelper.instance.database;

    final result = await db.query(
      'tournament_players',
      where: 'tournamentId = ?',
      whereArgs: [tournamentId],
    );

    state = result.map((e) => e['playerId'] as int).toList();
  }

  Future<void> savePlayers(
      int tournamentId,
      List<int> playerIds,
      ) async {
    final Database db = await DatabaseHelper.instance.database;

    // Remove existing players
    await db.delete(
      'tournament_players',
      where: 'tournamentId = ?',
      whereArgs: [tournamentId],
    );

    // Save selected players
    for (final playerId in playerIds) {
      await db.insert(
        'tournament_players',
        {
          'tournamentId': tournamentId,
          'playerId': playerId,
        },
      );
    }

    await loadPlayers(tournamentId);
  }
}

final tournamentPlayerProvider =
StateNotifierProvider<TournamentPlayerNotifier, List<int>>(
      (ref) => TournamentPlayerNotifier(),
);