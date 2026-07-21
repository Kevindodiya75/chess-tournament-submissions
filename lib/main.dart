import 'package:flutter/material.dart';
import 'screens/player_screen.dart';
import 'screens/tournament_screen.dart';
import 'screens/match_screen.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const ChessTournamentApp());
}

class ChessTournamentApp extends StatelessWidget {
  const ChessTournamentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Chess Tournament',
      home: const HomeScreen(),
    );
  }
}
