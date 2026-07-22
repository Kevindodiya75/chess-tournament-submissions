import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/empty_widget.dart';
import '../../../models/tournament.dart';
import '../../../providers/tournament_provider.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/utils/random_match_generator.dart';

import '../../../models/player.dart';
import '../../../models/match.dart';

import '../../../providers/match_provider.dart';

import '../../../repositories/player_repository.dart';
import '../../../repositories/tournament_repository.dart';

class GenerateMatchScreen extends ConsumerStatefulWidget {
  const GenerateMatchScreen({super.key});

  @override
  ConsumerState<GenerateMatchScreen> createState() =>
      _GenerateMatchScreenState();
}

class _GenerateMatchScreenState
    extends ConsumerState<GenerateMatchScreen> {

  Tournament? _selectedTournament;

  bool _isGenerating = false;

  @override
  Widget build(BuildContext context) {

    final tournamentState = ref.watch(tournamentProvider);

    return Scaffold(
      appBar: const CustomAppBar(
        title: "Generate Matches",
      ),

      body: tournamentState.when(

        loading: () => const LoadingWidget(),

        error: (error, stackTrace) {
          return Center(
            child: Text(error.toString()),
          );
        },

        data: (tournaments) {

          if (tournaments.isEmpty) {
            return const EmptyWidget(
              message: "No Tournament Available",
              icon: Icons.emoji_events_outlined,
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.stretch,

              children: [

                const CircleAvatar(
                  radius: 45,
                  child: Icon(
                    Icons.sports_esports,
                    size: 45,
                  ),
                ),

                const SizedBox(height: 30),

                const Text(
                  "Select Tournament",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                DropdownButtonFormField<Tournament>(
  initialValue: _selectedTournament,

                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    prefixIcon:
                        Icon(Icons.emoji_events),
                  ),

                  hint: const Text(
                    "Choose Tournament",
                  ),

                  items: tournaments.map((tournament) {

                    return DropdownMenuItem(
                      value: tournament,
                      child: Text(
                        tournament.name,
                      ),
                    );

                  }).toList(),

                  onChanged: (value) {

                    setState(() {
                      _selectedTournament = value;
                    });

                  },
                ),

                const SizedBox(height: 30),

                if (_selectedTournament != null)
                  _buildTournamentCard(),

                const SizedBox(height: 40),

                CustomButton(
                  text: "Generate Matches",
                  icon: Icons.shuffle,

                  isLoading: _isGenerating,

                  onPressed: () {

                    if (_selectedTournament == null) {

                      ScaffoldMessenger.of(context)
                          .showSnackBar(
                        const SnackBar(
                          content: Text(
                            "Please select a tournament",
                          ),
                        ),
                      );

                      return;
                    }

                    _generateMatches();
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTournamentCard() {

    final tournament = _selectedTournament!;

    return Card(

      elevation: 3,

      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(

          children: [

            ListTile(
              leading: const Icon(
                Icons.emoji_events,
              ),
              title: Text(
                tournament.name,
              ),
            ),

            const Divider(),

            ListTile(
              leading: const Icon(
                Icons.location_on,
              ),
              title: Text(
                tournament.location,
              ),
            ),

            const Divider(),

            ListTile(
              leading: const Icon(
                Icons.calendar_today,
              ),
              title: Text(
                tournament.date,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _generateMatches() async {
  setState(() {
    _isGenerating = true;
  });

  try {
    final tournamentRepository = TournamentRepository();
    final playerRepository = PlayerRepository();

    // Get assigned player IDs
    final List<int> playerIds =
        await tournamentRepository.getPlayerIds(
      _selectedTournament!.id!,
    );

    if (playerIds.length < 2) {
      throw Exception(
        "Minimum 2 players are required.",
      );
    }

    // Get all players
    final List<Player> allPlayers =
        await playerRepository.getPlayers();

    // Filter assigned players
    final List<Player> players = allPlayers
        .where((player) => playerIds.contains(player.id))
        .toList();

    // Shuffle players randomly
    players.shuffle();

    List<MatchModel> generatedMatches = [];

    int round = 1;

    // Create random pairs
    for (int i = 0; i < players.length - 1; i += 2) {
      final playerOne = players[i];
      final playerTwo = players[i + 1];

      final winner =
          RandomMatchGenerator.chooseWinner(
        playerOne,
        playerTwo,
      );

      final match = MatchModel(
        tournamentId: _selectedTournament!.id!,
        playerOneId: playerOne.id!,
        playerTwoId: playerTwo.id!,
        winnerId: winner.id!,
        round: round,
      );

      await ref
          .read(matchProvider.notifier)
          .saveMatch(match);

      generatedMatches.add(match);

      round++;
    }

    // Handle odd player count (Bye)
    if (players.length.isOdd) {
      final byePlayer = players.last;

      final byeMatch = MatchModel(
        tournamentId: _selectedTournament!.id!,
        playerOneId: byePlayer.id!,
        playerTwoId: 0,
        winnerId: byePlayer.id!,
        round: round,
      );

      await ref
          .read(matchProvider.notifier)
          .saveMatch(byeMatch);

      generatedMatches.add(byeMatch);
    }

    if (!mounted) return;

    context.push(
      AppRoutes.matchResult,
      extra: generatedMatches,
    );
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(e.toString()),
        backgroundColor: Colors.red,
      ),
    );
  } finally {
    if (mounted) {
      setState(() {
        _isGenerating = false;
      });
    }
  }
}
}