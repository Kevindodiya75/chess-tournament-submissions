import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/tournament.dart';

class TournamentNotifier extends StateNotifier<List<Tournament>> {
  TournamentNotifier() : super([]) {
    loadTournaments();
  }

  Future<void> loadTournaments() async {
    final Database db = await DatabaseHelper.instance.database;

    final maps = await db.query(
      'tournaments',
      orderBy: 'id DESC',
    );

    state = maps.map((e) => Tournament.fromMap(e)).toList();
  }

  Future<void> addTournament(Tournament tournament) async {
    final Database db = await DatabaseHelper.instance.database;

    await db.insert(
      'tournaments',
      tournament.toMap(),
    );

    await loadTournaments();
  }

  Future<void> updateTournament(Tournament tournament) async {
    final Database db = await DatabaseHelper.instance.database;

    await db.update(
      'tournaments',
      tournament.toMap(),
      where: 'id=?',
      whereArgs: [tournament.id],
    );

    await loadTournaments();
  }

  Future<void> deleteTournament(int id) async {
    final Database db = await DatabaseHelper.instance.database;

    await db.delete(
      'tournaments',
      where: 'id=?',
      whereArgs: [id],
    );

    await loadTournaments();
  }
}

final tournamentProvider =
StateNotifierProvider<TournamentNotifier, List<Tournament>>(
      (ref) => TournamentNotifier(),
);