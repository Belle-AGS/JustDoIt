import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'screens/login_screen.dart';

// ============================================================================
// JUSTDOIT - MAIN.DART
// Find competitions for students, join them, and plan your deadlines.
//
// APP FLOW:
// 1. LoginScreen          (screens/login_screen.dart)          -> Week 6 + Week 14
// 2. SignUpScreen         (screens/signup_screen.dart)         -> Week 7 forms
// 3. HomeScreen           (screens/home_screen.dart)           -> Week 8 state owner
// 4. CompetitionsScreen   (screens/competitions_screen.dart)   -> search + join
// 5. MyCompetitionsScreen (screens/my_competitions_screen.dart)-> joined list
// 6. DashboardScreen      (team_crud_template.dart)            -> Week 14-17 planner
// ============================================================================

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JustDoIt',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.navy,
          primary: AppColors.navy,
        ),
        scaffoldBackgroundColor: AppColors.background,
        useMaterial3: true,
      ),
      // LoginScreen is the first screen of the app
      home: const LoginScreen(),
    );
  }
}
