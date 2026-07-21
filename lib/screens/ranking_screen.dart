import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/tournament.dart';
import '../providers/player_provider.dart';

class RankingScreen extends ConsumerStatefulWidget {
  final Tournament tournament;

  const RankingScreen({
    super.key,
    required this.tournament,
  });

  @override
  ConsumerState<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends ConsumerState<RankingScreen> {
  List<Map<String, dynamic>> rankings = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadRankings();
  }

  Future<void> loadRankings() async {
    final Database db = await DatabaseHelper.instance.database;

    final matches = await db.query(
      'matches',
      where: 'tournamentId = ?',
      whereArgs: [widget.tournament.id],
    );

    Map<int, int> wins = {};

    for (var match in matches) {
      final winner = match['winnerId'] as int;
      wins[winner] = (wins[winner] ?? 0) + 1;
    }

    List<Map<String, dynamic>> result = wins.entries.map((e) {
      return {
        'playerId': e.key,
        'wins': e.value,
      };
    }).toList();

    result.sort((a, b) => b['wins'].compareTo(a['wins']));

    if (mounted) {
      setState(() {
        rankings = result;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final players = ref.watch(playerProvider);

    String getPlayerName(int id) {
      try {
        return players.firstWhere((p) => p.id == id).name;
      } catch (_) {
        return "Unknown";
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.tournament.name} Rankings"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : rankings.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.emoji_events_outlined,
              size: 80,
              color: Colors.grey,
            ),
            SizedBox(height: 15),
            Text(
              "No Rankings Available",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              "Generate matches first.",
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: rankings.length > 3 ? 3 : rankings.length,
        itemBuilder: (context, index) {
          final player = rankings[index];

          String medal = "";
          String place = "";
          Color color;

          switch (index) {
            case 0:
              medal = "🥇";
              place = "1st Place";
              color = Colors.amber;
              break;
            case 1:
              medal = "🥈";
              place = "2nd Place";
              color = Colors.grey;
              break;
            default:
              medal = "🥉";
              place = "3rd Place";
              color = Colors.brown;
          }

          return Card(
            elevation: 5,
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                radius: 28,
                backgroundColor: color.withOpacity(0.2),
                child: Text(
                  medal,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
              title: Text(
                getPlayerName(player['playerId']),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  "$place • ${player['wins']} Win(s)",
                  style: const TextStyle(fontSize: 15),
                ),
              ),
              trailing: Icon(
                Icons.emoji_events,
                color: color,
                size: 30,
              ),
            ),
          );
        },
      ),
    );
  }
}