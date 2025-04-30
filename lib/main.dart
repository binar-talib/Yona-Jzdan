import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/transaction_provider.dart';
import 'screens/analytics_screen.dart';
import 'screens/create_transaction_screen.dart';
import 'screens/manage_categories_screen.dart';
import 'screens/home_screen.dart';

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
            displayLarge: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Color(0xFF14142B)),
            displayMedium: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: Color(0xFF14142B)),
            bodyLarge: const TextStyle(fontSize: 16, color: Color(0xFF14142B), fontWeight: FontWeight.bold),
            bodyMedium: const TextStyle(fontSize: 14, color: Color(0xFF14142B)),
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
