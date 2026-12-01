
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/clothing.dart';
import '../providers/wardrobe_provider.dart';
import 'add_clothing_screen.dart';

class ClothingDetailScreen extends StatefulWidget {
  final Clothing clothing;

  const ClothingDetailScreen({
    super.key,
    required this.clothing,
  });

  @override
  State<ClothingDetailScreen> createState() =>
      _ClothingDetailScreenState();
}

class _ClothingDetailScreenState extends State<ClothingDetailScreen> {
  late Clothing clothing;

  @override
  void initState() {
    super.initState();
    clothing = widget.clothing;
  }

  // Afficher une image prédéfinie ou une photo de la galerie
  Widget buildClothingImage(String image) {
    if (image.startsWith('base64:')) {
      final bytes = base64Decode(image.substring(7));

      return Image.memory(
        bytes,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.broken_image);
        },
      );
    }

    return Image.asset(
      image,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(Icons.image_not_supported_outlined);
      },
    );
  }

  // Modifier le vêtement
  Future<void> editClothing() async {
    final updatedClothing = await Navigator.push<Clothing>(
      context,
      MaterialPageRoute(
        builder: (context) => AddClothingScreen(
          clothing: clothing,
        ),
      ),
    );

    if (!mounted || updatedClothing == null) return;

    context.read<WardrobeProvider>().updateClothing(updatedClothing);

    setState(() {
      clothing = updatedClothing;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Vêtement modifié avec succès !'),
      ),
    );
  }

  // Supprimer le vêtement
  Future<void> deleteClothing() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Supprimer le vêtement ?'),
          content: const Text(
            'Voulez-vous vraiment supprimer ce vêtement de votre garde-robe ?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirm != true) return;

    context.read<WardrobeProvider>().removeClothing(clothing.id);

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final wardrobeProvider = context.watch<WardrobeProvider>();
    final isFavorite = wardrobeProvider.isFavorite(clothing.id);

    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail du vêtement'),
        actions: [
          IconButton(
            onPressed: () {
              context.read<WardrobeProvider>().toggleFavorite(clothing.id);
            },
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : null,
            ),
            tooltip: isFavorite
                ? 'Retirer des favoris'
                : 'Ajouter aux favoris',
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image du vêtement
            Container(
              width: double.infinity,
              height: 300,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(20),
              ),
              child: buildClothingImage(clothing.image),
            ),

            const SizedBox(height: 25),

            // Nom et catégorie
            Text(
              clothing.name,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              clothing.category,
              style: TextStyle(
                fontSize: 16,
                color: colorScheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 25),

            // Informations du vêtement
            const Text(
              'Informations',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            _buildInfoCard(
              icon: Icons.palette_outlined,
              label: 'Couleur',
              value: clothing.color,
            ),

            const SizedBox(height: 12),

            _buildInfoCard(
              icon: Icons.wb_sunny_outlined,
              label: 'Saison',
              value: clothing.season,
            ),

            const SizedBox(height: 30),

            // Bouton modifier
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: editClothing,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Modifier le vêtement'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Bouton supprimer
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: deleteClothing,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Supprimer le vêtement'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Retour
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Retour à ma garde-robe'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(icon, size: 25),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
