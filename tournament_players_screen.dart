import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/player.dart';
import '../models/tournament.dart';
import '../providers/player_provider.dart';
import '../providers/tournament_provider.dart';

class TournamentPlayersScreen extends ConsumerStatefulWidget {
  final Tournament tournament;

  const TournamentPlayersScreen({
    super.key,
    required this.tournament,
  });

  @override
  ConsumerState<TournamentPlayersScreen> createState() =>
      _TournamentPlayersScreenState();
}

class _TournamentPlayersScreenState
    extends ConsumerState<TournamentPlayersScreen> {
        Future<void> savePlayers() async {

  final tournamentNotifier =
      ref.read(tournamentProvider.notifier);

  final existingPlayers =
      await tournamentNotifier.getPlayers(
    widget.tournament.id!,
  );

  final existingIds = existingPlayers
      .map((e) => e.id!)
      .toSet();

  //---------------------------------------------------
  // Add newly selected players
  //---------------------------------------------------

  for (final id in selectedPlayers) {

    if (!existingIds.contains(id)) {

      await tournamentNotifier.addPlayer(
        widget.tournament.id!,
        id,
      );

    }

  }

  //---------------------------------------------------
  // Remove unchecked players
  //---------------------------------------------------

  for (final player in existingPlayers) {

    if (!selectedPlayers.contains(player.id)) {

      await tournamentNotifier.removePlayer(
        widget.tournament.id!,
        player.id!,
      );

    }

  }

  if (!mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(

    const SnackBar(
      content: Text(
        "Players assigned successfully",
      ),
    ),

  );

  Navigator.pop(context);

}

  List<Player> allPlayers = [];

  /// Stores selected player ids
  final Set<int> selectedPlayers = {};

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {

    final playerNotifier =
        ref.read(playerProvider.notifier);

    final tournamentNotifier =
        ref.read(tournamentProvider.notifier);

    allPlayers =
        await playerNotifier.getAllPlayers();

    final tournamentPlayers =
        await tournamentNotifier.getPlayers(
      widget.tournament.id!,
    );

    selectedPlayers.clear();

    for (final player in tournamentPlayers) {
      selectedPlayers.add(player.id!);
    }

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: Text(widget.tournament.name),
        centerTitle: true,
      ),

      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : allPlayers.isEmpty
              ? const Center(
                  child: Text(
                    "No Players Available",
                    style: TextStyle(fontSize: 18),
                  ),
                )
              : ListView.builder(
                  itemCount: allPlayers.length,
                  itemBuilder: (_, index) {

                    final player = allPlayers[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),

                      child: CheckboxListTile(

                        value: selectedPlayers
                            .contains(player.id),

                        onChanged: (value) {

                          setState(() {

                            if (value == true) {

                              selectedPlayers
                                  .add(player.id!);

                            } else {

                              selectedPlayers
                                  .remove(player.id);

                            }

                          });

                        },

                        secondary: CircleAvatar(
                          child: Text(
                            player.rating.toString(),
                          ),
                        ),

                        title: Text(
                          player.name,
                          style: const TextStyle(
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        subtitle: Text(
                          "${player.country}\n"
                          "Age : ${player.age}",
                        ),

                        isThreeLine: true,
                      ),
                    );

                  },
                ),

      floatingActionButton: FloatingActionButton.extended(
  onPressed: () async {
    if (selectedPlayers.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Select at least 2 players"),
        ),
      );
      return;
    }

    await savePlayers();
  },
  icon: const Icon(Icons.save),
  label: const Text("Save"),
),
    );
  }
}