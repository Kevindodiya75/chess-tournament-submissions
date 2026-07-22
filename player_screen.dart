import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/player_provider.dart';
import '../widgets/player_card.dart';
import 'add_player_screen.dart';

class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final players = ref.watch(playerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Players"),
      ),
      body: players.isEmpty
          ? const Center(
              child: Text("No Players Found"),
            )
          : ListView.builder(
              itemCount: players.length,
              itemBuilder: (_, index) {
                final player = players[index];

                return PlayerCard(
                  player: player,
                  onEdit: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddPlayerScreen(
                          player: player,
                        ),
                      ),
                    );
                  },
                  onDelete: () async {
                    final delete = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text("Delete Player"),
                        content: Text(
                          "Delete ${player.name}?",
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(
                                  context, false);
                            },
                            child: const Text("Cancel"),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.pop(
                                  context, true);
                            },
                            child: const Text("Delete"),
                          ),
                        ],
                      ),
                    );

                    if (delete == true) {
                      ref
                          .read(playerProvider.notifier)
                          .deletePlayer(player.id!);
                    }
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const AddPlayerScreen(),
            ),
          );
        },
      ),
    );
  }
}