
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/outfit.dart';
import '../models/clothing.dart';
import '../providers/outfit_provider.dart';
import '../providers/wardrobe_provider.dart';
import 'outfit_details_screen.dart';
import 'clothing_detail.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  // Ouvrir les détails d'une tenue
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

  // Ouvrir les détails d'un vêtement
  Future<void> openClothingDetails(
    BuildContext context,
    Clothing clothing,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ClothingDetailScreen(
          clothing: clothing,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final outfits = context.watch<OutfitProvider>().outfits;
    final wardrobeProvider = context.watch<WardrobeProvider>();

    final favoriteOutfits = outfits
        .where((outfit) => outfit.isFavorite)
        .toList();

    final favoriteClothes = wardrobeProvider.clothes
        .where((clothing) =>
            wardrobeProvider.isFavorite(clothing.id))
        .toList();

    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,

        appBar: AppBar(
          title: const Text(
            'Mes favoris',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: theme.scaffoldBackgroundColor,
          foregroundColor: colors.onSurface,
          elevation: 0,
        ),

        body: Column(
          children: [
            // Cartes statistiques
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      context,
                      icon: Icons.checkroom,
                      count: favoriteOutfits.length,
                      label: 'Tenues',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      context,
                      icon: Icons.favorite,
                      count: favoriteClothes.length,
                      label: 'Vêtements',
                    ),
                  ),
                ],
              ),
            ),

            // Onglets avec indicateur animé
            TabBar(
              labelColor: colors.primary,
              unselectedLabelColor:
                  colors.onSurface.withValues(alpha: 0.6),
              indicatorColor: colors.primary,
              indicatorWeight: 2.5,
              indicatorSize: TabBarIndicatorSize.label,
              tabs: const [
                Tab(text: 'Tout'),
                Tab(text: 'Tenues'),
                Tab(text: 'Vêtements'),
              ],
            ),

            // Contenu selon l'onglet sélectionné
            Expanded(
              child: TabBarView(
                children: [
                  _buildAllTab(
                    context,
                    favoriteOutfits,
                    favoriteClothes,
                  ),

                  _buildOutfitsTab(
                    context,
                    favoriteOutfits,
                  ),

                  _buildClothesTab(
                    context,
                    favoriteClothes,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Carte statistique
  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required int count,
    required String label,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: colors.primary,
            size: 25,
          ),
          const SizedBox(height: 10),
          Text(
            count.toString().padLeft(2, '0'),
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              color: colors.primary,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  // Onglet Tout
  Widget _buildAllTab(
    BuildContext context,
    List<Outfit> outfits,
    List<Clothing> clothes,
  ) {
    if (outfits.isEmpty && clothes.isEmpty) {
      return _buildEmptyState(
        context,
        'Aucun favori pour le moment',
        'Ajoutez vos tenues et vêtements préférés !',
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (outfits.isNotEmpty) ...[
          _buildSectionTitle(context, 'Mes tenues favorites'),
          const SizedBox(height: 10),
          ...outfits.map(
            (outfit) => _buildOutfitCard(context, outfit),
          ),
          const SizedBox(height: 20),
        ],

        if (clothes.isNotEmpty) ...[
          _buildSectionTitle(context, 'Mes vêtements favoris'),
          const SizedBox(height: 10),
          ...clothes.map(
            (clothing) => _buildClothingCard(context, clothing),
          ),
        ],
      ],
    );
  }

  // Onglet Tenues
  Widget _buildOutfitsTab(
    BuildContext context,
    List<Outfit> outfits,
  ) {
    if (outfits.isEmpty) {
      return _buildEmptyState(
        context,
        'Aucune tenue favorite',
        'Ajoutez un cœur à vos Looks préférés !',
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: outfits.map(
        (outfit) => _buildOutfitCard(context, outfit),
      ).toList(),
    );
  }

  // Onglet Vêtements
  Widget _buildClothesTab(
    BuildContext context,
    List<Clothing> clothes,
  ) {
    if (clothes.isEmpty) {
      return _buildEmptyState(
        context,
        'Aucun vêtement favori',
        'Ajoutez un cœur à vos vêtements préférés !',
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: clothes.map(
        (clothing) => _buildClothingCard(context, clothing),
      ).toList(),
    );
  }

  // Carte d'une tenue
Widget _buildOutfitCard(
  BuildContext context,
  Outfit outfit,
) {
  final colors = Theme.of(context).colorScheme;
  final clothes = context.watch<WardrobeProvider>().clothes;

  final clothingCount = clothes
      .where((clothing) => outfit.clothingIds.contains(clothing.id))
      .length;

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
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        '$clothingCount vêtement(s)',
      ),
      trailing: const Icon(
        Icons.favorite,
        color: Colors.red,
      ),
    ),
  );
}

  // Afficher une image Base64 ou Asset
  Widget _buildClothingImage(
    BuildContext context,
    Clothing clothing,
  ) {
    final colors = Theme.of(context).colorScheme;

    if (clothing.image.startsWith('base64:')) {
      return Image.memory(
        base64Decode(clothing.image.substring(7)),
        width: 55,
        height: 55,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _imagePlaceholder(colors);
        },
      );
    }

    return Image.asset(
      clothing.image,
      width: 55,
      height: 55,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _imagePlaceholder(colors);
      },
    );
  }

  // Image de remplacement en cas d'erreur
  Widget _imagePlaceholder(ColorScheme colors) {
    return Container(
      width: 55,
      height: 55,
      color: colors.surfaceContainerHighest,
      child: const Icon(Icons.checkroom),
    );
  }

  // Carte d'un vêtement
  Widget _buildClothingCard(
    BuildContext context,
    Clothing clothing,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: colors.surface,
      child: ListTile(
        onTap: () {
          openClothingDetails(context, clothing);
        },
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: _buildClothingImage(context, clothing),
        ),
        title: Text(
          clothing.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(clothing.category),
        trailing: const Icon(
          Icons.favorite,
          color: Colors.red,
        ),
      ),
    );
  }

  // Titre d'une section
  Widget _buildSectionTitle(
    BuildContext context,
    String title,
  ) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }

  // Message lorsqu'il n'y a aucun favori
  Widget _buildEmptyState(
    BuildContext context,
    String title,
    String message,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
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
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
