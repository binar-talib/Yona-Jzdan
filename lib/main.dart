import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/transaction_provider.dart';
import 'screens/analytics_screen.dart';
import 'screens/create_transaction_screen.dart';
import 'screens/manage_categories_screen.dart';
import 'screens/home_screen.dart';
import 'screens/expenses_screen.dart';
import 'screens/total_expense_screen.dart';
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
      title: 'Finance Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF6F6F6), // Light gray background
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7F3DFF), // Purple as seed color
          primary: const Color(0xFF7F3DFF), // Purple
          secondary: const Color(0xFFF39534), // Orange
          error: const Color(0xFFFD3C4A), // Red for expenses
          background: const Color(0xFFF6F6F6), // Light gray
        ),
        cardTheme: CardTheme(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 2,
        ),
        textTheme: TextTheme(
          displayLarge: GoogleFonts.inter(fontSize: 30, fontWeight: FontWeight.bold, color: const Color(0xFF14142B)),
          displayMedium: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFF14142B)),
          displaySmall: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF14142B)),
          headlineMedium: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF14142B)),
          headlineSmall: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF14142B)),
          titleLarge: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF14142B)),
          titleMedium: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: const Color(0xFF14142B)),
          bodyLarge: GoogleFonts.inter(fontSize: 16, color: const Color(0xFF14142B)),
          bodyMedium: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF14142B)),
          labelMedium: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF91919F)), // Subtitle/label text
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: const Color(0xFF7F3DFF),
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          selectedItemColor: Color(0xFF7F3DFF),
          unselectedItemColor: Color(0xFF91919F),
          showSelectedLabels: true,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          selectedIconTheme: IconThemeData(size: 28), 
          unselectedIconTheme: IconThemeData(size: 24),
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
      routes: {
        HomeScreen.routeName: (ctx) => const HomeScreen(),
        ExpensesScreen.routeName: (ctx) => const ExpensesScreen(),
        TotalExpenseScreen.routeName: (ctx) =>  TotalExpenseScreen(),
        CreateTransactionScreen.routeName: (ctx) => const CreateTransactionScreen(),
        AnalyticsScreen.routeName: (ctx) => const AnalyticsScreen(),
        ManageCategoriesScreen.routeName: (ctx) => const ManageCategoriesScreen(),
      },
    );
  }
}