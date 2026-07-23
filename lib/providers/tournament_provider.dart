import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/database_helper.dart';
import '../models/tournament.dart';

class TournamentNotifier extends StateNotifier<List<Tournament>> {
  TournamentNotifier() : super([]) {
    loadTournaments(archived: false);
  }

  final _db = DatabaseHelper.instance;
  bool _showArchived = false;

  Future<void> loadTournaments({bool? archived}) async {
    _showArchived = archived ?? _showArchived;
    final maps = await _db.getTournaments(archived: _showArchived);
    state = maps.map((m) => Tournament.fromMap(m)).toList();
  }

  Future<int> addTournament(Tournament tournament) async {
    final id = await _db.insertTournament(tournament.toMap());
    await loadTournaments();
    return id;
  }

  Future<void> updateTournament(Tournament tournament) async {
    await _db.updateTournament(tournament.toMap());
    await loadTournaments();
  }

  Future<void> archiveTournament(Tournament tournament, bool archive) async {
    await _db.updateTournament(tournament.copyWith(isArchived: archive).toMap());
    await loadTournaments();
  }

  Future<void> deleteTournament(int id) async {
    await _db.deleteTournament(id);
    await loadTournaments();
  }
}

final tournamentListProvider = StateNotifierProvider<TournamentNotifier, List<Tournament>>((ref) {
  return TournamentNotifier();
});
