import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/database_helper.dart';
import '../models/tournament_player.dart';
import '../models/match_model.dart';
import '../models/player.dart';

class TournamentDetailState {
  final List<TournamentPlayer> players;
  final List<MatchModel> matches;
  final bool isLoading;

  const TournamentDetailState({
    this.players = const [],
    this.matches = const [],
    this.isLoading = false,
  });

  TournamentDetailState copyWith({
    List<TournamentPlayer>? players,
    List<MatchModel>? matches,
    bool? isLoading,
  }) {
    return TournamentDetailState(
      players: players ?? this.players,
      matches: matches ?? this.matches,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// Everything that happens *inside* one tournament:
///  - adding/removing players from that tournament
///  - the RANDOM MATCH SYSTEM (random pairing + random winner)
///  - final ranking (1st / 2nd / 3rd)
class TournamentDetailNotifier extends StateNotifier<TournamentDetailState> {
  TournamentDetailNotifier(this.tournamentId) : super(const TournamentDetailState()) {
    loadAll();
  }

  final int tournamentId;
  final _db = DatabaseHelper.instance;
  final _random = Random();

  Future<void> loadAll() async {
    state = state.copyWith(isLoading: true);

    final playerMaps = await _db.getTournamentPlayers(tournamentId);
    final players = playerMaps.map((m) {
      return TournamentPlayer.fromMap(
        m,
        player: Player(
          id: m['playerId'] as int,
          name: m['playerName'] as String,
          elo: m['playerElo'] as int? ?? 900,
        ),
      );
    }).toList();

    final matchMaps = await _db.getMatches(tournamentId);
    final matches = matchMaps.map((m) => MatchModel.fromMap(m)).toList();

    state = state.copyWith(players: players, matches: matches, isLoading: false);
  }

  Future<void> addPlayer(int playerId) async {
    final alreadyIn = state.players.any((p) => p.playerId == playerId);
    if (alreadyIn) return;
    await _db.addPlayerToTournament(tournamentId, playerId);
    await loadAll();
  }

  Future<void> removePlayer(int playerId) async {
    await _db.removePlayerFromTournament(tournamentId, playerId);
    await loadAll();
  }

  /// RANDOM MATCH SYSTEM
  /// 1. Shuffle all players in the tournament (random pairing).
  /// 2. Pair them up two-by-two. If the count is odd, the last
  ///    player gets a "bye" (automatic win, no opponent).
  /// 3. For every real pair, randomly pick a winner.
  /// 4. Persist matches + update each player's wins/losses/points.
  Future<void> generateRandomRound() async {
    if (state.players.length < 2) return;

    final shuffled = [...state.players]..shuffle(_random);
    final nextRound = await _db.getMaxRound(tournamentId) + 1;

    final List<MatchModel> newMatches = [];

    for (var i = 0; i < shuffled.length; i += 2) {
      if (i + 1 < shuffled.length) {
        final p1 = shuffled[i];
        final p2 = shuffled[i + 1];
        final winner = _random.nextBool() ? p1 : p2;

        newMatches.add(MatchModel(
          tournamentId: tournamentId,
          round: nextRound,
          player1Id: p1.playerId,
          player2Id: p2.playerId,
          winnerId: winner.playerId,
          isCompleted: true,
        ));
      } else {
        // odd one out -> free win this round
        final p1 = shuffled[i];
        newMatches.add(MatchModel(
          tournamentId: tournamentId,
          round: nextRound,
          player1Id: p1.playerId,
          player2Id: null,
          winnerId: p1.playerId,
          isCompleted: true,
        ));
      }
    }

    for (final match in newMatches) {
      await _db.insertMatch(match.toMap());
    }

    // apply results using the pre-round snapshot (each player appears
    // in exactly one match per round, so this is always consistent)
    for (final match in newMatches) {
      await _applyResult(match);
    }

    await loadAll();
  }

  Future<void> _applyResult(MatchModel match) async {
    final winner = state.players.firstWhere((p) => p.playerId == match.winnerId);
    await _db.updateTournamentPlayerStats(
      winner.id!,
      wins: winner.wins + 1,
      losses: winner.losses,
      points: winner.points + 1,
    );

    if (match.player2Id != null) {
      final loserId = match.player1Id == match.winnerId ? match.player2Id! : match.player1Id;
      final loser = state.players.firstWhere((p) => p.playerId == loserId);
      await _db.updateTournamentPlayerStats(
        loser.id!,
        wins: loser.wins,
        losses: loser.losses + 1,
        points: loser.points,
      );
    }
  }

  /// Final rankings sorted by points (desc), then wins (desc) as tiebreaker.
  List<TournamentPlayer> get rankings {
    final sorted = [...state.players]
      ..sort((a, b) {
        final byPoints = b.points.compareTo(a.points);
        if (byPoints != 0) return byPoints;
        return b.wins.compareTo(a.wins);
      });
    return sorted;
  }
}

final tournamentDetailProvider = StateNotifierProvider.family<TournamentDetailNotifier,
    TournamentDetailState, int>((ref, tournamentId) {
  return TournamentDetailNotifier(tournamentId);
});
