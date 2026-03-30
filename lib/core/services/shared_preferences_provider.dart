import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'shared_preferences_service.dart';

// SharedPreferencesService sağlayıcı
final sharedPreferencesServiceProvider = Provider<SharedPreferencesService>(
  (ref) => SharedPreferencesService(),
);

// Kullanıcının giriş durumu sağlayıcı
final loginStatusProvider = StateNotifierProvider<LoginStatusNotifier, bool>(
  (ref) {
    final service = ref.watch(sharedPreferencesServiceProvider);
    return LoginStatusNotifier(service);
  },
);

class LoginStatusNotifier extends StateNotifier<bool> {
  final SharedPreferencesService _service;

  LoginStatusNotifier(this._service) : super(false) {
    _loadLoginStatus();
  }

  Future<void> _loadLoginStatus() async {
    state = await _service.getLoginStatus();
  }

  Future<void> setLoginStatus(bool isLoggedIn) async {
    state = isLoggedIn;
    await _service.saveLoginStatus(isLoggedIn);
  }
}
