
class Clothing {
  final String id;
  final String name;
  final String category;
  final String color;
  final String season;
  final String image;

  static int _idCounter = 0;

  static String _generateId() {
    return '${DateTime.now().microsecondsSinceEpoch}_${_idCounter++}';
  }

  Clothing({
    String? id,
    required this.name,
    required this.category,
    required this.color,
    required this.season,
    required this.image,
  }) : id = id ?? _generateId();

  // Transformer un vêtement en JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'color': color,
      'season': season,
      'image': image,
    };
  }

  // Reconstruire un vêtement depuis JSON
  factory Clothing.fromJson(Map<String, dynamic> json) {
    return Clothing(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      color: json['color'] as String,
      season: json['season'] as String,
      image: json['image'] as String,
    );
  }
}
