/// One meal category, for example "Seafood" or "Dessert".
/// Data comes from: /categories.php
class Category {
  final String id;
  final String name;
  final String thumbnail; // image URL
  final String description;

  Category({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.description,
  });

  /// Turns one JSON object from the API into a Category.
  /// `?? ''` gives an empty string if a field is missing (null).
  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['idCategory'] ?? '',
      name: json['strCategory'] ?? '',
      thumbnail: json['strCategoryThumb'] ?? '',
      description: json['strCategoryDescription'] ?? '',
    );
  }
}
