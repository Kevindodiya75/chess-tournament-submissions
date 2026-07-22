import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../models/match.dart';
import '../../../models/player.dart';
import '../../../repositories/player_repository.dart';

class MatchResultScreen extends ConsumerStatefulWidget {
  final List<MatchModel> matches;

  const MatchResultScreen({
    super.key,
    required this.matches,
  });

  @override
  ConsumerState<MatchResultScreen> createState() =>
      _MatchResultScreenState();
}

class _MatchResultScreenState extends ConsumerState<MatchResultScreen> {
  final PlayerRepository _playerRepository = PlayerRepository();
  Map<int, Player> playerMap = {};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadPlayers();
  }

  Future<void> _loadPlayers() async {
    try {
      final players = await _playerRepository.getPlayers();
      playerMap = {
        for (final player in players) player.id!: player,
      };
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: "Match Results",
      ),
      body: loading
          ? const LoadingWidget()
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Card(
                    elevation: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _summaryItem(
                            "Matches",
                            widget.matches.length.toString(),
                            Icons.sports_esports,
                          ),
                          _summaryItem(
                            "Byes",
                            widget.matches
                                .where((m) => m.playerTwoId == 0)
                                .length
                                .toString(),
                            Icons.star,
                          ),
                          _summaryItem(
                            "Winners",
                            widget.matches.length.toString(),
                            Icons.emoji_events,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: widget.matches.length,
                    itemBuilder: (context, index) {
                      return _matchCard(widget.matches[index]);
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.history),
                          label: const Text("Match History"),
                          onPressed: () {
                            context.push(AppRoutes.matchHistory);
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.leaderboard),
                          label: const Text("View Rankings"),
                          onPressed: () {
                            context.push(AppRoutes.ranking);
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.home),
                          label: const Text("Back Home"),
                          onPressed: () {
                            context.go(AppRoutes.home);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _matchCard(MatchModel match) {
    final playerOne = playerMap[match.playerOneId];
    final playerTwo = match.playerTwoId == 0 ? null : playerMap[match.playerTwoId];
    final winner = playerMap[match.winnerId];

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Round ${match.round}",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(),
            if (playerTwo == null)
              ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.person),
                ),
                title: Text(playerOne?.name ?? ""),
                subtitle: const Text("BYE (Automatically Qualified)"),
                trailing: const Chip(
                  label: Text("Winner"),
                ),
              )
            else
              Column(
                children: [
                  _playerRow(
                    playerOne!,
                    winner?.id == playerOne.id,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      "VS",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  _playerRow(
                    playerTwo,
                    winner?.id == playerTwo.id,
                  ),
                ],
              ),
            const Divider(),
            Row(
              children: [
                const Icon(
                  Icons.emoji_events,
                  color: Colors.amber,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "Winner : ${winner?.name ?? "Unknown"}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _playerRow(Player player, bool isWinner) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isWinner ? Colors.green.shade100 : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          CircleAvatar(
            child: Text(
              player.name.substring(0, 1).toUpperCase(),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              player.name,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            "⭐ ${player.rating}",
            style: const TextStyle(
              fontWeight: FontWeight.w500,
            ),
          ),
          if (isWinner)
            const Padding(
              padding: EdgeInsets.only(left: 10),
              child: Icon(
                Icons.emoji_events,
                color: Colors.amber,
              ),
            ),
        ],
      ),
    );
  }

  Widget _summaryItem(
    String title,
    String value,
    IconData icon,
  ) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.blue,
          size: 30,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}