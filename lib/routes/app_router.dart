import 'package:go_router/go_router.dart';

import '../core/constants/app_routes.dart';

// Models
import '../models/player.dart';
import '../models/tournament.dart';
import '../models/match.dart';

// Splash & Home
import '../features/splash/splash_screen.dart';
import '../features/home/home_screen.dart';

// Player Screens
import '../features/players/screens/player_list_screen.dart';
import '../features/players/screens/add_player_screen.dart';
import '../features/players/screens/edit_player_screen.dart';
import '../features/players/screens/player_details_screen.dart';

// Tournament Screens
import '../features/tournaments/screens/tournament_list_screen.dart';
import '../features/tournaments/screens/add_tournament_screen.dart';
import '../features/tournaments/screens/edit_tournament_screen.dart';
import '../features/tournaments/screens/tournament_details_screen.dart';
import '../features/tournaments/screens/add_players_screen.dart';

// Match Screens
import '../features/matches/screens/generate_match_screen.dart';
import '../features/matches/screens/match_history_screen.dart';
import '../features/matches/screens/match_result_screen.dart';

// Ranking Screen
import '../features/rankings/screens/ranking_screen.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    debugLogDiagnostics: true,
    initialLocation: AppRoutes.splash,
    routes: [
      // ---------------- Splash ----------------
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),

      // ---------------- Home ----------------
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),

      // ======================================================
      // PLAYER ROUTES (Nested Structure)
      // ======================================================
      GoRoute(
        path: AppRoutes.playerList,
        builder: (context, state) => const PlayerListScreen(),
        routes: [
          GoRoute(
            path: 'add', // Resolves to /players/add
            builder: (context, state) => const AddPlayerScreen(),
          ),
          GoRoute(
            path: 'edit', // Resolves to /players/edit
            builder: (context, state) {
              final player = state.extra as Player;
              return EditPlayerScreen(player: player);
            },
          ),
          GoRoute(
            path: 'details', // Resolves to /players/details
            builder: (context, state) {
              final player = state.extra as Player;
              return PlayerDetailsScreen(player: player);
            },
          ),
        ],
      ),

      // ======================================================
      // TOURNAMENT ROUTES (Nested Structure)
      // ======================================================
      GoRoute(
        path: AppRoutes.tournamentList,
        builder: (context, state) => const TournamentListScreen(),
        routes: [
          GoRoute(
            path: 'add', // Resolves to /tournaments/add
            builder: (context, state) => const AddTournamentScreen(),
          ),
          GoRoute(
            path: 'edit', // Resolves to /tournaments/edit
            builder: (context, state) {
              final tournament = state.extra as Tournament;
              return EditTournamentScreen(tournament: tournament);
            },
          ),
          GoRoute(
            path: 'details', // Resolves to /tournaments/details
            builder: (context, state) {
              final tournament = state.extra as Tournament;
              return TournamentDetailsScreen(tournament: tournament);
            },
          ),
          GoRoute(
            path: 'add-players', // Resolves to /tournaments/add-players
            builder: (context, state) {
              final tournament = state.extra as Tournament;
              return AddPlayersScreen(tournament: tournament);
            },
          ),
        ],
      ),

      // ======================================================
      // MATCH ROUTES (Nested Structure)
      // ======================================================
      GoRoute(
        path: AppRoutes.generateMatch,
        builder: (context, state) => const GenerateMatchScreen(),
        routes: [
          GoRoute(
            path: 'result', // Resolves to /matches/generate/result
            builder: (context, state) {
              final matches = state.extra as List<MatchModel>;
              return MatchResultScreen(matches: matches);
            },
          ),
        ],
      ),

      GoRoute(
        path: AppRoutes.matchHistory,
        builder: (context, state) => const MatchHistoryScreen(),
      ),

      // ======================================================
      // RANKING ROUTE
      // ======================================================
      GoRoute(
        path: AppRoutes.ranking,
        builder: (context, state) => const RankingScreen(),
      ),
    ],
  );
}