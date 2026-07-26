import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/theme_provider.dart';
import 'screens/dashboard_screen.dart';
import 'utils/app_colors.dart';

void main() {
  runApp(const ProviderScope(child: ChessTournamentApp()));
}

class ChessTournamentApp extends ConsumerWidget {
  const ChessTournamentApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      title: "Chess Tournament",
      debugShowCheckedModeBanner: false,

      themeMode: themeMode,

      theme: ThemeData(
        brightness: Brightness.light,
        useMaterial3: true,

        scaffoldBackgroundColor: AppColors.background,

        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),

        textTheme: GoogleFonts.poppinsTextTheme(),
      ),

      darkTheme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,

        scaffoldBackgroundColor: const Color(0xFF0F172A),

        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF3B82F6),
          secondary: Color(0xFF60A5FA),
          surface: Color(0xFF1E293B),
        ),

        cardTheme: const CardThemeData(color: Color(0xFF1E293B), elevation: 5),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0F172A),
          foregroundColor: Colors.white,
          elevation: 0,
        ),

        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),

        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Color(0xFF334155),
          border: OutlineInputBorder(),
        ),
      ),

      themeAnimationDuration: const Duration(milliseconds: 500),

      home: const DashboardScreen(),
    );
  }
}
