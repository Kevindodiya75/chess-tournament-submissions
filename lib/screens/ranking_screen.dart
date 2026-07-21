import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/player.dart';
import '../models/match.dart';

class RankingScreen extends StatefulWidget {
  const RankingScreen({super.key});
  
  @override
  State<RankingScreen> createState() => _RankingScreenState();
}
class _RankingScreenState extends State<RankingScreen> {
  List<Player> players = [];
  List<MatchResult> matches = [];
  List<Map<String, dynamic>> rankings = [];

  @override
  void initState() {
    super.initState();
    loadRanking();
  }

  Future<void> loadRanking() async {
    players = await DatabaseHelper.instance.getPlayers();
    matches = await DatabaseHelper.instance.getMatches();

    rankings.clear();

    for (var player in players) {
      int wins = matches.where((match) => match.winner == player.id).length;

      rankings.add({
        "player": player,
        "wins": wins,
      });
    }

    rankings.sort((a, b) => b["wins"].compareTo(a["wins"]));

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Player Rankings"),
      ),
      body: rankings.isEmpty
          ? const Center(
              child: Text("No Ranking Available"),
            )
          : ListView.builder(
              itemCount: rankings.length,
              itemBuilder: (context, index) {
                Player player = rankings[index]["player"];
                int wins = rankings[index]["wins"];

                String medal = "";

                if (index == 0) {
                  medal = "🥇";
                } else if (index == 1) {
                  medal = "🥈";
                } else if (index == 2) {
                  medal = "🥉";
                }

                return Card(
                  elevation: 4,
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(
                        index == 0
                            ? "🥇"
                            : index == 1
                                ? "🥈"
                                : index == 2
                                    ? "🥉"
                                    : "${index + 1}",
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                    title: Text(
                      player.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    subtitle: Text(
                      "Wins : $wins",
                    ),
                  ),
                );
              },
            ),
    );
  }
}
