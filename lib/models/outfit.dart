
class Outfit {
  final String id;
  String name;
  final List<String> clothingIds;
  bool isFavorite;
  final DateTime createdAt;

  Outfit({
    String? id,
    required this.name,
    required this.clothingIds,
    this.isFavorite = false,
    DateTime? createdAt,
  })  : id = id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        createdAt = createdAt ?? DateTime.now();

  // Convertir une tenue en JSON pour la sauvegarde
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'clothingIds': clothingIds,
      'isFavorite': isFavorite,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Reconstruire une tenue depuis le JSON sauvegardé
  factory Outfit.fromJson(Map<String, dynamic> json) {
    return Outfit(
      id: json['id'] as String,
      name: json['name'] as String,
      clothingIds: List<String>.from(json['clothingIds']),
      isFavorite: json['isFavorite'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
