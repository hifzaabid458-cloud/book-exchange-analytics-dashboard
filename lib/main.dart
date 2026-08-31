import 'package:flutter/material.dart';

import 'screens/dashboard_screen.dart';

void main() {
  runApp(const BookExchangeDashboard());
}

class BookExchangeDashboard extends StatelessWidget {
  const BookExchangeDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Book Exchange Analytics',

      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),

      home: const DashboardScreen(),
    );
  }
}
