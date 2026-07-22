import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/empty_widget.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../providers/tournament_provider.dart';
import '../../../widgets/tournament_card.dart';

class TournamentListScreen extends ConsumerWidget {
  const TournamentListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tournamentState = ref.watch(tournamentProvider);

    return Scaffold(
      appBar: const CustomAppBar(
        title: "Tournaments",
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.push(AppRoutes.addTournament);
        },
        icon: const Icon(Icons.add),
        label: const Text("Add Tournament"),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(tournamentProvider.notifier).loadTournaments();
        },
        child: tournamentState.when(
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
          data: (tournaments) {
            if (tournaments.isEmpty) {
              return const EmptyWidget(
                message: "No Tournament Found",
                icon: Icons.emoji_events_outlined,
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: tournaments.length,
              itemBuilder: (context, index) {
                final tournament = tournaments[index];

                return TournamentCard(
                  tournament: tournament,
                  onTap: () {
                    context.push(
                      AppRoutes.tournamentDetails,
                      extra: tournament,
                    );
                  },
                  onEdit: () {
                    context.push(
                      AppRoutes.editTournament,
                      extra: tournament,
                    );
                  },
                  onDelete: () async {
                    final confirm = await ConfirmationDialog.show(
                      context: context,
                      title: "Delete Tournament",
                      message: "Delete '${tournament.name}' ?",
                    );

                    if (confirm == true) {
                      await ref
                          .read(tournamentProvider.notifier)
                          .deleteTournament(
                            tournament.id!,
                          );

                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Tournament deleted successfully",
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