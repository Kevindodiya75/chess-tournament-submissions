import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/empty_widget.dart';

import '../../../models/player.dart';
import '../../../models/match.dart';
import '../../../models/ranking.dart';

import '../../../repositories/player_repository.dart';
import '../../../repositories/match_repository.dart';

import '../widgets/podium.dart';
import '../widgets/ranking_tile.dart';

class RankingScreen extends ConsumerStatefulWidget {
  const RankingScreen({super.key});

  @override
  ConsumerState<RankingScreen> createState() =>
      _RankingScreenState();
}

class _RankingScreenState
    extends ConsumerState<RankingScreen> {

  final PlayerRepository _playerRepository =
      PlayerRepository();

  final MatchRepository _matchRepository =
      MatchRepository();

  bool loading = true;

  List<Ranking> rankings = [];

  @override
  void initState() {
    super.initState();
    _loadRankings();
  }

  Future<void> _loadRankings() async {

    try {

      final players =
          await _playerRepository.getPlayers();

      final matches =
          await _matchRepository.getMatches();

      rankings = _calculateRanking(
        players,
        matches,
      );

    } catch (e) {

      debugPrint(
        e.toString(),
      );

    } finally {

      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  List<Ranking> _calculateRanking(
    List<Player> players,
    List<MatchModel> matches,
  ) {

    final Map<int, int> wins = {};

    final Map<int, int> losses = {};

    for (final player in players) {

      wins[player.id!] = 0;
      losses[player.id!] = 0;
    }

    for (final match in matches) {

      wins.update(
        match.winnerId,
        (value) => value + 1,
        ifAbsent: () => 1,
      );

      if (match.playerTwoId != 0) {

        final loser = match.playerOneId == match.winnerId
            ? match.playerTwoId
            : match.playerOneId;

        losses.update(
          loser,
          (value) => value + 1,
          ifAbsent: () => 1,
        );
      }
    }

    List<Ranking> result = [];

    for (final player in players) {

      result.add(
        Ranking(
          player: player,
          wins: wins[player.id] ?? 0,
          losses: losses[player.id] ?? 0,
          rank: 0,
        ),
      );
    }

    result.sort(
      (a, b) {

        if (b.wins != a.wins) {
          return b.wins.compareTo(a.wins);
        }

        return b.player.rating.compareTo(
          a.player.rating,
        );
      },
    );

    for (int i = 0; i < result.length; i++) {

      result[i] = result[i].copyWith(
        rank: i + 1,
      );
    }

    return result;
  }

    @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: "Tournament Rankings",
      ),

      body: loading
          ? const LoadingWidget()
          : rankings.isEmpty
              ? const EmptyWidget(
                  message: "No Rankings Available",
                  icon: Icons.leaderboard_outlined,
                )
              : RefreshIndicator(
                  onRefresh: _loadRankings,
                  child: SingleChildScrollView(
                    physics:
                        const AlwaysScrollableScrollPhysics(),
                    padding:
                        const EdgeInsets.all(16),

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [

                        const Text(
                          "Tournament Leaderboard",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 20),

                        Podium(
                          rankings: rankings,
                        ),

                        const SizedBox(height: 25),

                        Card(
                          elevation: 3,

                          child: Padding(
                            padding:
                                const EdgeInsets.all(
                              18,
                            ),

                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment
                                      .spaceAround,

                              children: [

                                _summaryCard(
                                  "Players",
                                  rankings.length
                                      .toString(),
                                  Icons.people,
                                ),

                                _summaryCard(
                                  "Champion",
                                  rankings
                                          .isNotEmpty
                                      ? rankings
                                          .first
                                          .player
                                          .name
                                      : "-",
                                  Icons.workspace_premium,
                                ),

                                _summaryCard(
                                  "Highest Wins",
                                  rankings
                                          .isNotEmpty
                                      ? rankings
                                          .first
                                          .wins
                                          .toString()
                                      : "0",
                                  Icons.emoji_events,
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 30),

                        const Text(
                          "Complete Rankings",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 20),

                        ListView.builder(
                          shrinkWrap: true,

                          physics:
                              const NeverScrollableScrollPhysics(),

                          itemCount:
                              rankings.length,

                          itemBuilder:
                              (context, index) {

                            return RankingTile(
                              ranking:
                                  rankings[index],
                            );
                          },
                        ),

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
    );
  }


    Widget _summaryCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Column(
      children: [

        CircleAvatar(
          radius: 24,
          backgroundColor: Colors.blue.shade100,
          child: Icon(
            icon,
            color: Colors.blue,
            size: 28,
          ),
        ),

        const SizedBox(height: 10),

        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 4),

        Text(
          title,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 13,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}