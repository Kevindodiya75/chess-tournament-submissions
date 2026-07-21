import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/player.dart';
import '../providers/players_provider.dart';
import '../widgets/dialogs.dart';

// Shows every player and lets the user add, rename or delete players.
class PlayersScreen extends ConsumerWidget {
  const PlayersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playersValue = ref.watch(playersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Players')),
      body: playersValue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (players) {
          if (players.isEmpty) {
            return const Center(child: Text('No players yet. Add one below.'));
          }
          return ListView.builder(
            itemCount: players.length,
            itemBuilder: (context, index) {
              final player = players[index];
              return ListTile(
                leading: const Icon(Icons.person),
                title: Text(player.name),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => _editPlayer(context, ref, player),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => _deletePlayer(context, ref, player),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addPlayer(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _addPlayer(BuildContext context, WidgetRef ref) async {
    final name = await askForText(context, title: 'Add Player');
    if (name != null && name.isNotEmpty) {
      await ref.read(playersProvider.notifier).addPlayer(name);
    }
  }

  Future<void> _editPlayer(
    BuildContext context,
    WidgetRef ref,
    Player player,
  ) async {
    final name = await askForText(
      context,
      title: 'Rename Player',
      initialValue: player.name,
    );
    if (name != null && name.isNotEmpty) {
      await ref.read(playersProvider.notifier).renamePlayer(player, name);
    }
  }

  Future<void> _deletePlayer(
    BuildContext context,
    WidgetRef ref,
    Player player,
  ) async {
    final confirmed = await confirmDialog(
      context,
      message: 'Delete ${player.name}?',
    );
    if (confirmed) {
      await ref.read(playersProvider.notifier).deletePlayer(player.id!);
    }
  }
}
