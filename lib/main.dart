import 'package:chess_tournament_app/core/database/database_helper.dart';
import 'package:chess_tournament_app/features/players/presentation/screens/player_list_screen.dart';
import 'package:chess_tournament_app/features/tournaments/presentation/screens/tournament_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

void main() async{
  // Ensure binding is initialized before database or system operations
  WidgetsFlutterBinding.ensureInitialized();

  // Warm up database connection on startup
  final dbHelper = DatabaseHelper.instance;
  await dbHelper.database;
  
  runApp(
    // ProviderScope is required for Riverpod to store state
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize ScreenUtil for responsive scaling
    // Design size: standard mobile size (Width: 360, Height: 690)
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Chess Tournament Manager',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            useMaterial3: true,
          ),
          home: const DashboardScreen(), // Your initial landing page
        );
      },
    );
  }
}

// Quick Placeholder for the Dashboard
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chess Tournament Manager'), centerTitle: true),
      body: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PlayerListScreen()),
                );
              },
              icon: const Icon(Icons.people),
              label: Text('Manage Players', style: TextStyle(fontSize: 16.sp)),
              style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 16.h)),
            ),
            SizedBox(height: 20.h),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TournamentListScreen()),
                );
              },
              icon: const Icon(Icons.emoji_events),
              label: Text('Manage Tournaments', style: TextStyle(fontSize: 16.sp)),
              style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 16.h)),
            ),
          ],
        ),
      ),
    );
  }
}