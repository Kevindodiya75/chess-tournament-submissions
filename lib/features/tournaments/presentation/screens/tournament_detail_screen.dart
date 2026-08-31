import 'package:chess_tournament_app/features/matches/presentation/screens/match_simulation_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../players/presentation/controllers/player_controller.dart';
import '../../data/models/tournament_model.dart';
import '../../data/repositories/tournament_repository_provider.dart';
import '../controllers/tournament_controller.dart';

class TournamentDetailScreen extends ConsumerWidget {
  final TournamentModel tournament;

  const TournamentDetailScreen({super.key, required this.tournament});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the players enrolled in this specific tournament
    final rosterState = ref.watch(playersInTournamentProvider(tournament.id!));

    return Scaffold(
      appBar: AppBar(
        title: Text(tournament.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.sports_esports),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      MatchSimulationScreen(tournamentId: tournament.id!),
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'About Tournament',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 6.h),
            Text(
              tournament.description.isEmpty
                  ? 'No description provided.'
                  : tournament.description,
              style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade700),
            ),
            Divider(height: 30.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Players Roster',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showAddPlayerBottomSheet(context, ref),
                  icon: const Icon(Icons.person_add, size: 18),
                  label: const Text('Add Player'),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Expanded(
              child: rosterState.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(child: Text('Error: $err')),
                data: (players) {
                  if (players.isEmpty) {
                    return Center(
                      child: Text(
                        'No players added to this tournament yet.',
                        style: TextStyle(fontSize: 14.sp, color: Colors.grey),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: players.length,
                    itemBuilder: (context, index) {
                      final player = players[index];
                      return Card(
                        margin: EdgeInsets.only(bottom: 8.h),
                        child: ListTile(
                          title: Text(
                            player.name,
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          trailing: Text(
                            'Rating: ${player.rating}',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddPlayerBottomSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final allPlayersState = ref.watch(playerControllerProvider);
            final currentRoster =
                ref.read(playersInTournamentProvider(tournament.id!)).value ??
                [];

            return Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Select Player to Add',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 12.h),
                  Expanded(
                    child: allPlayersState.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (err, _) => Text('Error: $err'),
                      data: (allPlayers) {
                        // Filter out players who are already in the tournament
                        final availablePlayers = allPlayers
                            .where(
                              (p) => !currentRoster.any((r) => r.id == p.id),
                            )
                            .toList();

                        if (availablePlayers.isEmpty) {
                          return const Center(
                            child: Text(
                              'All registered players are in this tournament.',
                            ),
                          );
                        }

                        return ListView.builder(
                          itemCount: availablePlayers.length,
                          itemBuilder: (context, index) {
                            final player = availablePlayers[index];
                            return ListTile(
                              title: Text(player.name),
                              subtitle: Text('Rating: ${player.rating}'),
                              trailing: const Icon(
                                Icons.add_circle_outline,
                                color: Colors.green,
                              ),
                              onTap: () async {
                                final repo = ref.read(
                                  tournamentRepositoryProvider,
                                );
                                await repo.addPlayerToTournament(
                                  tournament.id!,
                                  player.id!,
                                );

                                // Invalidate the cache to trigger a UI refresh for the specific roster
                                ref.invalidate(
                                  playersInTournamentProvider(tournament.id!),
                                );

                                if (context.mounted) Navigator.pop(context);
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
