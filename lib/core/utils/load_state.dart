/// Explicit async state, used instead of ad-hoc booleans so each independent
/// operation (model download, MealDB, Gemini, ...) can be reasoned about on
/// its own without a single shared `isLoading` flag hiding what's actually
/// happening.
sealed class LoadState<T> {
  const LoadState();
}

class Idle<T> extends LoadState<T> {
  const Idle();
}

class Loading<T> extends LoadState<T> {
  const Loading();
}

class Success<T> extends LoadState<T> {
  const Success(this.data);
  final T data;
}

class Empty<T> extends LoadState<T> {
  const Empty();
}

class Failure<T> extends LoadState<T> {
  const Failure(this.message);
  final String message;
}
