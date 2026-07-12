import 'app_exception.dart';

/// Exception thrown for general network connectivity issues.
class NetworkException extends AppException {
  const NetworkException(super.message);
}
