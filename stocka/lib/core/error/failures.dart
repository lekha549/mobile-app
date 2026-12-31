/// Base failure class for Clean Architecture domain/data error handling.
abstract class Failure {
  final String message;

  const Failure(this.message);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Failed to load local data.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'Invalid input provided.']);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Requested item was not found.']);
}
