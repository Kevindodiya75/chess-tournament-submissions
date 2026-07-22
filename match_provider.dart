import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/database_helper.dart';
import '../models/match_result.dart';

final matchProvider =
    StateNotifierProvider<MatchNotifier, List<MatchResult>>(
  (ref) => MatchNotifier(),
);

class MatchNotifier extends StateNotifier<List<MatchResult>> {
  MatchNotifier() : super([]);

  final db = DatabaseHelper.instance;

  Future<void> generateMatches(int tournamentId) async {
    state = await db.generateMatches(tournamentId);
  }

  Future<void> loadMatches(int tournamentId) async {
    state = await db.getMatches(tournamentId);
  }

  Future<String> getPlayerName(int id) async {
    return db.getPlayerName(id);
  }

  Future<List<Map<String, dynamic>>> getRanking(
      int tournamentId) async {
    return db.getRanking(tournamentId);
  }
}