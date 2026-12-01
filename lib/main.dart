
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/wardrobe_provider.dart';
import 'providers/outfit_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/main_navigation_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final wardrobeProvider = WardrobeProvider();
  final outfitProvider = OutfitProvider();
  final themeProvider = ThemeProvider();

  // Restaurer la garde-robe et ses favoris
  await wardrobeProvider.loadClothes();

  // Charger les tenues sauvegardées
  await outfitProvider.loadOutfits();

  // Restaurer le thème choisi
  await themeProvider.loadTheme();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: wardrobeProvider),
        ChangeNotifierProvider.value(value: outfitProvider),
        ChangeNotifierProvider.value(value: themeProvider),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ReWear',
      themeMode: themeProvider.themeMode,

      // Thème clair
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF8F6F1),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF705C4B),
          brightness: Brightness.light,
        ),
      ),

      // Thème sombre
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF181614),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB89B80),
          brightness: Brightness.dark,
          surface: const Color(0xFF25211E),
        ),
      ),

      home: const MainNavigationScreen(),
    );
  }
}
