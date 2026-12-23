import 'package:estehlaky/config/l10n/generated/app_localizations.dart';

abstract final class ApiErrorLocalizer {
  static String getMessage(AppLocalizations l10n, String? errorCode) {
    switch (errorCode) {
      case 'general':
        return l10n.apiGeneralError;
      case 'connectionTimeout':
        return l10n.apiConnectionTimeout;
      case 'noConnection':
        return l10n.apiNoConnection;
      case 'security':
        return l10n.apiSecurityError;
      case 'requestCancelled':
        return l10n.apiRequestCancelled;
      case 'badRequest':
        return l10n.apiBadRequest;
      case 'unauthorized':
        return l10n.apiUnauthorized;
      case 'forbidden':
        return l10n.apiForbidden;
      case 'notFound':
        return l10n.apiNotFound;
      case 'conflict':
        return l10n.apiConflict;
      case 'validation':
        return l10n.apiValidationError;
      case 'tooManyRequests':
        return l10n.apiTooManyRequests;
      case 'serverError':
        return l10n.apiServerError;
      default:
        return errorCode ?? l10n.apiGeneralError;
    }
  }
}
