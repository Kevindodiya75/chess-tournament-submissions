import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/tournament.dart';
import '../providers/match_provider.dart';

class MatchScreen extends ConsumerStatefulWidget {
  final Tournament tournament;

  const MatchScreen({super.key, required this.tournament});

  @override
  ConsumerState<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends ConsumerState<MatchScreen> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      ref.read(matchProvider.notifier).loadMatches(widget.tournament.id!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final matches = ref.watch(matchProvider);

    return Scaffold(
      appBar: AppBar(title: Text("${widget.tournament.name} Matches")),
      body: matches.isEmpty
          ? const Center(
              child: Text(
                "No matches generated",
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: matches.length,
              itemBuilder: (context, index) {
                final match = matches[index];

                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          match.round,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Row(
                          children: [
                            const Icon(Icons.person),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                match.player1,
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        const Center(
                          child: Text(
                            "VS",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),

                        const SizedBox(height: 8),

                        Row(
                          children: [
                            const Icon(Icons.person),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                match.player2,
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        match.player2 == "BYE"
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Divider(),
                                  Text(
                                    "🏆 Winner: ${match.winner} (BYE)",
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                ],
                              )
                            : DropdownButtonFormField<String>(
                                value: match.winner,
                                decoration: const InputDecoration(
                                  labelText: "Winner",
                                  border: OutlineInputBorder(),
                                ),
                                items: [
                                  DropdownMenuItem(
                                    value: match.player1,
                                    child: Text(match.player1),
                                  ),
                                  DropdownMenuItem(
                                    value: match.player2,
                                    child: Text(match.player2),
                                  ),
                                ],
                                onChanged: (value) async {
                                  if (value == null || value == match.winner)
                                    return;

                                  await ref
                                      .read(matchProvider.notifier)
                                      .updateWinner(
                                        widget.tournament.id!,
                                        match.id!,
                                        value,
                                      );

                                  if (context.mounted) {
                                    showDialog(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        title: const Center(
                                          child: Text(
                                            "🎉 Congratulations!",
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        content: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Text(
                                              "🏆",
                                              style: TextStyle(fontSize: 60),
                                            ),
                                            const SizedBox(height: 12),
                                            Text(
                                              "$value wins this match!",
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                        actions: [
                                          Center(
                                            child: ElevatedButton.icon(
                                              icon: const Icon(
                                                Icons.celebration,
                                              ),
                                              label: const Text("Awesome!"),
                                              onPressed: () =>
                                                  Navigator.pop(context),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                    Future.delayed(
                                      const Duration(seconds: 2),
                                      () {
                                        if (context.mounted &&
                                            Navigator.canPop(context)) {
                                          Navigator.pop(context);
                                        }
                                      },
                                    );
                                  }
                                },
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
