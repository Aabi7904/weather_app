import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Weather',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        // Define a text theme for a more modern look
        textTheme: const TextTheme(
          headlineLarge: TextStyle(fontSize: 48.0, fontWeight: FontWeight.bold, color: Colors.white, shadows: [Shadow(blurRadius: 5.0, color: Colors.black26, offset: Offset(2, 2))]),
          headlineMedium: TextStyle(fontSize: 24.0, color: Colors.white, shadows: [Shadow(blurRadius: 3.0, color: Colors.black26, offset: Offset(1, 1))]),
          bodyMedium: TextStyle(fontSize: 18.0, color: Colors.white, shadows: [Shadow(blurRadius: 3.0, color: Colors.black26, offset: Offset(1, 1))]),
        ),
      ),
      home: HomeScreen(),
    );
  }
}
