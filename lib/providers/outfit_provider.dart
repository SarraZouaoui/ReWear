
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/outfit.dart';

class OutfitProvider extends ChangeNotifier {
  static const String _storageKey = 'rewear_sarra_outfits';

  List<Outfit> _outfits = [];

  List<Outfit> get outfits => _outfits;

  // Restaurer les tenues sauvegardées
  Future<void> loadOutfits() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedData = prefs.getString(_storageKey);

      if (savedData != null) {
        final List<dynamic> decodedData = jsonDecode(savedData);

        _outfits = decodedData.map((item) {
          return Outfit.fromJson(
            Map<String, dynamic>.from(item),
          );
        }).toList();
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Erreur lors du chargement des tenues : $e');
    }
  }

  // Sauvegarder les tenues
  Future<void> _saveOutfits() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final encodedData = jsonEncode(
        _outfits.map((outfit) => outfit.toJson()).toList(),
      );

      await prefs.setString(_storageKey, encodedData);
    } catch (e) {
      debugPrint('Erreur lors de la sauvegarde des tenues : $e');
    }
  }

  // Ajouter une tenue
  Future<void> addOutfit(Outfit outfit) async {
    _outfits.add(outfit);
    notifyListeners();
    await _saveOutfits();
  }

  // Modifier une tenue
  Future<void> updateOutfit(Outfit outfit) async {
    final index = _outfits.indexWhere(
      (item) => item.id == outfit.id,
    );

    if (index != -1) {
      _outfits[index] = outfit;
      notifyListeners();
      await _saveOutfits();
    }
  }

  // Supprimer une tenue
  Future<void> deleteOutfit(String outfitId) async {
    _outfits.removeWhere(
      (item) => item.id == outfitId,
    );

    notifyListeners();
    await _saveOutfits();
  }

  // Ajouter ou retirer des favoris
  Future<void> toggleFavorite(String outfitId) async {
    final index = _outfits.indexWhere(
      (item) => item.id == outfitId,
    );

    if (index != -1) {
      _outfits[index].isFavorite =
          !_outfits[index].isFavorite;

      notifyListeners();
      await _saveOutfits();
    }
  }
}
