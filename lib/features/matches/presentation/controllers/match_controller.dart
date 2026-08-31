import 'dart:async';
import 'package:chess_tournament_app/features/matches/data/models/match_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/match_repository_provider.dart';

class MatchController extends FamilyAsyncNotifier<List<MatchModel>, int> {
  @override
  FutureOr<List<MatchModel>> build(int arg) async {
    return _fetchMatches();
  }

  Future<List<MatchModel>> _fetchMatches() async {
    return await ref.read(matchRepositoryProvider).getMatchesForTournament(arg);
  }

  Future<void> pairPlayers() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref.read(matchRepositoryProvider).generateRandomMatches(arg);
      ref.invalidate(standingsProvider(arg)); // Reset leaderboard view cache
      return _fetchMatches();
    });
  }

  Future<void> runSimulation() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref.read(matchRepositoryProvider).simulateMatchesRandomly(arg);
      ref.invalidate(standingsProvider(arg)); // Refresh podium positions
      return _fetchMatches();
    });
  }
}

// Controller tracking match records for a single dynamic tournament target ID
final matchControllerProvider = AsyncNotifierProvider.family<MatchController, List<MatchModel>, int>(() {
  return MatchController();
});

// Standing Provider mapping performance boards
final standingsProvider = FutureProvider.family<List<Map<String, dynamic>>, int>((ref, tournamentId) async {
  return await ref.read(matchRepositoryProvider).getTournamentStandings(tournamentId);
});