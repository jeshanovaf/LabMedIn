import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:labmedin/core/router/role_router.dart';

const _pear = Color(0xFFCBD83B);
const _indigo = Color(0xFFA88AED);
const _ivory = Color(0xFFFFFEEC);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);

  await Supabase.initialize(
    url: 'https://twpknaraezoiuqgnpnep.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InR3cGtuYXJhZXpvaXVxZ25wbmVwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjYwNDM4ODEsImV4cCI6MjA4MTYxOTg4MX0.1mmEz6lCeRevUSkBwmxGk-C6iTa7Tc-WEHHpXqhvuMs',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = const ColorScheme.light(
      primary: _indigo,
      onPrimary: Color(0xFF221A33),
      secondary: _pear,
      onSecondary: Color(0xFF221A33),
      surface: _ivory,
      onSurface: Color(0xFF221A33),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LabMedin',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: _ivory,
        appBarTheme: const AppBarTheme(
          backgroundColor: _ivory,
          foregroundColor: Color(0xFF221A33),
          elevation: 0,
          centerTitle: true,
        ),
        iconTheme: const IconThemeData(color: Color(0xFF221A33)),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0.6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          labelStyle: const TextStyle(color: Color(0xFF221A33)),
          hintStyle: TextStyle(
            color: const Color(0xFF221A33).withValues(alpha: 140 / 255),
          ),
          prefixIconColor: _indigo,
          suffixIconColor: _indigo,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: _indigo.withValues(alpha: 70 / 255)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: _indigo.withValues(alpha: 50 / 255)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _indigo, width: 1.6),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: _indigo,
            foregroundColor: const Color(0xFF221A33),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF221A33),
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      home: const RoleRouter(),
    );
  }
}
