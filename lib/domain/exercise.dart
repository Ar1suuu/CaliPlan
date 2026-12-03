/// A full exercise cached from the wger API.
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.muscles,
    required this.equipment,
    required this.cachedAt,
    this.imageUrl,
    this.isFavourite = false,
  });

  final int id;
  final String name;
  final String description;
  final String category;
  final List<String> muscles;
  final List<String> equipment;
  final String? imageUrl;
  final DateTime cachedAt;
  final bool isFavourite;

  bool hasMuscle(String muscle) {
    final needle = muscle.toLowerCase();
    return muscles.any((item) => item.toLowerCase() == needle);
  }

  Exercise copyWith({
    String? name,
    String? description,
    String? category,
    List<String>? muscles,
    List<String>? equipment,
    String? imageUrl,
    DateTime? cachedAt,
    bool? isFavourite,
  }) {
    return Exercise(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      muscles: muscles ?? this.muscles,
      equipment: equipment ?? this.equipment,
      imageUrl: imageUrl ?? this.imageUrl,
      cachedAt: cachedAt ?? this.cachedAt,
      isFavourite: isFavourite ?? this.isFavourite,
    );
  }
}

/// A lightweight result used by search suggestions.
class ExerciseSummary {
  const ExerciseSummary({required this.id, required this.name, this.imageUrl});

  final int id;
  final String name;
  final String? imageUrl;
}
