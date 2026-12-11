/// One meal (recipe).
///
/// filter.php and search.php/lookup.php return different amounts of data:
/// - filter.php only gives idMeal, strMeal and strMealThumb.
/// - lookup.php and search.php give the full recipe.
/// That is why the extra fields below can be null.
class Meal {
  final String id;
  final String name;
  final String thumbnail; // image URL

  // Only available in the full recipe:
  final String? category;
  final String? area;
  final String? instructions;
  final String? youtubeUrl;
  final List<String> ingredients; // e.g. "3/4 cup soy sauce"

  Meal({
    required this.id,
    required this.name,
    required this.thumbnail,
    this.category,
    this.area,
    this.instructions,
    this.youtubeUrl,
    this.ingredients = const [],
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    // Ingredients are not a list in the API. They are 20 separate fields:
    // strIngredient1..strIngredient20 and strMeasure1..strMeasure20.
    // We loop from 1 to 20 and keep only the ones that are not empty.
    final ingredients = <String>[];
    for (int i = 1; i <= 20; i++) {
      final name = json['strIngredient$i'];
      final measure = json['strMeasure$i'];
      if (name != null && name.toString().trim().isNotEmpty) {
        ingredients.add('${measure ?? ''} $name'.trim());
      }
    }

    return Meal(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      thumbnail: json['strMealThumb'] ?? '',
      category: json['strCategory'],
      area: json['strArea'],
      instructions: json['strInstructions'],
      youtubeUrl: json['strYoutube'],
      ingredients: ingredients,
    );
  }

  /// Used to save a favorite meal on the device.
  /// We only save the basic fields: when the user opens a favorite,
  /// the full recipe is loaded again from the API with the id.
  Map<String, dynamic> toJson() {
    return {
      'idMeal': id,
      'strMeal': name,
      'strMealThumb': thumbnail,
    };
  }
}
