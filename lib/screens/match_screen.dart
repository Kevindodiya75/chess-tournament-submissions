import 'dart:math';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/player.dart';
import '../models/tournament.dart';
import '../models/match.dart';

class MatchScreen extends StatefulWidget {
  const MatchScreen({super.key});

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen> {
  List<Player> players = [];
  List<Tournament> tournaments = [];
  List<MatchResult> matches = [];

  Player? player1;
  Player? player2;
  Player? winner;
  Tournament? tournament;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    players = await DatabaseHelper.instance.getPlayers();
    tournaments = await DatabaseHelper.instance.getTournaments();
    matches = await DatabaseHelper.instance.getMatches();

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> generateRandomMatch() async {
    if (players.length < 2 || tournaments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please add at least 2 players and 1 tournament"),
        ),
      );
      return;
    }

    final random = Random();

    Player p1 = players[random.nextInt(players.length)];
    Player p2 = players[random.nextInt(players.length)];

    while (p1.id == p2.id) {
      p2 = players[random.nextInt(players.length)];
    }

    Player win = random.nextBool() ? p1 : p2;

    Tournament t = tournaments[random.nextInt(tournaments.length)];

    player1 = p1;
    player2 = p2;
    winner = win;
    tournament = t;

    MatchResult match = MatchResult(
      player1: p1.id!,
      player2: p2.id!,
      winner: win.id!,
      tournamentId: t.id!,
    );

    await DatabaseHelper.instance.insertMatch(match);

    await loadData();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Random Match Generated\n${p1.name} vs ${p2.name}\nWinner: ${win.name}",
        ),
      ),
    );
  }

  Future<void> saveMatch() async {
    if (player1 == null ||
        player2 == null ||
        winner == null ||
        tournament == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select all fields"),
        ),
      );
      return;
    }

    MatchResult match = MatchResult(
      player1: player1!.id!,
      player2: player2!.id!,
      winner: winner!.id!,
      tournamentId: tournament!.id!,
    );

    await DatabaseHelper.instance.insertMatch(match);

    player1 = null;
    player2 = null;
    winner = null;
    tournament = null;

    await loadData();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Match Saved Successfully"),
      ),
    );
  }

  Future<void> deleteMatch(int id) async {
    await DatabaseHelper.instance.deleteMatch(id);
    await loadData();
  }

  String getPlayerName(int id) {
    try {
      return players.firstWhere((p) => p.id == id).name;
    } catch (e) {
      return "Unknown";
    }
  }

  String getTournamentName(int id) {
    try {
      return tournaments.firstWhere((t) => t.id == id).name;
    } catch (e) {
      return "Unknown";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Match Management"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            DropdownButtonFormField<Player>(
              decoration: const InputDecoration(
                labelText: "Player 1",
                border: OutlineInputBorder(),
              ),
              value: player1 == null
                  ? null
                  : players.firstWhere(
                      (p) => p.id == player1!.id,
                    ),
              items: players.map((player) {
                return DropdownMenuItem<Player>(
                  value: player,
                  child: Text(player.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  player1 = value;
                });
              },
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<Player>(
              decoration: const InputDecoration(
                labelText: "Player 2",
                border: OutlineInputBorder(),
              ),
              value: player2 == null
                  ? null
                  : players.firstWhere(
                      (p) => p.id == player2!.id,
                    ),
              items: players.map((player) {
                return DropdownMenuItem<Player>(
                  value: player,
                  child: Text(player.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  player2 = value;
                });
              },
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<Player>(
              decoration: const InputDecoration(
                labelText: "Winner",
                border: OutlineInputBorder(),
              ),
              value: winner == null
                  ? null
                  : players.firstWhere(
                      (p) => p.id == winner!.id,
                    ),
              items: players.map((player) {
                return DropdownMenuItem<Player>(
                  value: player,
                  child: Text(player.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  winner = value;
                });
              },
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<Tournament>(
              decoration: const InputDecoration(
                labelText: "Tournament",
                border: OutlineInputBorder(),
              ),
              value: tournament == null
                  ? null
                  : tournaments.firstWhere(
                      (t) => t.id == tournament!.id,
                    ),
              items: tournaments.map((t) {
                return DropdownMenuItem<Tournament>(
                  value: t,
                  child: Text(t.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  tournament = value;
                });
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveMatch,
                child: const Text("Save Match"),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: generateRandomMatch,
                child: const Text("Generate Random Match"),
              ),
            ),
            const SizedBox(height: 20),
            const Divider(),
            const Text(
              "Saved Matches",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: matches.isEmpty
                  ? const Center(
                      child: Text(
                        "No Matches Found",
                        style: TextStyle(fontSize: 18),
                      ),
                    )
                  : ListView.builder(
                      itemCount: matches.length,
                      itemBuilder: (context, index) {
                        final match = matches[index];

                        return Card(
                          elevation: 4,
                          margin: const EdgeInsets.symmetric(vertical: 5),
                          child: ListTile(
                            title: Text(
                              "${getPlayerName(match.player1)} vs ${getPlayerName(match.player2)}",
                            ),
                            subtitle: Text(
                              "Winner : ${getPlayerName(match.winner)}\n"
                              "Tournament : ${getTournamentName(match.tournamentId)}",
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                              ),
                              onPressed: () async {
                                await deleteMatch(match.id!);
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
