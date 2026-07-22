import '../constants/database_constants.dart';

class DatabaseTables {
  DatabaseTables._();

  static const String createPlayersTable = '''
  CREATE TABLE ${DatabaseConstants.playerTable}(
    ${DatabaseConstants.playerId} INTEGER PRIMARY KEY AUTOINCREMENT,
    ${DatabaseConstants.playerName} TEXT NOT NULL,
    ${DatabaseConstants.playerAge} INTEGER NOT NULL,
    ${DatabaseConstants.playerRating} INTEGER NOT NULL
  )
  ''';

  static const String createTournamentTable = '''
  CREATE TABLE ${DatabaseConstants.tournamentTable}(
    ${DatabaseConstants.tournamentId} INTEGER PRIMARY KEY AUTOINCREMENT,
    ${DatabaseConstants.tournamentName} TEXT NOT NULL,
    ${DatabaseConstants.tournamentLocation} TEXT NOT NULL,
    ${DatabaseConstants.tournamentDate} TEXT NOT NULL
  )
  ''';

  static const String createTournamentPlayerTable = '''
  CREATE TABLE ${DatabaseConstants.tournamentPlayerTable}(
    ${DatabaseConstants.tpId} INTEGER PRIMARY KEY AUTOINCREMENT,
    ${DatabaseConstants.tpTournamentId} INTEGER NOT NULL,
    ${DatabaseConstants.tpPlayerId} INTEGER NOT NULL
  )
  ''';

  static const String createMatchTable = '''
  CREATE TABLE ${DatabaseConstants.matchTable}(
    ${DatabaseConstants.matchId} INTEGER PRIMARY KEY AUTOINCREMENT,
    ${DatabaseConstants.matchTournamentId} INTEGER NOT NULL,
    ${DatabaseConstants.playerOneId} INTEGER NOT NULL,
    ${DatabaseConstants.playerTwoId} INTEGER NOT NULL,
    ${DatabaseConstants.winnerId} INTEGER NOT NULL,
    ${DatabaseConstants.round} INTEGER NOT NULL
  )
  ''';
}