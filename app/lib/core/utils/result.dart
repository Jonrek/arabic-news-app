/// نتيجة عملية قد تفشل، بدل رمي استثناءات عبر طبقات الواجهة.
library;

/// نتيجة ناجحة أو فاشلة.
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;

  T? get valueOrNull => switch (this) {
        Success<T>(:final T value) => value,
        Failure<T>() => null,
      };

  Object? get errorOrNull => switch (this) {
        Success<T>() => null,
        Failure<T>(:final Object error) => error,
      };

  R fold<R>({
    required R Function(T value) onSuccess,
    required R Function(Object error, StackTrace? stack) onFailure,
  }) {
    return switch (this) {
      Success<T>(:final value) => onSuccess(value),
      Failure<T>(:final error, :final stack) => onFailure(error, stack),
    };
  }

  R? when<R>({
    R Function(T value)? success,
    R Function(Object error, StackTrace? stack)? failure,
  }) {
    return switch (this) {
      Success<T>(:final value) => success?.call(value),
      Failure<T>(:final error, :final stack) => failure?.call(error, stack),
    };
  }
}

/// نتيجة ناجحة تحمل قيمة.
final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;

  @override
  String toString() => 'Success($value)';
}

/// نتيجة فاشلة تحمل الخطأ.
final class Failure<T> extends Result<T> {
  const Failure(this.error, [this.stack]);

  final Object error;
  final StackTrace? stack;

  @override
  String toString() => 'Failure($error)';
}
