class DatabaseConstants {
  DatabaseConstants._();

  // Database
  static const String databaseName = "chess_tournament.db";
  static const int databaseVersion = 1;

  // Tables
  static const String playerTable = "players";
  static const String tournamentTable = "tournaments";
  static const String matchTable = "matches";
  static const String tournamentPlayerTable = "tournament_players";

  // Player Columns
  static const String playerId = "id";
  static const String playerName = "name";
  static const String playerAge = "age";
  static const String playerRating = "rating";

  // Tournament Columns
  static const String tournamentId = "id";
  static const String tournamentName = "name";
  static const String tournamentLocation = "location";
  static const String tournamentDate = "date";

  // Match Columns
  static const String matchId = "id";
  static const String matchTournamentId = "tournament_id";
  static const String playerOneId = "player_one_id";
  static const String playerTwoId = "player_two_id";
  static const String winnerId = "winner_id";
  static const String round = "round";

  // Tournament_Player Columns
  static const String tpId = "id";
  static const String tpTournamentId = "tournament_id";
  static const String tpPlayerId = "player_id";
}