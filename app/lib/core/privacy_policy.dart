import 'package:shared_preferences/shared_preferences.dart';

class PrivacyPolicySaveException implements Exception {
  const PrivacyPolicySaveException();
}

class PrivacyPolicyAcceptance {
  static const version = '1.0';

  static const _acceptedKey = 'privacy_policy_accepted';
  static const _acceptedAtKey = 'privacy_policy_accepted_at';
  static const _versionKey = 'privacy_policy_version';

  static Future<({bool accepted, String? acceptedAt, String? version})>
      load() async {
    final preferences = await SharedPreferences.getInstance();
    return (
      accepted: preferences.getBool(_acceptedKey) ?? false,
      acceptedAt: preferences.getString(_acceptedAtKey),
      version: preferences.getString(_versionKey),
    );
  }

  static Future<String> accept() async {
    final preferences = await SharedPreferences.getInstance();
    final acceptedAt = DateTime.now().toUtc().toIso8601String();
    if (!await preferences.setString(_versionKey, version) ||
        !await preferences.setString(_acceptedAtKey, acceptedAt) ||
        !await preferences.setBool(_acceptedKey, true)) {
      throw const PrivacyPolicySaveException();
    }
    return acceptedAt;
  }
}
