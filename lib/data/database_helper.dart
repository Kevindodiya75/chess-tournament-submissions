import 'dart:math';

import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/game_match.dart';
import '../models/player.dart';
import '../models/player_ranking.dart';
import '../models/tournament.dart';

// DatabaseHelper is the single place that talks to the SQLite database.
// It creates the tables and holds all the read and write methods.
class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  Database? _database;

  // Return the open database, creating it the first time it is needed.
  Future<Database> get database async {
    _database ??= await _open();
    return _database!;
  }

  Future<Database> _open() async {
    final databasesPath = await getDatabasesPath();
    final fullPath = path.join(databasesPath, 'chess_tournament.db');

    return openDatabase(
      fullPath,
      version: 1,
      onConfigure: (db) async {
        // Turn on foreign keys so deleting a tournament also cleans up its data.
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createTables,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE players (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tournaments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending'
      )
    ''');

    // Links players to the tournaments they take part in.
    await db.execute('''
      CREATE TABLE tournament_players (
        tournament_id INTEGER NOT NULL,
        player_id INTEGER NOT NULL,
        PRIMARY KEY (tournament_id, player_id),
        FOREIGN KEY (tournament_id) REFERENCES tournaments (id) ON DELETE CASCADE,
        FOREIGN KEY (player_id) REFERENCES players (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE matches (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tournament_id INTEGER NOT NULL,
        player_one_id INTEGER NOT NULL,
        player_two_id INTEGER NOT NULL,
        winner_id INTEGER NOT NULL,
        FOREIGN KEY (tournament_id) REFERENCES tournaments (id) ON DELETE CASCADE
      )
    ''');
  }

  // --- Player CRUD ---

  Future<int> insertPlayer(Player player) async {
    final db = await database;
    return db.insert('players', player.toMap());
  }

  Future<List<Player>> getPlayers() async {
    final db = await database;
    final rows = await db.query('players', orderBy: 'name ASC');
    return rows.map(Player.fromMap).toList();
  }

  Future<int> updatePlayer(Player player) async {
    final db = await database;
    return db.update(
      'players',
      player.toMap(),
      where: 'id = ?',
      whereArgs: [player.id],
    );
  }

  Future<int> deletePlayer(int id) async {
    final db = await database;
    return db.delete('players', where: 'id = ?', whereArgs: [id]);
  }

  // --- Tournament CRUD ---

  Future<int> insertTournament(Tournament tournament) async {
    final db = await database;
    return db.insert('tournaments', tournament.toMap());
  }

  Future<List<Tournament>> getTournaments() async {
    final db = await database;
    final rows = await db.query('tournaments', orderBy: 'id DESC');
    return rows.map(Tournament.fromMap).toList();
  }

  Future<int> updateTournament(Tournament tournament) async {
    final db = await database;
    return db.update(
      'tournaments',
      tournament.toMap(),
      where: 'id = ?',
      whereArgs: [tournament.id],
    );
  }

  Future<int> deleteTournament(int id) async {
    final db = await database;
    return db.delete('tournaments', where: 'id = ?', whereArgs: [id]);
  }

  // --- Players inside a tournament ---

  Future<void> addPlayerToTournament(int tournamentId, int playerId) async {
    final db = await database;
    await db.insert(
      'tournament_players',
      {'tournament_id': tournamentId, 'player_id': playerId},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> removePlayerFromTournament(int tournamentId, int playerId) async {
    final db = await database;
    await db.delete(
      'tournament_players',
      where: 'tournament_id = ? AND player_id = ?',
      whereArgs: [tournamentId, playerId],
    );
  }

  Future<List<Player>> getPlayersInTournament(int tournamentId) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT players.*
      FROM players
      JOIN tournament_players ON players.id = tournament_players.player_id
      WHERE tournament_players.tournament_id = ?
      ORDER BY players.name ASC
    ''', [tournamentId]);
    return rows.map(Player.fromMap).toList();
  }

  // --- Matches ---

  Future<List<GameMatch>> getMatches(int tournamentId) async {
    final db = await database;
    final rows = await db.query(
      'matches',
      where: 'tournament_id = ?',
      whereArgs: [tournamentId],
      orderBy: 'id ASC',
    );
    return rows.map(GameMatch.fromMap).toList();
  }

  // The random match system.
  // Every pair of players meets once. For each match a winner is chosen at
  // random. Old matches are cleared first so the tournament can be replayed.
  Future<void> generateRandomMatches(int tournamentId) async {
    final db = await database;
    final players = await getPlayersInTournament(tournamentId);

    if (players.length < 2) {
      throw Exception('A tournament needs at least two players.');
    }

    final random = Random();

    // Shuffle so the pairing order is random each time.
    final shuffled = List<Player>.from(players)..shuffle(random);

    await db.transaction((txn) async {
      // Remove any previous matches for this tournament.
      await txn.delete(
        'matches',
        where: 'tournament_id = ?',
        whereArgs: [tournamentId],
      );

      // Pair every player with every other player exactly once.
      for (var i = 0; i < shuffled.length; i++) {
        for (var j = i + 1; j < shuffled.length; j++) {
          final playerOne = shuffled[i];
          final playerTwo = shuffled[j];

          // Randomly pick the winner of this match.
          final winner = random.nextBool() ? playerOne : playerTwo;

          final match = GameMatch(
            tournamentId: tournamentId,
            playerOneId: playerOne.id!,
            playerTwoId: playerTwo.id!,
            winnerId: winner.id!,
          );
          await txn.insert('matches', match.toMap());
        }
      }

      // Mark the tournament as completed.
      await txn.update(
        'tournaments',
        {'status': 'completed'},
        where: 'id = ?',
        whereArgs: [tournamentId],
      );
    });
  }

  // --- Rankings ---

  // Count how many matches each player won and order them from most wins to
  // least. This produces the final 1st, 2nd and 3rd place list.
  Future<List<PlayerRanking>> getRankings(int tournamentId) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT
        players.id AS player_id,
        players.name AS player_name,
        COUNT(matches.winner_id) AS wins
      FROM tournament_players
      JOIN players ON players.id = tournament_players.player_id
      LEFT JOIN matches
        ON matches.winner_id = players.id
        AND matches.tournament_id = tournament_players.tournament_id
      WHERE tournament_players.tournament_id = ?
      GROUP BY players.id
      ORDER BY wins DESC, players.name ASC
    ''', [tournamentId]);

    return rows.map((row) {
      return PlayerRanking(
        playerId: row['player_id'] as int,
        playerName: row['player_name'] as String,
        wins: row['wins'] as int,
      );
    }).toList();
  }
}
