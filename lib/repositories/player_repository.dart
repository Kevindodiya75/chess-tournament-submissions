import 'package:sqflite/sqflite.dart';

import '../core/database/database_helper.dart';
import '../core/constants/database_constants.dart';
import '../models/player.dart';

class PlayerRepository {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  Future<int> addPlayer(Player player) async {
    final Database db = await _databaseHelper.database;

    return await db.insert(
      DatabaseConstants.playerTable,
      player.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Player>> getPlayers() async {
    final Database db = await _databaseHelper.database;

    final List<Map<String, dynamic>> maps =
        await db.query(DatabaseConstants.playerTable);

    return maps.map((e) => Player.fromMap(e)).toList();
  }

  Future<Player?> getPlayerById(int id) async {
    final Database db = await _databaseHelper.database;

    final result = await db.query(
      DatabaseConstants.playerTable,
      where: '${DatabaseConstants.playerId} = ?',
      whereArgs: [id],
    );

    if (result.isEmpty) return null;

    return Player.fromMap(result.first);
  }

  Future<int> updatePlayer(Player player) async {
    final Database db = await _databaseHelper.database;

    return await db.update(
      DatabaseConstants.playerTable,
      player.toMap(),
      where: '${DatabaseConstants.playerId} = ?',
      whereArgs: [player.id],
    );
  }

  Future<int> deletePlayer(int id) async {
    final Database db = await _databaseHelper.database;

    return await db.delete(
      DatabaseConstants.playerTable,
      where: '${DatabaseConstants.playerId} = ?',
      whereArgs: [id],
    );
  }
}