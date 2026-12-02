// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exercise_info_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExerciseInfoPageDto _$ExerciseInfoPageDtoFromJson(Map<String, dynamic> json) =>
    ExerciseInfoPageDto(
      count: (json['count'] as num).toInt(),
      results: (json['results'] as List<dynamic>)
          .map((e) => ExerciseInfoDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      next: json['next'] as String?,
    );

Map<String, dynamic> _$ExerciseInfoPageDtoToJson(
  ExerciseInfoPageDto instance,
) => <String, dynamic>{
  'count': instance.count,
  'next': instance.next,
  'results': instance.results,
};

ExerciseInfoDto _$ExerciseInfoDtoFromJson(Map<String, dynamic> json) =>
    ExerciseInfoDto(
      id: (json['id'] as num).toInt(),
      translations: (json['translations'] as List<dynamic>)
          .map((e) => TranslationDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      category: json['category'] == null
          ? null
          : CategoryDto.fromJson(json['category'] as Map<String, dynamic>),
      muscles:
          (json['muscles'] as List<dynamic>?)
              ?.map((e) => MuscleDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      musclesSecondary:
          (json['muscles_secondary'] as List<dynamic>?)
              ?.map((e) => MuscleDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      equipment:
          (json['equipment'] as List<dynamic>?)
              ?.map((e) => EquipmentDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      images:
          (json['images'] as List<dynamic>?)
              ?.map((e) => ExerciseImageDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      licenseAuthor: json['license_author'] as String?,
    );

Map<String, dynamic> _$ExerciseInfoDtoToJson(ExerciseInfoDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'category': instance.category,
      'muscles': instance.muscles,
      'muscles_secondary': instance.musclesSecondary,
      'equipment': instance.equipment,
      'images': instance.images,
      'translations': instance.translations,
      'license_author': instance.licenseAuthor,
    };

TranslationDto _$TranslationDtoFromJson(Map<String, dynamic> json) =>
    TranslationDto(
      language: (json['language'] as num).toInt(),
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
    );

Map<String, dynamic> _$TranslationDtoToJson(TranslationDto instance) =>
    <String, dynamic>{
      'language': instance.language,
      'name': instance.name,
      'description': instance.description,
    };

CategoryDto _$CategoryDtoFromJson(Map<String, dynamic> json) =>
    CategoryDto(id: (json['id'] as num).toInt(), name: json['name'] as String);

Map<String, dynamic> _$CategoryDtoToJson(CategoryDto instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

MuscleDto _$MuscleDtoFromJson(Map<String, dynamic> json) => MuscleDto(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  nameEn: json['name_en'] as String?,
);

Map<String, dynamic> _$MuscleDtoToJson(MuscleDto instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'name_en': instance.nameEn,
};

EquipmentDto _$EquipmentDtoFromJson(Map<String, dynamic> json) =>
    EquipmentDto(id: (json['id'] as num).toInt(), name: json['name'] as String);

Map<String, dynamic> _$EquipmentDtoToJson(EquipmentDto instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

ExerciseImageDto _$ExerciseImageDtoFromJson(Map<String, dynamic> json) =>
    ExerciseImageDto(
      id: (json['id'] as num).toInt(),
      image: json['image'] as String,
      isMain: json['is_main'] as bool? ?? false,
      thumbnails: json['thumbnails'] == null
          ? null
          : ThumbnailsDto.fromJson(json['thumbnails'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ExerciseImageDtoToJson(ExerciseImageDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'image': instance.image,
      'is_main': instance.isMain,
      'thumbnails': instance.thumbnails,
    };

ThumbnailsDto _$ThumbnailsDtoFromJson(Map<String, dynamic> json) =>
    ThumbnailsDto(
      small: json['small'] as String?,
      medium: json['medium'] as String?,
    );

Map<String, dynamic> _$ThumbnailsDtoToJson(ThumbnailsDto instance) =>
    <String, dynamic>{'small': instance.small, 'medium': instance.medium};
