/// Every error the UI can see. Repositories turn all exceptions into one of these.
sealed class AppFailure implements Exception {
  const AppFailure(this.code, this.message);

  /// Stable code, matching the server's error codes.
  final String code;

  /// Short, friendly text that can be shown to guests.
  final String message;

  @override
  String toString() => '$runtimeType($code): $message';
}

class NetworkFailure extends AppFailure {
  const NetworkFailure([String message = 'No connection. Check your internet and try again.'])
    : super('NETWORK', message);
}

class AuthFailure extends AppFailure {
  const AuthFailure([String message = 'Please sign in again.']) : super('AUTH', message);
}

class ValidationFailure extends AppFailure {
  const ValidationFailure(String message) : super('VALIDATION', message);
}

class InsufficientBalanceFailure extends AppFailure {
  const InsufficientBalanceFailure(this.shortByFils)
    : super('INSUFFICIENT_BALANCE', 'Not enough balance. Nothing was charged.');

  final int shortByFils;
}

class SoldOutFailure extends AppFailure {
  const SoldOutFailure(String itemName) : super('SOLD_OUT', '$itemName is sold out right now.');
}

/// A feature the live backend does not have yet (top-up until step 16, ordering until step 17).
class NotAvailableYetFailure extends AppFailure {
  const NotAvailableYetFailure(String message) : super('NOT_AVAILABLE_YET', message);
}

class WalletLimitFailure extends AppFailure {
  const WalletLimitFailure() : super('WALLET_LIMIT_EXCEEDED', 'This would take your wallet over its limit.');
}

class ServerFailure extends AppFailure {
  const ServerFailure([String message = 'Something went wrong on our side. Please try again.'])
    : super('SERVER', message);
}

class UnknownFailure extends AppFailure {
  const UnknownFailure([String message = 'Something went wrong. Please try again.']) : super('UNKNOWN', message);
}
