
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/clothing.dart';
import '../data/fake_clothes.dart';

class WardrobeProvider extends ChangeNotifier {
  static const String _storageKey = 'rewear_takoua_wardrobe';

  final List<Clothing> _clothes = List.from(fakeClothes);
  final Set<String> _favorites = {};

  List<Clothing> get clothes => List.unmodifiable(_clothes);

  Set<String> get favorites => Set.unmodifiable(_favorites);

  // Restaurer les vêtements et les favoris
  Future<void> loadClothes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedData = prefs.getString(_storageKey);

      if (savedData != null) {
        final Map<String, dynamic> decodedData =
            jsonDecode(savedData);

        final List<dynamic> savedClothes =
            decodedData['clothes'];

        _clothes
          ..clear()
          ..addAll(
            savedClothes.map((item) {
              return Clothing.fromJson(
                Map<String, dynamic>.from(item),
              );
            }),
          );

        final List<dynamic> savedFavorites =
            decodedData['favorites'];

        _favorites
          ..clear()
          ..addAll(savedFavorites.cast<String>());
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Erreur lors du chargement de la garde-robe : $e');
    }
  }

  // Sauvegarder les vêtements et les favoris
  Future<void> _saveClothes() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final data = {
        'clothes': _clothes.map((item) => item.toJson()).toList(),
        'favorites': _favorites.toList(),
      };

      await prefs.setString(
        _storageKey,
        jsonEncode(data),
      );
    } catch (e) {
      debugPrint('Erreur lors de la sauvegarde de la garde-robe : $e');
    }
  }

  // Ajouter un vêtement
  void addClothing(Clothing clothing) {
    _clothes.add(clothing);
    notifyListeners();
    _saveClothes();
  }

  // Supprimer un vêtement
  void removeClothing(String id) {
    _clothes.removeWhere((clothing) => clothing.id == id);
    _favorites.remove(id);
    notifyListeners();
    _saveClothes();
  }

  // Modifier un vêtement
  void updateClothing(Clothing updatedClothing) {
    final index = _clothes.indexWhere(
      (clothing) => clothing.id == updatedClothing.id,
    );

    if (index != -1) {
      _clothes[index] = updatedClothing;
      notifyListeners();
      _saveClothes();
    }
  }

  // Ajouter ou retirer des favoris
  void toggleFavorite(String id) {
    if (_favorites.contains(id)) {
      _favorites.remove(id);
    } else {
      _favorites.add(id);
    }

    notifyListeners();
    _saveClothes();
  }

  // Vérifier si un vêtement est favori
  bool isFavorite(String id) {
    return _favorites.contains(id);
  }
}
