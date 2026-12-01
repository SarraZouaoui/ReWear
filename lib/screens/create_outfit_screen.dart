
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/outfit.dart';
import '../models/clothing.dart';
import '../providers/outfit_provider.dart';
import '../providers/wardrobe_provider.dart';

class CreateOutfitScreen extends StatefulWidget {
  const CreateOutfitScreen({super.key});

  @override
  State<CreateOutfitScreen> createState() => _CreateOutfitScreenState();
}

class _CreateOutfitScreenState extends State<CreateOutfitScreen> {
  final TextEditingController nameController = TextEditingController();

  final Set<String> selectedClothingIds = {};

  Future<void> saveOutfit() async {
    if (nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Donne un nom à ta tenue')),
      );
      return;
    }

    if (selectedClothingIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sélectionne au moins un vêtement'),
        ),
      );
      return;
    }

    final newOutfit = Outfit(
      name: nameController.text.trim(),
      clothingIds: selectedClothingIds.toList(),
    );

    await context.read<OutfitProvider>().addOutfit(newOutfit);

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  // Afficher les images prédéfinies ou celles de la galerie
  Widget buildClothingImage(Clothing clothing) {
    if (clothing.image.startsWith('base64:')) {
      return Image.memory(
        base64Decode(clothing.image.substring(7)),
        width: 55,
        height: 65,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(
            Icons.checkroom,
            size: 40,
          );
        },
      );
    }

    return Image.asset(
      clothing.image,
      width: 55,
      height: 65,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(
          Icons.checkroom,
          size: 40,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Récupérer tous les vêtements de la garde-robe
    final clothes = context.watch<WardrobeProvider>().clothes;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F1),
      appBar: AppBar(
        title: const Text('Créer une tenue'),
        backgroundColor: const Color(0xFFF8F6F1),
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Nom de la tenue',
                hintText: 'Exemple : Look automne',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Choisir les vêtements',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text('${selectedClothingIds.length} sélectionné(s)'),
              ],
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: clothes.isEmpty
                ? const Center(
                    child: Text('Aucun vêtement dans votre garde-robe'),
                  )
                : ListView.builder(
                    itemCount: clothes.length,
                    itemBuilder: (context, index) {
                      final clothing = clothes[index];

                      final isSelected =
                          selectedClothingIds.contains(clothing.id);

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 5,
                        ),
                        child: CheckboxListTile(
                          value: isSelected,
                          activeColor: const Color(0xFF705C4B),
                          title: Text(clothing.name),
                          subtitle: Text(
                            '${clothing.category} • ${clothing.color} • ${clothing.season}',
                          ),
                          secondary: buildClothingImage(clothing),
                          onChanged: (value) {
                            setState(() {
                              if (value == true) {
                                selectedClothingIds.add(clothing.id);
                              } else {
                                selectedClothingIds.remove(clothing.id);
                              }
                            });
                          },
                        ),
                      );
                    },
                  ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: saveOutfit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF705C4B),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Enregistrer la tenue'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
