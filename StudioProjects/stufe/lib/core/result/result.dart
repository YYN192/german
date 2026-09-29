/// A value-or-failure returned across repository boundaries.
///
/// Repositories never throw to their callers: they return [Ok] or [Err].
sealed class Result<T> {
  const Result();

  /// Runs [ok] or [err] depending on the variant.
  R when<R>({
    required R Function(T value) ok,
    required R Function(Failure failure) err,
  }) {
    return switch (this) {
      Ok<T>(:final value) => ok(value),
      Err<T>(:final failure) => err(failure),
    };
  }

  /// The value, or `null` for an [Err].
  T? get valueOrNull => switch (this) {
    Ok<T>(:final value) => value,
    Err<T>() => null,
  };

  /// Returns the value or throws a [StateError] with the failure message.
  T get requireValue => switch (this) {
    Ok<T>(:final value) => value,
    Err<T>(:final failure) => throw StateError(failure.message),
  };
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}

sealed class Failure {
  const Failure(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class ContentFailure extends Failure {
  const ContentFailure(super.message);
}

final class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

final class SpeechFailure extends Failure {
  const SpeechFailure(super.message);
}

final class BackupFailure extends Failure {
  const BackupFailure(super.message);
}
