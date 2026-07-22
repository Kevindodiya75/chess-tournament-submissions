import 'package:flutter/material.dart';

import 'player_screen.dart';
import 'tournament_screen.dart';
import 'match_screen.dart';
import 'ranking_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Widget buildCard(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap,
    Color color,
  ) {
    return Card(
      elevation: 5,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 150,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 50,
                  color: color,
                ),
                const SizedBox(height: 15),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Chess Tournament"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          children: [

            buildCard(
              context,
              Icons.people,
              "Players",
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PlayerScreen(),
                  ),
                );
              },
              Colors.blue,
            ),

            buildCard(
              context,
              Icons.emoji_events,
              "Tournament",
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TournamentScreen(),
                  ),
                );
              },
              Colors.green,
            ),

            buildCard(
              context,
              Icons.shuffle,
              "Generate Match",
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MatchScreen(),
                  ),
                );
              },
              Colors.deepPurple,
            ),

            buildCard(
              context,
              Icons.leaderboard,
              "Ranking",
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RankingScreen(),
                  ),
                );
              },
              Colors.orange,
            ),
          ],
        ),
      ),
    );
  }
}