import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/empty_widget.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../models/match.dart';
import '../../../models/player.dart';
import '../../../models/tournament.dart';
import '../../../repositories/match_repository.dart';
import '../../../repositories/player_repository.dart';
import '../../../repositories/tournament_repository.dart';

class MatchHistoryScreen extends ConsumerStatefulWidget {
  const MatchHistoryScreen({super.key});

  @override
  ConsumerState<MatchHistoryScreen> createState() => _MatchHistoryScreenState();
}

class _MatchHistoryScreenState extends ConsumerState<MatchHistoryScreen> {
  final MatchRepository _matchRepository = MatchRepository();
  final PlayerRepository _playerRepository = PlayerRepository();
  final TournamentRepository _tournamentRepository = TournamentRepository();

  List<MatchModel> matches = [];
  List<MatchModel> filteredMatches = [];

  Map<int, Player> playerMap = {};
  Map<int, Tournament> tournamentMap = {};

  Tournament? _selectedTournament;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final allMatches = await _matchRepository.getMatches();
    final allPlayers = await _playerRepository.getPlayers();
    final allTournaments = await _tournamentRepository.getTournaments();

    playerMap = {
      for (final player in allPlayers) player.id!: player,
    };

    tournamentMap = {
      for (final tournament in allTournaments) tournament.id!: tournament,
    };

    setState(() {
      matches = allMatches;
      if (_selectedTournament == null) {
        filteredMatches = allMatches;
      } else {
        filteredMatches = allMatches
            .where((match) => match.tournamentId == _selectedTournament!.id)
            .toList();
      }
      loading = false;
    });
  }

  void _filterMatches(Tournament? tournament) {
    setState(() {
      _selectedTournament = tournament;

      if (tournament == null) {
        filteredMatches = matches;
      } else {
        filteredMatches = matches
            .where((match) => match.tournamentId == tournament.id)
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: "Match History",
      ),
      body: loading
          ? const LoadingWidget()
          : Column(
              children: [
                // Tournament Filter Dropdown
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: DropdownButtonFormField<Tournament?>(
                    value: _selectedTournament,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.filter_alt),
                      labelText: "Filter Tournament",
                    ),
                    items: [
                      const DropdownMenuItem<Tournament?>(
                        value: null,
                        child: Text("All Tournaments"),
                      ),
                      ...tournamentMap.values.map(
                        (tournament) {
                          return DropdownMenuItem<Tournament?>(
                            value: tournament,
                            child: Text(tournament.name),
                          );
                        },
                      ),
                    ],
                    onChanged: _filterMatches,
                  ),
                ),

                // Statistics Summary Cards
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _summaryItem(
                            "Matches",
                            filteredMatches.length.toString(),
                            Icons.sports_esports,
                          ),
                          _summaryItem(
                            "Tournaments",
                            tournamentMap.length.toString(),
                            Icons.emoji_events,
                          ),
                          _summaryItem(
                            "Players",
                            playerMap.length.toString(),
                            Icons.people,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // Match History List / Empty View
                Expanded(
                  child: filteredMatches.isEmpty
                      ? const EmptyWidget(
                          message: "No Match History",
                          icon: Icons.history,
                        )
                      : RefreshIndicator(
                          onRefresh: _loadData,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: filteredMatches.length,
                            itemBuilder: (context, index) {
                              return _buildMatchCard(filteredMatches[index]);
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildMatchCard(MatchModel match) {
    final tournament = tournamentMap[match.tournamentId];
    final playerOne = playerMap[match.playerOneId];
    final playerTwo =
        match.playerTwoId == 0 ? null : playerMap[match.playerTwoId];
    final winner = playerMap[match.winnerId];

    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tournament?.name ?? "Tournament",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text("Round ${match.round}"),
            const Divider(),
            if (playerTwo == null)
              ListTile(
                leading: const Icon(
                  Icons.star,
                  color: Colors.orange,
                ),
                title: Text(playerOne?.name ?? ""),
                subtitle: const Text("BYE"),
                trailing: const Chip(
                  label: Text("Advanced"),
                ),
              )
            else
              Column(
                children: [
                  _playerTile(
                    playerOne!,
                    winner?.id == playerOne.id,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      "VS",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _playerTile(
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
                Text(
                  "Winner : ${winner?.name ?? ""}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _playerTile(Player player, bool isWinner) {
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
              player.name[0].toUpperCase(),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Text(player.name),
          ),
          Text("Rating ${player.rating}"),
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

  Widget _summaryItem(String title, String value, IconData icon) {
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
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(title),
      ],
    );
  }
}