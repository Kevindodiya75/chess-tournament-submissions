import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/tournament.dart';
import '../providers/match_provider.dart';
import '../providers/player_provider.dart';

class MatchScreen extends ConsumerStatefulWidget {
  final Tournament tournament;

  const MatchScreen({
    super.key,
    required this.tournament,
  });

  @override
  ConsumerState<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends ConsumerState<MatchScreen> {
  bool loading = true;

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      await ref
          .read(matchProvider.notifier)
          .generateMatches(widget.tournament.id!);

      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final matches = ref.watch(matchProvider);
    final players = ref.watch(playerProvider);

    String playerName(int id) {
      try {
        return players.firstWhere((e) => e.id == id).name;
      } catch (_) {
        return "Unknown";
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.tournament.name} Matches"),
        centerTitle: true,
      ),

      body: loading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : matches.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.sports_esports_outlined,
              size: 80,
              color: Colors.grey,
            ),
            SizedBox(height: 15),
            Text(
              "No Matches Generated",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: matches.length,
        itemBuilder: (context, index) {
          final match = matches[index];

          return Card(
            elevation: 5,
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Text(
                    "Match ${index + 1}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const Divider(height: 25),

                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceAround,
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor:
                              Colors.blue.shade100,
                              child: const Icon(Icons.person),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              playerName(match['player1Id']),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Padding(
                        padding:
                        EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          "VS",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ),

                      Expanded(
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor:
                              Colors.green.shade100,
                              child: const Icon(Icons.person),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              playerName(match['player2Id']),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment:
                      MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.emoji_events,
                          color: Colors.orange,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "Winner: ${playerName(match['winnerId'])}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}