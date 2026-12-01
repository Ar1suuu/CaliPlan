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
  });

  final int id;
  final String name;
  final String description;
  final String category;
  final List<String> muscles;
  final List<String> equipment;
  final String? imageUrl;
  final DateTime cachedAt;

  bool hasMuscle(String muscle) {
    final needle = muscle.toLowerCase();
    return muscles.any((item) => item.toLowerCase() == needle);
  }
}

/// A lightweight result used by search suggestions.
class ExerciseSummary {
  const ExerciseSummary({required this.id, required this.name, this.imageUrl});

  final int id;
  final String name;
  final String? imageUrl;
}
