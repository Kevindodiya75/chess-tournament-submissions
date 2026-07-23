import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Single source of truth for the SQLite database.
/// Tables:
///  - players            : master list of players (saved locally, reusable)
///  - tournaments         : each tournament, recent/archived flag
///  - tournament_players  : which players joined which tournament + their W/L/points
///  - matches             : every match ever generated, grouped by round
class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'chess_tournament_manager.db');

    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE players (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            elo INTEGER NOT NULL DEFAULT 900,
            birth TEXT,
            phone TEXT,
            address TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE tournaments (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            createdDate TEXT NOT NULL,
            isArchived INTEGER NOT NULL DEFAULT 0,
            isCompleted INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE tournament_players (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            tournamentId INTEGER NOT NULL,
            playerId INTEGER NOT NULL,
            wins INTEGER NOT NULL DEFAULT 0,
            losses INTEGER NOT NULL DEFAULT 0,
            points INTEGER NOT NULL DEFAULT 0,
            FOREIGN KEY (tournamentId) REFERENCES tournaments (id) ON DELETE CASCADE,
            FOREIGN KEY (playerId) REFERENCES players (id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE matches (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            tournamentId INTEGER NOT NULL,
            round INTEGER NOT NULL,
            player1Id INTEGER NOT NULL,
            player2Id INTEGER,
            winnerId INTEGER,
            isCompleted INTEGER NOT NULL DEFAULT 0,
            FOREIGN KEY (tournamentId) REFERENCES tournaments (id) ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  // -------------------- PLAYERS (CRUD) --------------------

  Future<int> insertPlayer(Map<String, dynamic> player) async {
    final db = await database;
    final map = Map<String, dynamic>.from(player)..remove('id');
    return db.insert('players', map);
  }

  Future<List<Map<String, dynamic>>> getPlayers() async {
    final db = await database;
    return db.query('players', orderBy: 'name ASC');
  }

  Future<int> updatePlayer(Map<String, dynamic> player) async {
    final db = await database;
    return db.update('players', player, where: 'id = ?', whereArgs: [player['id']]);
  }

  Future<int> deletePlayer(int id) async {
    final db = await database;
    return db.delete('players', where: 'id = ?', whereArgs: [id]);
  }

  // -------------------- TOURNAMENTS (CRUD) --------------------

  Future<int> insertTournament(Map<String, dynamic> tournament) async {
    final db = await database;
    final map = Map<String, dynamic>.from(tournament)..remove('id');
    return db.insert('tournaments', map);
  }

  Future<List<Map<String, dynamic>>> getTournaments({required bool archived}) async {
    final db = await database;
    return db.query(
      'tournaments',
      where: 'isArchived = ?',
      whereArgs: [archived ? 1 : 0],
      orderBy: 'id DESC',
    );
  }

  Future<int> updateTournament(Map<String, dynamic> tournament) async {
    final db = await database;
    return db.update('tournaments', tournament, where: 'id = ?', whereArgs: [tournament['id']]);
  }

  Future<int> deleteTournament(int id) async {
    final db = await database;
    return db.delete('tournaments', where: 'id = ?', whereArgs: [id]);
  }

  // -------------------- TOURNAMENT <-> PLAYERS --------------------

  Future<int> addPlayerToTournament(int tournamentId, int playerId) async {
    final db = await database;
    return db.insert('tournament_players', {
      'tournamentId': tournamentId,
      'playerId': playerId,
      'wins': 0,
      'losses': 0,
      'points': 0,
    });
  }

  Future<int> removePlayerFromTournament(int tournamentId, int playerId) async {
    final db = await database;
    return db.delete(
      'tournament_players',
      where: 'tournamentId = ? AND playerId = ?',
      whereArgs: [tournamentId, playerId],
    );
  }

  /// Returns tournament_players joined with player name/elo, sorted by points.
  Future<List<Map<String, dynamic>>> getTournamentPlayers(int tournamentId) async {
    final db = await database;
    return db.rawQuery('''
      SELECT tp.*, p.name as playerName, p.elo as playerElo
      FROM tournament_players tp
      INNER JOIN players p ON tp.playerId = p.id
      WHERE tp.tournamentId = ?
      ORDER BY tp.points DESC, tp.wins DESC
    ''', [tournamentId]);
  }

  Future<int> updateTournamentPlayerStats(
    int id, {
    required int wins,
    required int losses,
    required int points,
  }) async {
    final db = await database;
    return db.update(
      'tournament_players',
      {'wins': wins, 'losses': losses, 'points': points},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // -------------------- MATCHES --------------------

  Future<int> insertMatch(Map<String, dynamic> match) async {
    final db = await database;
    final map = Map<String, dynamic>.from(match)..remove('id');
    return db.insert('matches', map);
  }

  Future<List<Map<String, dynamic>>> getMatches(int tournamentId) async {
    final db = await database;
    return db.query(
      'matches',
      where: 'tournamentId = ?',
      whereArgs: [tournamentId],
      orderBy: 'round ASC, id ASC',
    );
  }

  Future<int> getMaxRound(int tournamentId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT MAX(round) as maxRound FROM matches WHERE tournamentId = ?',
      [tournamentId],
    );
    return (result.first['maxRound'] as int?) ?? 0;
  }

  // -------------------- STATISTICS --------------------

  Future<int> countPlayers() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM players');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> countTournaments() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM tournaments');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> countCompletedMatches() async {
    final db = await database;
    final result =
        await db.rawQuery('SELECT COUNT(*) as count FROM matches WHERE isCompleted = 1');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<Map<String, dynamic>>> getTopPlayersByWins({int limit = 10}) async {
    final db = await database;
    return db.rawQuery('''
      SELECT p.id, p.name, p.elo,
             COALESCE(SUM(tp.wins), 0) as totalWins,
             COALESCE(SUM(tp.losses), 0) as totalLosses
      FROM players p
      INNER JOIN tournament_players tp ON tp.playerId = p.id
      GROUP BY p.id
      ORDER BY totalWins DESC
      LIMIT ?
    ''', [limit]);
  }
}
