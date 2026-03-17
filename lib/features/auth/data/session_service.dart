// session_service.dart
import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static const _kIsLoggedIn = 'cc_is_logged_in';
  static const _kAuthToken = 'cc_auth_token';
  static const _kUserId = 'cc_user_id';
  static const _kUserEmail = 'cc_user_email';

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_kIsLoggedIn);
    await prefs.remove(_kAuthToken);
    await prefs.remove(_kUserId);
    await prefs.remove(_kUserEmail);
  }
}