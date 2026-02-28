import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uniflow/screens/main_layout.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await NotificationService().init();
    print("Bildirim servisi başarıyla kuruldu.");
  } catch (e) {
    // İkon bozuk olsa bile artık uygulama açılacak!
    print("BİLDİRİM HATASI (Uygulama yine de açılıyor): $e");
  }
  runApp(const UniFlowApp());
}

class UniFlowApp extends StatelessWidget {
  const UniFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'UniFlow',

      //---- LIGHT MODE ----
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.light,
        ),

        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.black87,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: false,
          fillColor: Colors.grey[100],
          labelStyle: TextStyle(color: Colors.black87),
          hintStyle: TextStyle(color: Colors.black38),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),

        textTheme: GoogleFonts.outfitTextTheme(
          ThemeData.light().textTheme,
        ).copyWith(bodyLarge: TextStyle(color: Colors.black87)),
      ),

      //-------- DARK MODE ------------
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF121212),
        cardTheme: const CardThemeData(color: Color(0xFF1E1E1E)),

        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: false,
          fillColor: Colors.white10,
          labelStyle: TextStyle(color: Colors.white70),
          hintStyle: TextStyle(color: Colors.white38),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),

        textTheme: GoogleFonts.outfitTextTheme(
          ThemeData.dark().textTheme,
        ).copyWith(bodyLarge: TextStyle(color: Colors.white)),
      ),
      themeMode: ThemeMode.system,
      home: const MainLayout(),
    );
  }
}
