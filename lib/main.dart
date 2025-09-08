// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uangly/screen/home_page.dart';
import 'package:uangly/screen/login_page.dart';
import 'package:uangly/utilits/splashscreen.dart';
import 'package:intl/date_symbol_data_local.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);

  await Supabase.initialize(
    url: 'https://ptdhvqxvizzoqxwxedrz.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InB0ZGh2cXh2aXp6b3F4d3hlZHJ6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTI5Mzk0MTMsImV4cCI6MjA2ODUxNTQxM30.W1C9zeuS8xWM2D8gqSTFF58WxW2GMpKYx-93MfjVpu8',
  );

  runApp(const FinanceApp());
}

class FinanceApp extends StatelessWidget {
  const FinanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF1A237E),
        colorScheme: ColorScheme.dark(
          primary: const Color(0xFF1A237E),
          secondary: Colors.cyanAccent.shade700,
          surface: const Color(0xFF1E1E2D),
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      home: const SplashScreen(), // Akan ganti ke AuthGate setelah splash
      routes: {
        '/home': (context) => const HomePage(),
        '/login': (context) => const LoginPage(),
      },
    );
  }
}
