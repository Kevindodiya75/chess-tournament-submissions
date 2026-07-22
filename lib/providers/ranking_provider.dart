import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/ranking.dart';
import '../repositories/ranking_repository.dart';

final rankingRepositoryProvider =
    Provider<RankingRepository>((ref) {
  return RankingRepository();
});

final rankingProvider =
    FutureProvider<List<Ranking>>((ref) async {
  final repository = ref.read(rankingRepositoryProvider);

  return repository.getRankings();
});