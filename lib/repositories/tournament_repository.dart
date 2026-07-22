import 'package:sqflite/sqflite.dart';

import '../core/constants/database_constants.dart';
import '../core/database/database_helper.dart';
import '../models/tournament.dart';
import '../models/tournament_player.dart';

class TournamentRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<int> addTournament(Tournament tournament) async {
    final db = await _databaseHelper.database;

    return await db.insert(
      DatabaseConstants.tournamentTable,
      tournament.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Tournament>> getTournaments() async {
    final db = await _databaseHelper.database;

    final maps = await db.query(
      DatabaseConstants.tournamentTable,
    );

    return maps.map((e) => Tournament.fromMap(e)).toList();
  }

  Future<int> updateTournament(
    Tournament tournament,
  ) async {
    final db = await _databaseHelper.database;

    return await db.update(
      DatabaseConstants.tournamentTable,
      tournament.toMap(),
      where: '${DatabaseConstants.tournamentId} = ?',
      whereArgs: [tournament.id],
    );
  }

  Future<int> deleteTournament(int id) async {
    final db = await _databaseHelper.database;

    return await db.delete(
      DatabaseConstants.tournamentTable,
      where: '${DatabaseConstants.tournamentId} = ?',
      whereArgs: [id],
    );
  }

  Future<void> addPlayerToTournament(
    TournamentPlayer tournamentPlayer,
  ) async {
    final db = await _databaseHelper.database;

    await db.insert(
      DatabaseConstants.tournamentPlayerTable,
      tournamentPlayer.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<int>> getPlayerIds(
    int tournamentId,
  ) async {
    final db = await _databaseHelper.database;

    final result = await db.query(
      DatabaseConstants.tournamentPlayerTable,
      where: '${DatabaseConstants.tpTournamentId} = ?',
      whereArgs: [tournamentId],
    );

    return result
        .map(
          (e) =>
              e[DatabaseConstants.tpPlayerId] as int,
        )
        .toList();
  }

  Future<void> removePlayerFromTournament(
    int tournamentId,
  ) async {
    final db = await _databaseHelper.database;

    await db.delete(
      DatabaseConstants.tournamentPlayerTable,
      where:
          '${DatabaseConstants.tpTournamentId} = ?',
      whereArgs: [tournamentId],
    );
  }
}