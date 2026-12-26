import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_env.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseReady = false;
  try {
    await Firebase.initializeApp(options: firebaseOptionsFromEnvironment());
    firebaseReady = true;
  } catch (_) {
    // La app conserva el modo local mientras el propietario configura Firebase.
  }
  runApp(LenFlixApp(firebaseReady: firebaseReady));
}

class LenFlixApp extends StatelessWidget {
  const LenFlixApp({super.key, required this.firebaseReady});
  final bool firebaseReady;

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF080808),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFFE50914),
        secondary: Color(0xFFE50914),
        surface: Color(0xFF181818),
      ),
      useMaterial3: true,
    );
    return MaterialApp(
      title: 'LenFlix',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        textTheme: GoogleFonts.manropeTextTheme(base.textTheme).apply(
          bodyColor: Colors.white,
          displayColor: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF080808),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: HomeScreen(firebaseReady: firebaseReady),
    );
  }
}
