
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/clothing.dart';

class AddClothingScreen extends StatefulWidget {
  final Clothing? clothing;

  const AddClothingScreen({
    super.key,
    this.clothing,
  });

  @override
  State<AddClothingScreen> createState() => _AddClothingScreenState();
}

class _AddClothingScreenState extends State<AddClothingScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController colorController = TextEditingController();

  final ImagePicker imagePicker = ImagePicker();

  String selectedCategory = 'Haut';
  String selectedSeason = 'Été';
  String? selectedImage;

  final List<String> categories = [
    'Haut',
    'Bas',
    'Chaussures',
    'Accessoire',
    'Manteau',
    'Veste',
    'Robe',
  ];

  final List<String> seasons = [
    'Printemps',
    'Été',
    'Automne',
    'Hiver',
  ];

  final List<String> images = [
    'assets/images/pull_maron.png',
    'assets/images/pull_blanc.png',
    'assets/images/image.png',
    'assets/images/veste1.png',
    'assets/images/veste2.png',
    'assets/images/robe_rose.png',
  ];

  @override
  void initState() {
    super.initState();

    final clothing = widget.clothing;

    if (clothing != null) {
      nameController.text = clothing.name;
      colorController.text = clothing.color;
      selectedCategory = clothing.category;
      selectedSeason = clothing.season;
      selectedImage = clothing.image;
    }
  }

  // Fonction 1 : choisir une photo depuis la galerie
  Future<void> pickImageFromGallery() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'La galerie est disponible uniquement sur Android.',
          ),
        ),
      );
      return;
    }

    try {
      final XFile? pickedImage = await imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1200,
      );

      if (pickedImage == null) return;

      // Fonction 2 : encoder la photo pour la sauvegarder
      await saveImageLocally(pickedImage);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de sélectionner cette photo.'),
        ),
      );
    }
  }

  // Fonction 2 : préparer et conserver la photo sélectionnée
  Future<void> saveImageLocally(XFile image) async {
    final bytes = await image.readAsBytes();

    final encodedImage = base64Encode(bytes);

    if (!mounted) return;

    setState(() {
      selectedImage = 'base64:$encodedImage';
    });
  }

  // Afficher une image prédéfinie ou une photo de la galerie
  Widget buildSelectedImage(String image) {
    if (image.startsWith('base64:')) {
      final bytes = base64Decode(image.substring(7));

      return Image.memory(
        bytes,
        fit: BoxFit.contain,
      );
    }

    return Image.asset(
      image,
      fit: BoxFit.contain,
    );
  }

  void saveClothing() {
    if (nameController.text.trim().isEmpty ||
        colorController.text.trim().isEmpty ||
        selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez remplir tous les champs et choisir une photo.',
          ),
        ),
      );
      return;
    }

    final savedClothing = Clothing(
      id: widget.clothing?.id,
      name: nameController.text.trim(),
      category: selectedCategory,
      color: colorController.text.trim(),
      season: selectedSeason,
      image: selectedImage!,
    );

    Navigator.pop(context, savedClothing);
  }

  @override
  void dispose() {
    nameController.dispose();
    colorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.clothing != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Modifier le vêtement' : 'Ajouter un vêtement',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Nom du vêtement',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                hintText: 'Ex : Pull marron',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Catégorie',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: selectedCategory,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedCategory = value;
                  });
                }
              },
            ),

            const SizedBox(height: 20),

            const Text(
              'Couleur',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: colorController,
              decoration: const InputDecoration(
                hintText: 'Ex : Marron',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Saison',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: selectedSeason,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: seasons.map((season) {
                return DropdownMenuItem(
                  value: season,
                  child: Text(season),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedSeason = value;
                  });
                }
              },
            ),

            const SizedBox(height: 20),

            const Text(
              'Photo du vêtement',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Bouton de galerie
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: pickImageFromGallery,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Choisir depuis la galerie'),
              ),
            ),

            const SizedBox(height: 16),

            // Aperçu de la photo sélectionnée
            if (selectedImage != null) ...[
              const Text(
                'Photo sélectionnée',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 10),
              Center(
                child: Container(
                  width: 140,
                  height: 140,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: buildSelectedImage(selectedImage!),
                ),
              ),
              const SizedBox(height: 20),
            ],

            const Text(
              'Ou choisir une image prédéfinie',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),

            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: images.map((image) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedImage = image;
                    });
                  },
                  child: Container(
                    width: 100,
                    height: 110,
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: selectedImage == image
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey,
                        width: selectedImage == image ? 3 : 1,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Image.asset(
                      image,
                      fit: BoxFit.contain,
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveClothing,
                child: Text(
                  isEditing
                      ? 'Enregistrer les modifications'
                      : 'Ajouter le vêtement',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
