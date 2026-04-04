import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'services/firebase_service.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/auth/welcome_screen.dart';
import 'screens/learning/beginner_screen.dart';
import 'screens/community/community_screen.dart';
import 'screens/learning/quiz_screen.dart';
import 'screens/auth/instrument_selection_screen.dart';
import 'screens/learning/chord_learning_screen.dart';
import 'screens/learning/missions_screen.dart';
import 'screens/learning/instrument_learning_screen.dart';
import 'theme/app_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseService().initializeFirebase();
  runApp(const RitmiaApp());
}

class RitmiaApp extends StatelessWidget {
  const RitmiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ritmia',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.vibrantPurple,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: AppColors.backgroundDark,
        useMaterial3: true,
        textTheme: GoogleFonts.interTextTheme(Theme.of(context).textTheme)
            .apply(
              bodyColor: AppColors.textPrimary,
              displayColor: AppColors.textPrimary,
            ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/auth': (context) => const AuthScreen(),
        '/login': (context) => const AuthScreen(), // Alias for now if AuthScreen is the main login
        '/instrument-selection': (context) => const InstrumentSelectionScreen(),
        '/welcome': (context) => const WelcomeScreen(),
        '/beginner': (context) => BeginnerScreen(),
        '/community': (context) => const CommunityScreen(),
        '/quiz': (context) => const QuizScreen(),
        '/chord-learning': (context) => const ChordLearningScreen(),
        '/missions': (context) => const MissionsScreen(),
        '/instrument-learning': (context) => const InstrumentLearningScreen(),
      },
    );
  }
}
