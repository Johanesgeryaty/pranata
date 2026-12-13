import '../../l10n/app_localizations.dart';

enum AppFailureType {
  network,
  timeout,
  server,
  quotaUser,
  quotaGlobal,
  unreadable,
  fileTooLarge,
  unsupportedFile,
  outOfScope,
  badOutput,
  invalidCredentials,
  emailAlreadyRegistered,
  emailConfirmationRequired,
  weakPassword,
  providerUnavailable,
  unknown,
}

final class AppFailure implements Exception {
  const AppFailure(this.type);

  final AppFailureType type;
}

String appFailureMessage(AppLocalizations strings, Object error) {
  final type = error is AppFailure ? error.type : AppFailureType.unknown;
  return switch (type) {
    AppFailureType.network => strings.authNetworkError,
    AppFailureType.timeout => strings.authTimeoutError,
    AppFailureType.server => strings.authServerError,
    AppFailureType.invalidCredentials => strings.authInvalidCredentialsError,
    AppFailureType.emailAlreadyRegistered => strings.authEmailExistsError,
    AppFailureType.emailConfirmationRequired =>
      strings.authEmailConfirmationError,
    AppFailureType.weakPassword => strings.authWeakPasswordError,
    AppFailureType.providerUnavailable => strings.authProviderError,
    AppFailureType.quotaUser ||
    AppFailureType.quotaGlobal ||
    AppFailureType.unreadable ||
    AppFailureType.outOfScope ||
    AppFailureType.badOutput ||
    AppFailureType.fileTooLarge ||
    AppFailureType.unsupportedFile ||
    AppFailureType.unknown => strings.authUnknownError,
  };
}
