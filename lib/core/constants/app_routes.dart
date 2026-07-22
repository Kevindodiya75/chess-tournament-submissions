class AppRoutes {
  AppRoutes._();

  // Splash & Home
  static const splash = "/";
  static const home = "/home";

  // Player
  static const playerList = "/players";
  static const addPlayer = "/players/add";
  static const editPlayer = "/players/edit";
  static const playerDetails = "/players/details";

  // Tournament
  static const tournamentList = "/tournaments";
  static const addTournament = "/tournaments/add";
  static const editTournament = "/tournaments/edit";
  static const tournamentDetails = "/tournaments/details";
  static const addPlayers = "/tournaments/add-players";

  // Matches
  static const generateMatch = "/matches/generate";
  static const matchHistory = "/matches/history";
  static const matchResult = "/matches/generate/result";

  // Ranking
  static const ranking = "/ranking";
}