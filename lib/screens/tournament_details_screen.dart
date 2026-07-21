import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/tournament.dart';
import 'manage_players_screen.dart';
import 'match_screen.dart';
import 'ranking_screen.dart';

class TournamentDetailsScreen extends StatefulWidget {
  final Tournament tournament;

  const TournamentDetailsScreen({
    super.key,
    required this.tournament,
  });

  @override
  State<TournamentDetailsScreen> createState() =>
      _TournamentDetailsScreenState();
}

class _TournamentDetailsScreenState
    extends State<TournamentDetailsScreen> {
  int playerCount = 0;
  int matchCount = 0;

  @override
  void initState() {
    super.initState();
    loadStatistics();
  }

  Future<void> loadStatistics() async {
    final Database db = await DatabaseHelper.instance.database;

    final players = await db.query(
      'tournament_players',
      where: 'tournamentId=?',
      whereArgs: [widget.tournament.id],
    );

    final matches = await db.query(
      'matches',
      where: 'tournamentId=?',
      whereArgs: [widget.tournament.id],
    );

    if (mounted) {
      setState(() {
        playerCount = players.length;
        matchCount = matches.length;
      });
    }
  }

  Future<void> openManagePlayers() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ManagePlayersScreen(
          tournament: widget.tournament,
        ),
      ),
    );

    loadStatistics();
  }

  Future<void> openMatches() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MatchScreen(
          tournament: widget.tournament,
        ),
      ),
    );

    loadStatistics();
  }

  Future<void> openRanking() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RankingScreen(
          tournament: widget.tournament,
        ),
      ),
    );

    loadStatistics();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tournament.name),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// Tournament Card
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 35,
                      backgroundColor: Colors.orange.shade100,
                      child: const Icon(
                        Icons.emoji_events,
                        color: Colors.orange,
                        size: 38,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Text(
                      widget.tournament.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Colors.red,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.tournament.location,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_month,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          widget.tournament.date,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// Statistics
            Row(
              children: [
                Expanded(
                  child: _statCard(
                    Icons.people,
                    "Players",
                    playerCount.toString(),
                    Colors.indigo,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _statCard(
                    Icons.sports_esports,
                    "Matches",
                    matchCount.toString(),
                    Colors.green,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            _actionCard(
              icon: Icons.people,
              title: "Manage Players",
              subtitle: "Assign players to this tournament",
              color: Colors.indigo,
              onTap: openManagePlayers,
            ),

            const SizedBox(height: 15),

            _actionCard(
              icon: Icons.casino,
              title: "Generate Matches",
              subtitle: "Create random player pairings",
              color: Colors.deepOrange,
              onTap: openMatches,
            ),

            const SizedBox(height: 15),

            _actionCard(
              icon: Icons.emoji_events,
              title: "View Rankings",
              subtitle: "See tournament winners",
              color: Colors.amber.shade700,
              onTap: openRanking,
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(
      IconData icon,
      String title,
      String value,
      Color color,
      ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 32,
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(title),
          ],
        ),
      ),
    );
  }

  Widget _actionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: color.withOpacity(0.15),
          child: Icon(
            icon,
            color: color,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}