import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/transaction_provider.dart';
import 'screens/analytics_screen.dart';
import 'screens/create_transaction_screen.dart';
import 'screens/manage_categories_screen.dart';
import 'screens/home_screen.dart';

import 'package:google_fonts/google_fonts.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (context) => TransactionProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Yona Jzdan',
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white, // Set background color to white
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7F3DFF), // Use a purple as seed color
          primary: const Color(0xFF7F3DFF), // Example purple
          secondary: const Color(0xFFF39534), // Example orange
          background: Colors.white, // Example white
        ),
        useMaterial3: true,
        textTheme: TextTheme(
          displayLarge: GoogleFonts.inter(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF14142B)),
          displayMedium: GoogleFonts.inter(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF14142B)),
          bodyLarge: GoogleFonts.inter(
              fontSize: 16,
              color: const Color(0xFF14142B),
              fontWeight: FontWeight.bold),
          bodyMedium: GoogleFonts.inter(
              fontSize: 14, color: const Color(0xFF14142B)),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          selectedItemColor: Color(0xFF7F3DFF),
          unselectedItemColor: Color(0xFF91919F),
          selectedIconTheme: IconThemeData(size: 28), // Bigger icon for selected
          unselectedIconTheme:
              IconThemeData(size: 24), // Smaller icon for unselected
        ),
      ),
      home: const HomeScreen(),
      routes: {
        HomeScreen.routeName: (ctx) => const HomeScreen(),
        CreateTransactionScreen.routeName:
            (ctx) => const CreateTransactionScreen(),
        AnalyticsScreen.routeName: (ctx) => const AnalyticsScreen(),
        ManageCategoriesScreen.routeName:
            (ctx) => const ManageCategoriesScreen(),
      },
    );
  }
}
