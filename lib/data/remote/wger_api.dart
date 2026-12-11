import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'dto/exercise_info_dto.dart';

part 'wger_api.g.dart';

const String wgerBaseUrl = 'https://wger.de/api/v2/';

/// Read-only wger endpoints used by the exercise feed.
@RestApi()
abstract class WgerApi {
  factory WgerApi(Dio dio, {String baseUrl}) = _WgerApi;

  @GET('exerciseinfo/')
  Future<ExerciseInfoPageDto> getExercises({
    @Query('language') int language = 2,
    @Query('limit') int limit = 100,
    @Query('offset') int offset = 0,
  });
}
