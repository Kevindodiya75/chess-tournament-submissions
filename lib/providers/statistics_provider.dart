import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/database_helper.dart';

class StatisticsData {
  final int totalPlayers;
  final int totalTournaments;
  final int totalMatches;
  final List<Map<String, dynamic>> topPlayers;

  const StatisticsData({
    this.totalPlayers = 0,
    this.totalTournaments = 0,
    this.totalMatches = 0,
    this.topPlayers = const [],
  });
}

final statisticsProvider = FutureProvider.autoDispose<StatisticsData>((ref) async {
  final db = DatabaseHelper.instance;
  final totalPlayers = await db.countPlayers();
  final totalTournaments = await db.countTournaments();
  final totalMatches = await db.countCompletedMatches();
  final topPlayers = await db.getTopPlayersByWins(limit: 5);

  return StatisticsData(
    totalPlayers: totalPlayers,
    totalTournaments: totalTournaments,
    totalMatches: totalMatches,
    topPlayers: topPlayers,
  );
});
