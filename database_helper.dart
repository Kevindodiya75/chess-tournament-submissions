import 'dart:math';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/player.dart';
import '../models/tournament.dart';
import '../models/tournament_player.dart';
import '../models/match_result.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();

    final path = join(dbPath, "chess_tournament.db");

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createTables,
    );
  }

  Future<void> _createTables(Database db, int version) async {

    await db.execute('''
      CREATE TABLE players(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        age INTEGER NOT NULL,
        country TEXT NOT NULL,
        rating INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tournaments(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        location TEXT NOT NULL,
        date TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tournament_players(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tournamentId INTEGER,
        playerId INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE match_results(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tournamentId INTEGER,
        player1Id INTEGER,
        player2Id INTEGER,
        winnerId INTEGER
      )
    ''');
  }

  //---------------------------------------------------------
  // PLAYER CRUD
  //---------------------------------------------------------

  Future<int> insertPlayer(Player player) async {
    final db = await database;
    return await db.insert(
      "players",
      player.toMap(),
    );
  }

  Future<List<Player>> getPlayers() async {
    final db = await database;

    final result = await db.query(
      "players",
      orderBy: "rating DESC",
    );

    return result.map((e) => Player.fromMap(e)).toList();
  }

  Future<int> updatePlayer(Player player) async {
    final db = await database;

    return await db.update(
      "players",
      player.toMap(),
      where: "id=?",
      whereArgs: [player.id],
    );
  }

  Future<int> deletePlayer(int id) async {
    final db = await database;

    return await db.delete(
      "players",
      where: "id=?",
      whereArgs: [id],
    );
  }

  //---------------------------------------------------------
  // TOURNAMENT CRUD
  //---------------------------------------------------------

  Future<int> insertTournament(Tournament tournament) async {
    final db = await database;

    return await db.insert(
      "tournaments",
      tournament.toMap(),
    );
  }

  Future<List<Tournament>> getTournaments() async {
    final db = await database;

    final result = await db.query(
      "tournaments",
      orderBy: "date",
    );

    return result.map((e) => Tournament.fromMap(e)).toList();
  }

  Future<int> updateTournament(Tournament tournament) async {
    final db = await database;

    return await db.update(
      "tournaments",
      tournament.toMap(),
      where: "id=?",
      whereArgs: [tournament.id],
    );
  }

  Future<int> deleteTournament(int id) async {
    final db = await database;

    await db.delete(
      "tournament_players",
      where: "tournamentId=?",
      whereArgs: [id],
    );

    await db.delete(
      "match_results",
      where: "tournamentId=?",
      whereArgs: [id],
    );

    return await db.delete(
      "tournaments",
      where: "id=?",
      whereArgs: [id],
    );
  }

  //---------------------------------------------------------
  // TOURNAMENT PLAYERS
  //---------------------------------------------------------

  Future<void> addPlayerToTournament(
    TournamentPlayer tournamentPlayer) async {

  final db = await database;

  final exists = await db.query(
    "tournament_players",
    where: "tournamentId=? AND playerId=?",
    whereArgs: [
      tournamentPlayer.tournamentId,
      tournamentPlayer.playerId,
    ],
  );

  if (exists.isEmpty) {
    await db.insert(
      "tournament_players",
      tournamentPlayer.toMap(),
    );
  }
}

  Future<void> removePlayerFromTournament(
      int tournamentId,
      int playerId,
      ) async {
    final db = await database;

    await db.delete(
      "tournament_players",
      where: "tournamentId=? AND playerId=?",
      whereArgs: [tournamentId, playerId],
    );
  }

  Future<List<Player>> getPlayersOfTournament(
      int tournamentId,
      ) async {
    final db = await database;

    final result = await db.rawQuery('''
      SELECT players.*
      FROM players
      INNER JOIN tournament_players
      ON players.id=tournament_players.playerId
      WHERE tournament_players.tournamentId=?
    ''', [tournamentId]);

    return result.map((e) => Player.fromMap(e)).toList();
  }

  Future<Player?> getPlayerById(int id) async {
  final db = await database;

  final result = await db.query(
    "players",
    where: "id=?",
    whereArgs: [id],
  );

  if (result.isEmpty) return null;

  return Player.fromMap(result.first);
}
Future<void> clearTournamentMatches(int tournamentId) async {
  final db = await database;

  await db.delete(
    "match_results",
    where: "tournamentId=?",
    whereArgs: [tournamentId],
  );
}

  //---------------------------------------------------------
  // MATCH SYSTEM
  //---------------------------------------------------------

  Future<List<MatchResult>> generateMatches(
    int tournamentId,
) async {
  final db = await database;

  // Remove previous matches
  await clearTournamentMatches(tournamentId);

  final players = await getPlayersOfTournament(tournamentId);

  if (players.length < 2) {
    return [];
  }

  // Shuffle players
  players.shuffle(Random());

  final List<MatchResult> generatedMatches = [];

  for (int i = 0; i < players.length; i += 2) {
    // Odd player gets a bye
    if (i == players.length - 1) {
      final byePlayer = players[i];

      final byeMatch = MatchResult(
        tournamentId: tournamentId,
        player1Id: byePlayer.id!,
        player2Id: 0,
        winnerId: byePlayer.id!,
      );

      final id = await db.insert(
        "match_results",
        byeMatch.toMap(),
      );

      generatedMatches.add(
        MatchResult(
          id: id,
          tournamentId: tournamentId,
          player1Id: byePlayer.id!,
          player2Id: 0,
          winnerId: byePlayer.id!,
        ),
      );

      break;
    }

    final player1 = players[i];
    final player2 = players[i + 1];

    final winner =
        Random().nextBool() ? player1 : player2;

    final match = MatchResult(
      tournamentId: tournamentId,
      player1Id: player1.id!,
      player2Id: player2.id!,
      winnerId: winner.id!,
    );

    final id = await db.insert(
      "match_results",
      match.toMap(),
    );

    generatedMatches.add(
      MatchResult(
        id: id,
        tournamentId: tournamentId,
        player1Id: player1.id!,
        player2Id: player2.id!,
        winnerId: winner.id!,
      ),
    );
  }

  return generatedMatches;
}

