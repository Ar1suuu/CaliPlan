/// Outcome of a repository operation.
///
/// Repositories return this instead of throwing, so the UI can show a retry
/// state without knowing about Dio or SQLite.
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;

  bool get isFailure => this is Failure<T>;

  T? get valueOrNull {
    final current = this;
    return current is Success<T> ? current.value : null;
  }

  String? get messageOrNull {
    final current = this;
    return current is Failure<T> ? current.message : null;
  }
}

final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;
}

final class Failure<T> extends Result<T> {
  const Failure(this.message, {this.cause});

  final String message;
  final Object? cause;
}
