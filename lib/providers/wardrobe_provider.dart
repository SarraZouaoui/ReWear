
import 'package:flutter/material.dart';
import '../models/clothing.dart';
import '../data/fake_clothes.dart';

class WardrobeProvider extends ChangeNotifier {
  final List<Clothing> _clothes = List.from(fakeClothes);
  final Set<String> _favorites = {};

  List<Clothing> get clothes => List.unmodifiable(_clothes);

  Set<String> get favorites => Set.unmodifiable(_favorites);

  // Ajouter un vêtement
  void addClothing(Clothing clothing) {
    _clothes.add(clothing);
    notifyListeners();
  }

  // Supprimer un vêtement
  void removeClothing(String id) {
    _clothes.removeWhere((clothing) => clothing.id == id);
    _favorites.remove(id);
    notifyListeners();
  }

  // Modifier un vêtement
  void updateClothing(Clothing updatedClothing) {
    final index = _clothes.indexWhere(
      (clothing) => clothing.id == updatedClothing.id,
    );

    if (index != -1) {
      _clothes[index] = updatedClothing;
      notifyListeners();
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
  }

  // Vérifier si un vêtement est favori
  bool isFavorite(String id) {
    return _favorites.contains(id);
  }
}
