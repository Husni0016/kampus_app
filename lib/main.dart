import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Import Screen
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kampus App',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF020617),
        useMaterial3: true,
        // Set Font Global
        textTheme: GoogleFonts.plusJakartaSansTextTheme(),
      ),
      // Cek Token saat aplikasi mulai
      home: FutureBuilder(
        future: SharedPreferences.getInstance(),
        builder: (context, snapshot) {
          // 1. Sedang Loading (Cek Token)
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          
          // 2. Selesai Loading
          final prefs = snapshot.data as SharedPreferences;
          final token = prefs.getString('token');

          // 3. Arahkan: Jika ada token -> Dashboard, Jika tidak -> Login
          return token != null ? DashboardScreen() : LoginScreen();
        },
      ),
    );
  }
}