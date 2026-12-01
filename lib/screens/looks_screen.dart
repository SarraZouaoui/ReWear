
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/outfit.dart';
import '../providers/outfit_provider.dart';
import '../providers/wardrobe_provider.dart';
import '../providers/theme_provider.dart';
import 'create_outfit_screen.dart';
import 'outfit_details_screen.dart';

class LooksScreen extends StatefulWidget {
  const LooksScreen({super.key});

  @override
  State<LooksScreen> createState() => _LooksScreenState();
}

class _LooksScreenState extends State<LooksScreen> {
  Future<void> openCreateOutfit() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CreateOutfitScreen(),
      ),
    );
  }

  Future<void> openOutfitDetails(Outfit outfit) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OutfitDetailsScreen(
          outfit: outfit,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final outfits = context.watch<OutfitProvider>().outfits;
    final clothes = context.watch<WardrobeProvider>().clothes;

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      appBar: AppBar(
        title: const Text('Mes Looks'),
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: colors.onSurface,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: isDark
                ? 'Activer le thème clair'
                : 'Activer le thème sombre',
            onPressed: () {
              context.read<ThemeProvider>().toggleTheme();
            },
            icon: Icon(
              isDark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
          ),
        ],
      ),

      body: outfits.isEmpty
          ? Center(
              child: Text(
                'Aucune tenue créée pour le moment',
                style: TextStyle(
                  fontSize: 16,
                  color: colors.onSurface,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: outfits.length,
              itemBuilder: (context, index) {
                final outfit = outfits[index];

                final clothingCount = clothes
                    .where(
                      (clothing) =>
                          outfit.clothingIds.contains(clothing.id),
                    )
                    .length;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  color: colors.surface,
                  child: ListTile(
                    onTap: () {
                      openOutfitDetails(outfit);
                    },
                    leading: CircleAvatar(
                      backgroundColor: isDark
                          ? const Color(0xFF514438)
                          : const Color(0xFFE8DED3),
                      child: Icon(
                        Icons.checkroom,
                        color: isDark
                            ? const Color(0xFFF0DCC7)
                            : const Color(0xFF705C4B),
                      ),
                    ),
                    title: Text(
                      outfit.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                    ),
                    subtitle: Text(
                      '$clothingCount vêtement(s)',
                      style: TextStyle(
                        color: colors.onSurface.withValues(alpha: 0.65),
                      ),
                    ),
                    trailing: Icon(
                      outfit.isFavorite
                          ? Icons.favorite
                          : Icons.arrow_forward_ios,
                      color: outfit.isFavorite
                          ? Colors.red
                          : colors.onSurface.withValues(alpha: 0.5),
                      size: 20,
                    ),
                  ),
                );
              },
            ),

      floatingActionButton: FloatingActionButton(
        heroTag: 'looksFab',
        onPressed: openCreateOutfit,
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        child: const Icon(Icons.add),
      ),
    );
  }
}
