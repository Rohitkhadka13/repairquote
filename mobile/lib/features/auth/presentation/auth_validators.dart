import '../../../l10n/generated/app_localizations.dart';

/// Localized validators shared by the auth forms.
class AuthValidators {
  const AuthValidators(this._l10n);

  final AppLocalizations _l10n;

  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _phone = RegExp(r'^\+?[0-9()\-.\s]{7,20}$');

  String? email(String? value) {
    final normalized = value?.trim() ?? '';
    if (normalized.isEmpty) {
      return _l10n.fieldRequired;
    }
    if (normalized.length > 320 || !_email.hasMatch(normalized)) {
      return _l10n.fieldInvalidEmail;
    }
    return null;
  }

  /// Login only checks presence/length. Registration enforces the minimum.
  String? password(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return _l10n.fieldRequired;
    }
    if (password.length > 128) {
      return _l10n.fieldPasswordTooLong;
    }
    return null;
  }

  String? newPassword(String? value) {
    final password = value ?? '';
    if (password.length < 10) {
      return _l10n.fieldPasswordTooShort;
    }
    if (password.length > 128) {
      return _l10n.fieldPasswordTooLong;
    }
    return null;
  }

  String? fullName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) {
      return _l10n.fieldRequired;
    }
    if (name.length > 120) {
      return _l10n.fieldNameTooLong;
    }
    return null;
  }

  String? optionalPhone(String? value) {
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) {
      return null;
    }
    if (!_phone.hasMatch(phone)) {
      return _l10n.fieldInvalidPhone;
    }
    return null;
  }
}
