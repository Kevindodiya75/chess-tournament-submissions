import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/tournament.dart';
import '../providers/player_provider.dart';
import '../repositories/tournament_player_repository.dart';

class TournamentPlayersScreen extends ConsumerStatefulWidget {
  final Tournament tournament;

  const TournamentPlayersScreen({super.key, required this.tournament});

  @override
  ConsumerState<TournamentPlayersScreen> createState() =>
      _TournamentPlayersScreenState();
}

class _TournamentPlayersScreenState
    extends ConsumerState<TournamentPlayersScreen> {
  final Set<int> selectedPlayers = {};
  final repository = TournamentPlayerRepository();
  @override
  void initState() {
    super.initState();
    _loadRegisteredPlayers();
  }

  @override
  Widget build(BuildContext context) {
    final players = ref.watch(playerProvider);

    return Scaffold(
      appBar: AppBar(title: Text("Players - ${widget.tournament.name}")),
      body: players.isEmpty
          ? const Center(child: Text("No Players Found"))
          : ListView.builder(
              itemCount: players.length,
              itemBuilder: (context, index) {
                final player = players[index];

                return CheckboxListTile(
                  value: selectedPlayers.contains(player.id),
                  title: Text(player.name),
                  subtitle: Text(
                    "${player.country} • Rating: ${player.rating}",
                  ),
                  secondary: const Icon(Icons.person),
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        selectedPlayers.add(player.id!);
                      } else {
                        selectedPlayers.remove(player.id);
                      }
                    });
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          if (widget.tournament.id == null) return;

          // Remove old registrations
          await repository.clearTournamentPlayers(widget.tournament.id!);

          // Save new registrations
          for (final playerId in selectedPlayers) {
            await repository.registerPlayer(widget.tournament.id!, playerId);
          }

          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Players registered successfully!")),
            );
          }
        },
        icon: const Icon(Icons.save),
        label: const Text("Save"),
      ),
    );
  }

  Future<void> _loadRegisteredPlayers() async {
    if (widget.tournament.id == null) return;

    final ids = await repository.getRegisteredPlayerIds(widget.tournament.id!);

    setState(() {
      selectedPlayers
        ..clear()
        ..addAll(ids);
    });
  }
}
