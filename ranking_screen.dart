import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/tournament.dart';
import '../providers/match_provider.dart';
import '../providers/tournament_provider.dart';
import '../widgets/ranking_tile.dart';

class RankingScreen extends ConsumerStatefulWidget {
  const RankingScreen({super.key});

  @override
  ConsumerState<RankingScreen> createState() =>
      _RankingScreenState();
}

class _RankingScreenState
    extends ConsumerState<RankingScreen> {

  Tournament? selectedTournament;

  List<Map<String, dynamic>> rankings = [];

  bool loading = false;

  Future<void> loadRanking() async {

    if (selectedTournament == null) return;

    setState(() {
      loading = true;
    });

    rankings = await ref
        .read(matchProvider.notifier)
        .getRanking(selectedTournament!.id!);

    setState(() {
      loading = false;
    });
  }

  Widget buildTopThree() {

    if (rankings.length < 3) {
      return const SizedBox();
    }

    return Card(
      elevation: 5,
      margin: const EdgeInsets.all(15),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            const Text(
              "🏆 Top 3 Players",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            ListTile(
              leading: const Text(
                "🥇",
                style: TextStyle(fontSize: 28),
              ),
              title: Text(rankings[0]['name']),
              trailing: Text(
                "${rankings[0]['wins']} Wins",
              ),
            ),

            ListTile(
              leading: const Text(
                "🥈",
                style: TextStyle(fontSize: 28),
              ),
              title: Text(rankings[1]['name']),
              trailing: Text(
                "${rankings[1]['wins']} Wins",
              ),
            ),

            ListTile(
              leading: const Text(
                "🥉",
                style: TextStyle(fontSize: 28),
              ),
              title: Text(rankings[2]['name']),
              trailing: Text(
                "${rankings[2]['wins']} Wins",
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final tournaments =
        ref.watch(tournamentProvider);

    return Scaffold(

      appBar: AppBar(
        title: const Text("Tournament Rankings"),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            DropdownButtonFormField<Tournament>(
              value: selectedTournament,

              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Select Tournament",
              ),

              items: tournaments.map((tournament) {

                return DropdownMenuItem(
                  value: tournament,
                  child: Text(
                    tournament.name,
                  ),
                );

              }).toList(),

              onChanged: (value) async {

                setState(() {
                  selectedTournament = value;
                });

                await loadRanking();

              },

            ),

            const SizedBox(height: 20),

            if (loading)

              const Expanded(
                child: Center(
                  child:
                      CircularProgressIndicator(),
                ),
              )

            else if (rankings.isEmpty)

              const Expanded(
                child: Center(
                  child: Text(
                    "No Rankings Available",
                    style: TextStyle(
                      fontSize: 18,
                    ),
                  ),
                ),
              )

            else

              Expanded(
                child: ListView(
                  children: [

                    buildTopThree(),

                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text(
                        "Leaderboard",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ),

                    ...List.generate(
                      rankings.length,
                      (index) {

                        final player =
                            rankings[index];

                        return RankingTile(

                          rank: index + 1,

                          name: player['name'],

                          country:
                              player['country'],

                          rating:
                              player['rating'],

                          wins: player['wins'],

                        );

                      },
                    ),

                  ],
                ),
              ),

          ],
        ),
      ),
    );
  }
}