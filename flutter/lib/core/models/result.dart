sealed class Result<T, E> {
  const Result();
}

final class Success<T, E> extends Result<T, E> {
  final T value;
  const Success(this.value);
}

final class Failure<T, E> extends Result<T, E> {
  final E exception;
  final dynamic data;
  const Failure(this.exception, {this.data});
}

class ApiError {
  final String errorCode;
  const ApiError(this.errorCode);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ApiError && other.errorCode == errorCode;
  }

  @override
  int get hashCode => errorCode.hashCode;
}
