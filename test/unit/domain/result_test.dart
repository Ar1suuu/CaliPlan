import 'package:caliplan/domain/result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Result', () {
    test('Success exposes its value', () {
      const Result<int> result = Success(42);

      expect(result.isSuccess, isTrue);
      expect(result.isFailure, isFalse);
      expect(result.valueOrNull, 42);
      expect(result.messageOrNull, isNull);
    });

    test('Failure exposes a message and no value', () {
      const Result<int> result = Failure('offline');

      expect(result.isSuccess, isFalse);
      expect(result.isFailure, isTrue);
      expect(result.valueOrNull, isNull);
      expect(result.messageOrNull, 'offline');
    });

    test('Failure keeps the optional cause', () {
      final cause = Exception('socket closed');
      final result = Failure<int>('offline', cause: cause);

      expect(result.cause, same(cause));
    });
  });
}
