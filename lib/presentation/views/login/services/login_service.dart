import 'package:flutter_application_1/l10n/app_localizations.dart';
import 'package:flutter_application_1/presentation/viewmodels/auth_view_model.dart';

class LoginService {
  static String localizedAuthError(
    AppLocalizations localizations,
    AuthError error,
  ) {
    return switch (error) {
      AuthError.invalidCredentials => localizations.invalidCredentials,
      AuthError.emailAlreadyRegistered => localizations.emailAlreadyRegistered,
      AuthError.notLoggedIn => localizations.notLoggedIn,
      AuthError.generic => localizations.authErrorGeneric,
    };
  }
}
