import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/player.dart';
import '../models/tournament.dart';
import '../providers/player_provider.dart';
import '../providers/tournament_player_provider.dart';

class ManagePlayersScreen extends ConsumerStatefulWidget {
  final Tournament tournament;

  const ManagePlayersScreen({
    super.key,
    required this.tournament,
  });

  @override
  ConsumerState<ManagePlayersScreen> createState() =>
      _ManagePlayersScreenState();
}

class _ManagePlayersScreenState
    extends ConsumerState<ManagePlayersScreen> {
  final List<int> selectedPlayers = [];

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      await ref
          .read(tournamentPlayerProvider.notifier)
          .loadPlayers(widget.tournament.id!);

      if (mounted) {
        setState(() {
          selectedPlayers.addAll(ref.read(tournamentPlayerProvider));
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final players = ref.watch(playerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Players"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(15),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.indigo.shade50,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              children: [
                Text(
                  widget.tournament.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "${selectedPlayers.length} Player(s) Selected",
                  style: TextStyle(
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: players.length,
              itemBuilder: (context, index) {
                final Player player = players[index];

                return Card(
                  elevation: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: CheckboxListTile(
                    contentPadding: const EdgeInsets.all(12),
                    secondary: CircleAvatar(
                      backgroundColor: Colors.indigo.shade100,
                      child: const Icon(
                        Icons.person,
                        color: Colors.indigo,
                      ),
                    ),
                    title: Text(
                      player.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      "⭐ Rating: ${player.rating}\n🌍 ${player.country}",
                    ),
                    value: selectedPlayers.contains(player.id),
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          selectedPlayers.add(player.id!);
                        } else {
                          selectedPlayers.remove(player.id);
                        }
                      });
                    },
                  ),
                );
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text("Save Players"),
                onPressed: () async {
                  if (selectedPlayers.length < 2) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Please select at least 2 players.",
                        ),
                      ),
                    );
                    return;
                  }

                  await ref
                      .read(tournamentPlayerProvider.notifier)
                      .savePlayers(
                    widget.tournament.id!,
                    selectedPlayers,
                  );

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: Colors.green,
                        content: Text(
                          "Players assigned successfully!",
                        ),
                      ),
                    );

                    Navigator.pop(context);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}