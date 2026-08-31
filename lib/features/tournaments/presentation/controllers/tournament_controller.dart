import 'dart:async';
import 'package:chess_tournament_app/features/players/data/models/player_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/tournament_model.dart';
import '../../data/repositories/tournament_repository_provider.dart';

class TournamentController extends AsyncNotifier<List<TournamentModel>> {
  @override
  FutureOr<List<TournamentModel>> build() async {
    return _fetchTournaments();
  }

  Future<List<TournamentModel>> _fetchTournaments() async {
    return await ref.read(tournamentRepositoryProvider).getAllTournaments();
  }

  Future<void> addTournament(String title, String description) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final newRepo = ref.read(tournamentRepositoryProvider);
      await newRepo.insertTournament(TournamentModel(title: title, description: description));
      return _fetchTournaments();
    });
  }

  Future<void> editTournament(TournamentModel updated) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref.read(tournamentRepositoryProvider).updateTournament(updated);
      return _fetchTournaments();
    });
  }

  Future<void> removeTournament(int id) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await ref.read(tournamentRepositoryProvider).deleteTournament(id);
      return _fetchTournaments();
    });
  }
}

final tournamentControllerProvider =
    AsyncNotifierProvider<TournamentController, List<TournamentModel>>(() {
  return TournamentController();
});
// Auto-fetches or refreshes the list of players inside a single tournament view
final playersInTournamentProvider = FutureProvider.family<List<PlayerModel>, int>((ref, tournamentId) async {
  final repo = ref.read(tournamentRepositoryProvider);
  return await repo.getPlayersInTournament(tournamentId);
});