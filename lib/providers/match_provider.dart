import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';

class MatchNotifier extends StateNotifier<List<Map<String, dynamic>>> {
  MatchNotifier() : super([]);

  Future<void> generateMatches(int tournamentId) async {
    final db = await DatabaseHelper.instance.database;

    // Remove old matches
    await db.delete(
      'matches',
      where: 'tournamentId=?',
      whereArgs: [tournamentId],
    );

    // Get tournament players
    final players = await db.query(
      'tournament_players',
      where: 'tournamentId=?',
      whereArgs: [tournamentId],
    );

    final ids = players.map((e) => e['playerId'] as int).toList();

    ids.shuffle();

    final random = Random();

    for (int i = 0; i < ids.length - 1; i += 2) {
      int player1 = ids[i];
      int player2 = ids[i + 1];

      int winner = random.nextBool() ? player1 : player2;

      await db.insert(
        'matches',
        {
          'tournamentId': tournamentId,
          'player1Id': player1,
          'player2Id': player2,
          'winnerId': winner,
          'round': 1,
        },
      );
    }

    await loadMatches(tournamentId);
  }

  Future<void> loadMatches(int tournamentId) async {
    final db = await DatabaseHelper.instance.database;

    state = await db.query(
      'matches',
      where: 'tournamentId=?',
      whereArgs: [tournamentId],
    );
  }
}

final matchProvider =
StateNotifierProvider<MatchNotifier, List<Map<String, dynamic>>>(
        (ref) => MatchNotifier());