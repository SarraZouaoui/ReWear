import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/wardrobe_screen.dart';
import 'providers/wardrobe_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => WardrobeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ReWear',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8F6F1),
      ),
      home: const WardrobeScreen(),
    );
  }
}