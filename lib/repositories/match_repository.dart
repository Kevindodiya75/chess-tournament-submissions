import 'package:sqflite/sqflite.dart';

import '../core/constants/database_constants.dart';
import '../core/database/database_helper.dart';
import '../models/match.dart';

class MatchRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<int> saveMatch(MatchModel match) async {
    final db = await _databaseHelper.database;

    return await db.insert(
      DatabaseConstants.matchTable,
      match.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<MatchModel>> getMatches() async {
    final db = await _databaseHelper.database;

    final maps = await db.query(DatabaseConstants.matchTable);

    return maps.map((e) => MatchModel.fromMap(e)).toList();
  }

  Future<List<MatchModel>> getTournamentMatches(int tournamentId) async {
    final db = await _databaseHelper.database;

    final maps = await db.query(
      DatabaseConstants.matchTable,
      where: '${DatabaseConstants.matchTournamentId} = ?',
      whereArgs: [tournamentId],
    );

    return maps.map((e) => MatchModel.fromMap(e)).toList();
  }

  Future<void> deleteAllMatches() async {
    final db = await _databaseHelper.database;

    await db.delete(DatabaseConstants.matchTable);
  }
}