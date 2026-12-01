
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/clothing.dart';
import '../providers/wardrobe_provider.dart';
import '../providers/theme_provider.dart';
import 'add_clothing_screen.dart';
import 'clothing_detail.dart';
import 'weather_screen.dart';

class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({super.key});

  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  String selectedCategory = 'Tout';
  String selectedSeason = 'Toutes les saisons';

  bool isSearching = false;

  final TextEditingController searchController =
      TextEditingController();

  final List<String> categories = [
    'Tout',
    'Haut',
    'Bas',
    'Chaussures',
    'Accessoire',
    'Manteau',
    'Veste',
    'Robe',
  ];

  final List<String> seasons = [
    'Toutes les saisons',
    'Printemps',
    'Été',
    'Automne',
    'Hiver',
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Afficher une image prédéfinie ou une photo de la galerie
  Widget buildClothingImage(String image) {
    if (image.startsWith('base64:')) {
      try {
        final bytes = base64Decode(image.substring(7));

        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return const Icon(Icons.broken_image);
          },
        );
      } catch (e) {
        return const Icon(Icons.broken_image);
      }
    }

    return Image.asset(
      image,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Center(
            child: Icon(
              Icons.image_not_supported_outlined,
              size: 35,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.5),
            ),
          ),
        );
      },
    );
  }

  // Filtrage par catégorie, saison et recherche
  List<Clothing> getFilteredClothes(List<Clothing> clothes) {
    final query = searchController.text.trim().toLowerCase();

    return clothes.where((clothing) {
      final matchesCategory = selectedCategory == 'Tout' ||
          clothing.category == selectedCategory;

      final matchesSeason = selectedSeason == 'Toutes les saisons' ||
          clothing.season == selectedSeason;

      final matchesSearch =
          clothing.name.toLowerCase().contains(query) ||
          clothing.category.toLowerCase().contains(query) ||
          clothing.color.toLowerCase().contains(query) ||
          clothing.season.toLowerCase().contains(query);

      return matchesCategory && matchesSeason && matchesSearch;
    }).toList();
  }

  // Ouvrir le formulaire d'ajout
  Future<void> openAddClothing() async {
    final newClothing = await Navigator.push<Clothing>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddClothingScreen(),
      ),
    );

    if (!mounted) return;

    if (newClothing != null) {
      context.read<WardrobeProvider>().addClothing(newClothing);
    }
  }

  // Ouvrir les détails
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final provider = context.watch<WardrobeProvider>();
    final clothes = getFilteredClothes(provider.clothes);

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

              //Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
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

                    // Search, theme and weather buttons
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
                            tooltip: isSearching
                                ? 'Fermer la recherche'
                                : 'Rechercher',
                            onPressed: () {
                              setState(() {
                                isSearching = !isSearching;

                                if (!isSearching) {
                                  searchController.clear();
                                }
                              });
                            },
                            icon: Icon(
                              isSearching
                                  ? Icons.close_rounded
                                  : Icons.search_rounded,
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
                            tooltip: 'Météo',
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const WeatherScreen(),
                                ),
                              );
                            },
                            icon: Icon(
                              Icons.wb_cloudy_outlined,
                              size: 21,
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),


              // Search field
              if (isSearching) ...[
                const SizedBox(height: 15),

                TextField(
                  controller: searchController,
                  onChanged: (value) {
                    setState(() {});
                  },
                  decoration: InputDecoration(
                    hintText: 'Nom, couleur, catégorie, saison...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              searchController.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close),
                          )
                        : null,
                    filled: true,
                    fillColor: colors.surface,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],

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
                    final isSelected = selectedCategory == category;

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

              const SizedBox(height: 14),

              // Season dropdown
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: colors.outline.withValues(alpha: 0.3),
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedSeason,
                    isExpanded: true,
                    icon: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: colors.primary,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    dropdownColor: colors.surface,
                    style: TextStyle(
                      fontSize: 13,
                      color: colors.onSurface,
                    ),
                    items: seasons.map((season) {
                      return DropdownMenuItem<String>(
                        value: season,
                        child: Row(
                          children: [
                            Icon(
                              Icons.wb_sunny_outlined,
                              size: 18,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 10),
                            Text(season),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value == null) return;

                      setState(() {
                        selectedSeason = value;
                      });
                    },
                  ),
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
                    '${clothes.length} items',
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
                child: clothes.isEmpty
                    ? Center(
                        child: Text(
                          searchController.text.isNotEmpty ||
                                  selectedSeason != 'Toutes les saisons' ||
                                  selectedCategory != 'Tout'
                              ? 'Aucun vêtement trouvé avec ces filtres.'
                              : 'Aucun vêtement dans votre garde-robe.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: colors.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.only(bottom: 20),
                        itemCount: clothes.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 15,
                          mainAxisSpacing: 18,
                          childAspectRatio: 0.62,
                        ),
                        itemBuilder: (context, index) {
                          final clothing = clothes[index];

                          final isFavorite =
                              provider.isFavorite(clothing.id);

                          return _buildClothingCard(
                            clothing,
                            isFavorite,
                            provider,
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
    WardrobeProvider provider,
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
                    child: buildClothingImage(clothing.image),
                  ),

                  // Favorite button
                  Positioned(
                    top: 10,
                    right: 10,
                    child: GestureDetector(
                      onTap: () {
                        provider.toggleFavorite(clothing.id);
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
