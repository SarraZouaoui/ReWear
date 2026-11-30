
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/clothing.dart';
import '../data/fake_clothes.dart';
import '../providers/theme_provider.dart';
import 'add_clothing_screen.dart';
import 'clothing_detail.dart';

class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({super.key});

  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  String selectedCategory = 'Tout';

  final Set<String> favorites = {};

  final List<String> categories = [
    'Tout',
    'Haut',
    'Manteau',
    'Veste',
    'Robe',
  ];

  // Filtrer les vêtements par catégorie
  List<Clothing> get filteredClothes {
    if (selectedCategory == 'Tout') {
      return fakeClothes;
    }

    return fakeClothes
        .where((clothing) => clothing.category == selectedCategory)
        .toList();
  }

  // Ouvrir le formulaire et récupérer le nouveau vêtement
  Future<void> openAddClothing() async {
    final newClothing = await Navigator.push<Clothing>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddClothingScreen(),
      ),
    );

    if (!mounted) return;

    if (newClothing != null) {
      setState(() {
        fakeClothes.add(newClothing);
      });
    }
  }

  // Ouvrir la page de détail du vêtement sélectionné
  void openClothingDetail(Clothing clothing) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ClothingDetailScreen(
          clothing: clothing,
        ),
      ),
    );
  }

  // Ajouter ou retirer un vêtement des favoris
  void toggleFavorite(Clothing clothing) {
    setState(() {
      if (favorites.contains(clothing.name)) {
        favorites.remove(clothing.name);
      } else {
        favorites.add(clothing.name);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      floatingActionButton: FloatingActionButton(
        onPressed: openAddClothing,
        tooltip: 'Ajouter un vêtement',
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),

              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF514438)
                              : const Color(0xFFE8DED0),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          Icons.checkroom_rounded,
                          color: isDark
                              ? const Color(0xFFF0DCC7)
                              : const Color(0xFF665343),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Text(
                        'ReWear',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.8,
                          color: colors.onSurface,
                        ),
                      ),
                    ],
                  ),

                  // Search and theme buttons
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          onPressed: () {},
                          icon: Icon(
                            Icons.search_rounded,
                            size: 21,
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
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
                            size: 21,
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 19),

              // Page title
              Text(
                'Discover your style',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                  color: colors.onSurface,
                ),
              ),

              const SizedBox(height: 3),

              Text(
                'Find pieces you will love.',
                style: TextStyle(
                  fontSize: 12,
                  color: colors.onSurface.withValues(alpha: 0.6),
                ),
              ),

              const SizedBox(height: 16),

              // Categories
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final isSelected =
                        selectedCategory == category;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedCategory = category;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 17,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? colors.primary
                              : colors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? colors.primary
                                : colors.outline.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            category,
                            style: TextStyle(
                              color: isSelected
                                  ? colors.onPrimary
                                  : colors.onSurface,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 19),

              // Products title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'New arrivals',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
                    ),
                  ),
                  Text(
                    '${filteredClothes.length} items',
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Clothing grid
              Expanded(
                child: filteredClothes.isEmpty
                    ? Center(
                        child: Text(
                          'Aucun vêtement dans cette catégorie.',
                          style: TextStyle(
                            color: colors.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.only(bottom: 20),
                        itemCount: filteredClothes.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 15,
                          mainAxisSpacing: 18,
                          childAspectRatio: 0.62,
                        ),
                        itemBuilder: (context, index) {
                          final clothing = filteredClothes[index];

                          final isFavorite =
                              favorites.contains(clothing.name);

                          return _buildClothingCard(
                            clothing,
                            isFavorite,
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Clothing card
  Widget _buildClothingCard(
    Clothing clothing,
    bool isFavorite,
  ) {
    final colors = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () {
        openClothingDetail(clothing);
      },
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image and favorite button
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    child: Image.asset(
                      clothing.image,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: colors.surfaceContainerHighest,
                          child: Center(
                            child: Icon(
                              Icons.image_not_supported_outlined,
                              size: 35,
                              color: colors.onSurface.withValues(alpha: 0.5),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Favorite button
                  Positioned(
                    top: 10,
                    right: 10,
                    child: GestureDetector(
                      onTap: () {
                        toggleFavorite(clothing);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isFavorite
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: isFavorite
                              ? Colors.red
                              : colors.onSurface,
                          size: 19,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Clothing information
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    clothing.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: colors.onSurface,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    clothing.category,
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurface.withValues(alpha: 0.6),
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    clothing.color,
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurface.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
