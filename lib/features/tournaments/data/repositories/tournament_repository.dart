import 'package:sqflite/sqflite.dart';

import '../../../../core/database/database_helper.dart';
import '../../../players/data/models/player_model.dart';
import '../models/tournament_model.dart';

class TournamentRepository {
  final DatabaseHelper _dbHelper;

  TournamentRepository(this._dbHelper);

  // Tournament CRUD Operations
  Future<int> insertTournament(TournamentModel tournament) async {
    final db = await _dbHelper.database;
    return await db.insert('tournaments', tournament.toMap());
  }

  Future<List<TournamentModel>> getAllTournaments() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('tournaments', orderBy: 'id DESC');
    return List.generate(maps.length, (i) => TournamentModel.fromMap(maps[i]));
  }

  Future<int> updateTournament(TournamentModel tournament) async {
    final db = await _dbHelper.database;
    return await db.update(
      'tournaments',
      tournament.toMap(),
      where: 'id = ?',
      whereArgs: [tournament.id],
    );
  }

  Future<int> deleteTournament(int id) async {
    final db = await _dbHelper.database;
    return await db.delete('tournaments', where: 'id = ?', whereArgs: [id]);
  }

  // --- Many-to-Many Relationship Handling ---

  // Add a player to a specific tournament
  Future<void> addPlayerToTournament(int tournamentId, int playerId) async {
    final db = await _dbHelper.database;
    await db.insert(
      'tournament_players',
      {
        'tournament_id': tournamentId,
        'player_id': playerId,
        'score': 0.0,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore, // Prevent duplicate sign-ups
    );
  }

  // Fetch all players enrolled in a single tournament
  Future<List<PlayerModel>> getPlayersInTournament(int tournamentId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> results = await db.rawQuery('''
      SELECT p.* FROM players p
      INNER JOIN tournament_players tp ON p.id = tp.player_id
      WHERE tp.tournament_id = ?
    ''', [tournamentId]);

    return List.generate(results.length, (i) => PlayerModel.fromMap(results[i]));
  }
}