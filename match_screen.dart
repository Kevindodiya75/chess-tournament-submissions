import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/match_result.dart';
import '../models/tournament.dart';
import '../providers/match_provider.dart';
import '../providers/tournament_provider.dart';

class MatchScreen extends ConsumerStatefulWidget {
  const MatchScreen({super.key});

  @override
  ConsumerState<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends ConsumerState<MatchScreen> {
  Tournament? selectedTournament;

  List<MatchResult> matches = [];

  bool loading = false;

  Future<void> generateMatches() async {
    if (selectedTournament == null) return;

    setState(() {
      loading = true;
    });

    final notifier = ref.read(matchProvider.notifier);

    await notifier.generateMatches(selectedTournament!.id!);

    await notifier.loadMatches(selectedTournament!.id!);

    matches = ref.read(matchProvider);

    setState(() {
      loading = false;
    });
  }

  Future<void> loadMatches() async {
    if (selectedTournament == null) return;

    setState(() {
      loading = true;
    });

    final notifier = ref.read(matchProvider.notifier);

    await notifier.loadMatches(selectedTournament!.id!);

    matches = ref.read(matchProvider);

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tournaments = ref.watch(tournamentProvider);

    return Scaffold(
      appBar: AppBar(
  title: const Text("Match Generator"),
  centerTitle: true,
  actions: [

    IconButton(
      icon: const Icon(Icons.refresh),

      onPressed: () async {

        await loadMatches();

      },

    ),

  ],
),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            DropdownButtonFormField<Tournament>(
              value: selectedTournament,
              decoration: const InputDecoration(
                labelText: "Select Tournament",
                border: OutlineInputBorder(),
              ),
              items: tournaments.map((tournament) {
                return DropdownMenuItem(
                  value: tournament,
                  child: Text(tournament.name),
                );
              }).toList(),
              onChanged: (value) async {
                setState(() {
                  selectedTournament = value;
                });

                await loadMatches();
              },
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.shuffle),
                label: const Text("Generate Matches"),
                onPressed: selectedTournament == null
                    ? null
                    : generateMatches,
              ),
            ),

            const SizedBox(height: 20),

            if (loading)
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            else if (matches.isEmpty)
              const Expanded(
                child: Center(
                  child: Text(
                    "Select a tournament and click Generate Matches",
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              )
            else
              Expanded(
  child: ListView.builder(
    itemCount: matches.length,
    itemBuilder: (_, index) {
      final match = matches[index];

      return FutureBuilder<List<String>>(
        future: Future.wait([
          ref
              .read(matchProvider.notifier)
              .getPlayerName(match.player1Id),

          match.player2Id == 0
              ? Future.value("BYE")
              : ref
                  .read(matchProvider.notifier)
                  .getPlayerName(match.player2Id),

          ref
              .read(matchProvider.notifier)
              .getPlayerName(match.winnerId),
        ]),

        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Card(
              child: ListTile(
                title: Text("Loading..."),
              ),
            );
          }

          final player1 = snapshot.data![0];
          final player2 = snapshot.data![1];
          final winner = snapshot.data![2];

          return Card(
            margin: const EdgeInsets.only(
              bottom: 15,
            ),
            elevation: 5,
            shape: RoundedRectangleBorder(
              borderRadius:
                  BorderRadius.circular(15),
            ),
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [

                  const Icon(
                    Icons.sports_esports,
                    size: 40,
                    color: Colors.deepPurple,
                  ),

                  const SizedBox(height: 10),

                  Text(
                    player1,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const Padding(
                    padding:
                        EdgeInsets.symmetric(
                      vertical: 10,
                    ),
                    child: Text(
                      "VS",
                      style: TextStyle(
                        fontWeight:
                            FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                  ),

                  Text(
                    player2,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const Divider(height: 30),

                  const Text(
                    "🏆 Winner",
                    style: TextStyle(
                      color: Colors.orange,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                                    Chip(
                    avatar: const Icon(
                      Icons.emoji_events,
                      color: Colors.amber,
                    ),
                    label: Text(
                      winner,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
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