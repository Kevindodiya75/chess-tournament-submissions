import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/dashboard_stats.dart';
import '../repositories/dashboard_repository.dart';

final dashboardProvider = FutureProvider<DashboardStats>((ref) async {
  return DashboardRepository().getDashboardStats();
});
