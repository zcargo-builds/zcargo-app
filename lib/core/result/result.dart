import '../api/api_exception.dart';

/// نتيجة مغلقة: نجاح أو خطأ. لا استثناءات تعبر طبقة البيانات.
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;

  T? get valueOrNull => this is Success<T> ? (this as Success<T>).value : null;
  ApiException? get errorOrNull => this is Err<T> ? (this as Err<T>).error : null;

  R fold<R>(R Function(T value) onSuccess, R Function(ApiException error) onError) {
    final Result<T> self = this;
    return switch (self) {
      Success<T>(value: final v) => onSuccess(v),
      Err<T>(error: final e) => onError(e),
    };
  }
}

final class Success<T> extends Result<T> {
  final T value;
  const Success(this.value);
}

final class Err<T> extends Result<T> {
  final ApiException error;
  const Err(this.error);
}
