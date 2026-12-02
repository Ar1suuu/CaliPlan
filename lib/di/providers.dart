import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/remote/wger_api.dart';

/// Shared HTTP client: one base URL and timeouts for every wger call.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: wgerBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: const {'Accept': 'application/json'},
    ),
  );
  ref.onDispose(dio.close);
  return dio;
}, name: 'dio');

final wgerApiProvider = Provider<WgerApi>((ref) {
  return WgerApi(ref.watch(dioProvider));
}, name: 'wgerApi');
