import '../../../../core/database/database_helper.dart';
import '../models/player_model.dart';

class PlayerRepository {
  final DatabaseHelper _dbHelper;

  PlayerRepository(this._dbHelper);

  // CREATE: Insert a new player into the database
  Future<int> insertPlayer(PlayerModel player) async {
    final db = await _dbHelper.database;
    return await db.insert(
      'players',
      player.toMap(),
    );
  }

  // READ: Fetch all players from the database
  Future<List<PlayerModel>> getAllPlayers() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('players', orderBy: 'name ASC');
    
    return List.generate(maps.length, (i) {
      return PlayerModel.fromMap(maps[i]);
    });
  }

  // UPDATE: Edit an existing player's details
  Future<int> updatePlayer(PlayerModel player) async {
    final db = await _dbHelper.database;
    return await db.update(
      'players',
      player.toMap(),
      where: 'id = ?',
      whereArgs: [player.id],
    );
  }

  // DELETE: Remove a player from the database
  Future<int> deletePlayer(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'players',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}