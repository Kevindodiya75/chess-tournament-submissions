import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/empty_widget.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../providers/player_provider.dart';
import '../../../widgets/player_card.dart';

class PlayerListScreen extends ConsumerWidget {
  const PlayerListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(playerProvider);

    return Scaffold(
      appBar: const CustomAppBar(
  title: "Players",
),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.push(AppRoutes.addPlayer);
        },
        icon: const Icon(Icons.add),
        label: const Text("Add Player"),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(playerProvider.notifier).loadPlayers();
        },
        child: playerState.when(
          loading: () => const LoadingWidget(),
          error: (error, stackTrace) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          },
          data: (players) {
            if (players.isEmpty) {
              return const EmptyWidget(
                message: "No Players Found",
                icon: Icons.people_outline,
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: players.length,
              itemBuilder: (context, index) {
                final player = players[index];

                return PlayerCard(
                  player: player,
                  onTap: () {
  context.push(
    AppRoutes.playerDetails,
    extra: player,
  );
},
                  onEdit: () {
                    context.push(
                      AppRoutes.editPlayer,
                      extra: player,
                    );
                  },
                  onDelete: () async {
                    final confirm = await ConfirmationDialog.show(
                      context: context,
                      title: "Delete Player",
                      message: "Do you want to delete ${player.name}?",
                    );

                    if (confirm == true) {
                      await ref
                          .read(playerProvider.notifier)
                          .deletePlayer(player.id!);

                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Player deleted successfully",
                            ),
                          ),
                        );
                      }
                    }
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}