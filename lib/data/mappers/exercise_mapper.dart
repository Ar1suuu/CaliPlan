import '../../core/extensions.dart';
import '../../domain/exercise.dart';
import '../remote/dto/exercise_info_dto.dart';

/// Turns a wger `exerciseinfo` record into the app's domain model.
///
/// wger returns every language in `translations`; English is language 2.
Exercise mapExercise(
  ExerciseInfoDto dto, {
  required DateTime cachedAt,
  bool isFavourite = false,
}) {
  final translation = _englishTranslation(dto);
  final image = _mainImage(dto);

  return Exercise(
    id: dto.id,
    name: translation?.name ?? 'Exercise ${dto.id}',
    description: (translation?.description ?? '').stripHtml(),
    category: dto.category?.name ?? 'Other',
    muscles: _names([...dto.muscles, ...dto.musclesSecondary]),
    equipment: _equipment(dto),
    imageUrl: image == null ? null : _imageUrl(image),
    cachedAt: cachedAt,
    isFavourite: isFavourite,
  );
}

TranslationDto? _englishTranslation(ExerciseInfoDto dto) {
  for (final translation in dto.translations) {
    if (translation.language == 2) {
      return translation;
    }
  }
  if (dto.translations.isEmpty) {
    return null;
  }
  return dto.translations.first;
}

ExerciseImageDto? _mainImage(ExerciseInfoDto dto) {
  for (final image in dto.images) {
    if (image.isMain) {
      return image;
    }
  }
  if (dto.images.isEmpty) {
    return null;
  }
  return dto.images.first;
}

String _imageUrl(ExerciseImageDto image) {
  return image.thumbnails?.medium ?? image.image;
}

List<String> _names(List<MuscleDto> muscles) {
  final seen = <String>{};
  final names = <String>[];
  for (final muscle in muscles) {
    final name = muscle.displayName.trim();
    if (name.isEmpty) {
      continue;
    }
    if (seen.add(name.toLowerCase())) {
      names.add(name);
    }
  }
  return names;
}

List<String> _equipment(ExerciseInfoDto dto) {
  final seen = <String>{};
  final names = <String>[];
  for (final item in dto.equipment) {
    final name = item.name.trim();
    if (name.isEmpty) {
      continue;
    }
    if (seen.add(name.toLowerCase())) {
      names.add(name);
    }
  }
  return names;
}
