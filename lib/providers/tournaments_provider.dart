import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database_helper.dart';
import '../models/tournament.dart';

// Holds the list of all tournaments and the actions to change it.
class TournamentsNotifier extends AsyncNotifier<List<Tournament>> {
  DatabaseHelper get _db => DatabaseHelper.instance;

  @override
  Future<List<Tournament>> build() {
    return _db.getTournaments();
  }

  Future<void> _reload() async {
    state = await AsyncValue.guard(_db.getTournaments);
  }

  Future<void> addTournament(String name) async {
    await _db.insertTournament(Tournament(name: name));
    await _reload();
  }

  Future<void> renameTournament(Tournament tournament, String newName) async {
    await _db.updateTournament(
      Tournament(
        id: tournament.id,
        name: newName,
        status: tournament.status,
      ),
    );
    await _reload();
  }

  Future<void> deleteTournament(int id) async {
    await _db.deleteTournament(id);
    await _reload();
  }

  // Called after matches are generated so the status ("completed") refreshes.
  Future<void> refresh() => _reload();
}

final tournamentsProvider =
    AsyncNotifierProvider<TournamentsNotifier, List<Tournament>>(
  TournamentsNotifier.new,
);