Future<List<MatchResult>> getMatches(int tournamentId) async {
  final db = await database;

  final result = await db.query(
    "match_results",
    where: "tournamentId = ?",
    whereArgs: [tournamentId],
    orderBy: "id ASC",
  );

  return result
      .map((e) => MatchResult.fromMap(e))
      .toList();
}

Future<int> getMatchCount(int tournamentId) async {
  final db = await database;

  final result = Sqflite.firstIntValue(
    await db.rawQuery(
      '''
      SELECT COUNT(*)
      FROM match_results
      WHERE tournamentId=?
      ''',
      [tournamentId],
    ),
  );

  return result ?? 0;
}

Future<bool> hasMatches(int tournamentId) async {
  return (await getMatchCount(tournamentId)) > 0;
}

Future<String> getPlayerName(int id) async {
  final player = await getPlayerById(id);

  return player?.name ?? "BYE";
}
  //---------------------------------------------------------
  // RANKINGS
  //---------------------------------------------------------

  Future<List<Map<String, dynamic>>> getRanking(
    int tournamentId,
) async {
  final db = await database;

  final result = await db.rawQuery('''
    SELECT
      p.id,
      p.name,
      p.country,
      p.rating,
      COUNT(m.winnerId) AS wins

    FROM tournament_players tp

    INNER JOIN players p
      ON tp.playerId = p.id

    LEFT JOIN match_results m
      ON p.id = m.winnerId
      AND m.tournamentId = tp.tournamentId

    WHERE tp.tournamentId = ?

    GROUP BY p.id

    ORDER BY wins DESC,
             p.rating DESC,
             p.name ASC
  ''', [tournamentId]);

  return result;
}
}