import 'package:json_annotation/json_annotation.dart';

part 'exercise_info_dto.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class ExerciseInfoPageDto {
  const ExerciseInfoPageDto({
    required this.count,
    required this.results,
    this.next,
  });

  factory ExerciseInfoPageDto.fromJson(Map<String, dynamic> json) =>
      _$ExerciseInfoPageDtoFromJson(json);

  final int count;
  final String? next;
  final List<ExerciseInfoDto> results;

  Map<String, dynamic> toJson() => _$ExerciseInfoPageDtoToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ExerciseInfoDto {
  const ExerciseInfoDto({
    required this.id,
    required this.translations,
    this.category,
    this.muscles = const [],
    this.musclesSecondary = const [],
    this.equipment = const [],
    this.images = const [],
    this.licenseAuthor,
  });

  factory ExerciseInfoDto.fromJson(Map<String, dynamic> json) =>
      _$ExerciseInfoDtoFromJson(json);

  final int id;
  final CategoryDto? category;
  final List<MuscleDto> muscles;
  final List<MuscleDto> musclesSecondary;
  final List<EquipmentDto> equipment;
  final List<ExerciseImageDto> images;
  final List<TranslationDto> translations;
  final String? licenseAuthor;

  Map<String, dynamic> toJson() => _$ExerciseInfoDtoToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class TranslationDto {
  const TranslationDto({
    required this.language,
    required this.name,
    this.description = '',
  });

  factory TranslationDto.fromJson(Map<String, dynamic> json) =>
      _$TranslationDtoFromJson(json);

  final int language;
  final String name;
  final String description;

  Map<String, dynamic> toJson() => _$TranslationDtoToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class CategoryDto {
  const CategoryDto({required this.id, required this.name});

  factory CategoryDto.fromJson(Map<String, dynamic> json) =>
      _$CategoryDtoFromJson(json);

  final int id;
  final String name;

  Map<String, dynamic> toJson() => _$CategoryDtoToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class MuscleDto {
  const MuscleDto({required this.id, required this.name, this.nameEn});

  factory MuscleDto.fromJson(Map<String, dynamic> json) =>
      _$MuscleDtoFromJson(json);

  final int id;
  final String name;
  final String? nameEn;

  String get displayName {
    final english = nameEn;
    return english == null || english.isEmpty ? name : english;
  }

  Map<String, dynamic> toJson() => _$MuscleDtoToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class EquipmentDto {
  const EquipmentDto({required this.id, required this.name});

  factory EquipmentDto.fromJson(Map<String, dynamic> json) =>
      _$EquipmentDtoFromJson(json);

  final int id;
  final String name;

  Map<String, dynamic> toJson() => _$EquipmentDtoToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ExerciseImageDto {
  const ExerciseImageDto({
    required this.id,
    required this.image,
    this.isMain = false,
    this.thumbnails,
  });

  factory ExerciseImageDto.fromJson(Map<String, dynamic> json) =>
      _$ExerciseImageDtoFromJson(json);

  final int id;
  final String image;
  final bool isMain;
  final ThumbnailsDto? thumbnails;

  Map<String, dynamic> toJson() => _$ExerciseImageDtoToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ThumbnailsDto {
  const ThumbnailsDto({this.small, this.medium});

  factory ThumbnailsDto.fromJson(Map<String, dynamic> json) =>
      _$ThumbnailsDtoFromJson(json);

  final String? small;
  final String? medium;

  Map<String, dynamic> toJson() => _$ThumbnailsDtoToJson(this);
}
