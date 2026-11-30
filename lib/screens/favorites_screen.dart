
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/outfit.dart';
import '../providers/outfit_provider.dart';
import 'outfit_details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  Future<void> openOutfitDetails(
    BuildContext context,
    Outfit outfit,
  ) async {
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

    final favorites = outfits
        .where((outfit) => outfit.isFavorite)
        .toList();

    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      appBar: AppBar(
        title: const Text('My Favorites'),
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: colors.onSurface,
        elevation: 0,
      ),

      body: favorites.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 65,
                    color: colors.onSurface.withValues(alpha: 0.4),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Aucune tenue favorite',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ajoutez un cœur à vos Looks préférés !',
                    style: TextStyle(
                      color: colors.onSurface.withValues(alpha: 0.6),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final outfit = favorites[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  color: colors.surface,
                  child: ListTile(
                    onTap: () {
                      openOutfitDetails(context, outfit);
                    },
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFFE8DED3),
                      child: const Icon(
                        Icons.checkroom,
                        color: Color(0xFF705C4B),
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
                      '${outfit.clothingIds.length} vêtement(s)',
                      style: TextStyle(
                        color: colors.onSurface.withValues(alpha: 0.65),
                      ),
                    ),
                    trailing: const Icon(
                      Icons.favorite,
                      color: Colors.red,
                    ),
                  ),
                );
              },
            ),
    );
  }
}
