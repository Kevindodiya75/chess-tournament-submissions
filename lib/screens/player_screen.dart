import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/player.dart';
import '../providers/player_provider.dart';

class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final players = ref.watch(playerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Players")),
      body: players.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline, size: 70, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    "No Players Yet",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text("Tap + to add your first player"),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 70),
              itemCount: players.length,
              itemBuilder: (context, index) {
                final player = players[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(player.name),
                    subtitle: Text(
                      "${player.country} • Age ${player.age} • Rating ${player.rating}",
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () {
                            _showPlayerDialog(context, ref, player: player);
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            _showDeleteDialog(context, ref, player);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showPlayerDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showPlayerDialog(
    BuildContext context,
    WidgetRef ref, {
    Player? player,
  }) {
    final nameController = TextEditingController(text: player?.name ?? "");
    final ageController = TextEditingController(
      text: player?.age.toString() ?? "",
    );
    final ratingController = TextEditingController(
      text: player?.rating.toString() ?? "",
    );
    final countryController = TextEditingController(
      text: player?.country ?? "",
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(player == null ? "Add Player" : "Edit Player"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  label: RichText(
                    text: const TextSpan(
                      text: "Player Name",
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                      children: [
                        TextSpan(
                          text: " *",
                          style: TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ageController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  label: RichText(
                    text: const TextSpan(
                      text: "Age",
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                      children: [
                        TextSpan(
                          text: " *",
                          style: TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ratingController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  label: RichText(
                    text: const TextSpan(
                      text: "Rating",
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                      children: [
                        TextSpan(
                          text: " *",
                          style: TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: countryController,
                decoration: InputDecoration(
                  label: RichText(
                    text: const TextSpan(
                      text: "Country",
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                      children: [
                        TextSpan(
                          text: " *",
                          style: TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                if (nameController.text.trim().isEmpty ||
                    ageController.text.trim().isEmpty ||
                    ratingController.text.trim().isEmpty ||
                    countryController.text.trim().isEmpty) {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text("Missing Information"),
                      content: const Text("Please fill all required fields."),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("OK"),
                        ),
                      ],
                    ),
                  );

                  return;
                }

                final updatedPlayer = Player(
                  id: player?.id,
                  name: nameController.text.trim(),
                  age: int.parse(ageController.text.trim()),
                  rating: int.parse(ratingController.text.trim()),
                  country: countryController.text.trim(),
                );

                if (player == null) {
                  await ref
                      .read(playerProvider.notifier)
                      .addPlayer(updatedPlayer);
                } else {
                  await ref
                      .read(playerProvider.notifier)
                      .updatePlayer(updatedPlayer);
                }

                if (context.mounted) {
                  Navigator.pop(context);
                }
              } catch (e) {
                debugPrint(e.toString());

                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(e.toString())));
                }
              }
            },
            child: Text(player == null ? "Save" : "Update"),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref, Player player) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Player"),
        content: Text("Are you sure you want to delete '${player.name}'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await ref.read(playerProvider.notifier).deletePlayer(player.id!);

              if (context.mounted) {
                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Player deleted successfully")),
                );
              }
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }
}
