import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../models/player.dart';
import '../../../models/tournament.dart';
import '../../../providers/player_provider.dart';
import '../../../providers/tournament_provider.dart';
import '../../../models/tournament_player.dart';

class AddPlayersScreen extends ConsumerStatefulWidget {
  final Tournament tournament;

  const AddPlayersScreen({
    super.key,
    required this.tournament,
  });

  @override
  ConsumerState<AddPlayersScreen> createState() =>
      _AddPlayersScreenState();
}

class _AddPlayersScreenState
    extends ConsumerState<AddPlayersScreen> {

  final List<int> selectedPlayers = [];

  @override
  Widget build(BuildContext context) {

    final playerState =
        ref.watch(playerProvider);

    return Scaffold(

      appBar: const CustomAppBar(
        title: "Add Players",
      ),

      body: playerState.when(

        loading: () =>
            const LoadingWidget(),

        error: (e, s) =>
            Center(child: Text(e.toString())),

        data: (players) {

          return Column(

            children: [

              Expanded(

                child: ListView.builder(

                  itemCount: players.length,

                  itemBuilder:
                      (context, index) {

                    final Player player =
                        players[index];

                    return CheckboxListTile(

                      value:
                          selectedPlayers.contains(
                        player.id,
                      ),

                      title: Text(
                        player.name,
                      ),

                      subtitle: Text(
                        "Rating : ${player.rating}",
                      ),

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
                    );
                  },
                ),
              ),

              Padding(
                padding:
                    const EdgeInsets.all(16),

                child: SizedBox(
                  width: double.infinity,

                  child: ElevatedButton(

                    onPressed: () async {

                      final notifier =
                          ref.read(
                        tournamentProvider
                            .notifier,
                      );

                     for (final id in selectedPlayers) {
  await notifier.addPlayerToTournament(
    TournamentPlayer(
      tournamentId: widget.tournament.id!,
      playerId: id,
    ),
  );
}

                      if (!context.mounted) {
  return;
}
                      Navigator.pop(context);
                    },

                    child: const Text(
                      "Add Selected Players",
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}