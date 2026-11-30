import 'package:flutter/foundation.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

/// Sesi login yang dibagi ke semua halaman lewat `Provider`.
///
/// Token hanya disimpan di memori, jadi menutup aplikasi berarti logout.
class AuthState extends ChangeNotifier {
  AuthState(this._api);

  final ApiClient _api;

  String? _token;
  String? _username;
  bool _isSuperuser = false;

  String? get token => _token;
  String? get username => _username;
  bool get isSuperuser => _isSuperuser;
  bool get isLoggedIn => _token != null;

  /// Melempar [ApiException] kalau username atau password salah.
  Future<void> login(String username, String password) async {
    final result = await _api.login(username, password);
    _token = result.token;
    _username = result.username;
    _isSuperuser = result.isSuperuser;
    notifyListeners();
  }

  /// Mencabut token di server, lalu menghapus sesi lokal walau request gagal.
  Future<void> logout() async {
    final token = _token;
    if (token != null) {
      try {
        await _api.logout(token);
      } on Exception {
        // Token yang sudah tidak berlaku tetap harus hilang dari aplikasi.
      }
    }
    clear();
  }

  /// Menghapus sesi tanpa ke server, misalnya setelah respons 401.
  void clear() {
    _token = null;
    _username = null;
    _isSuperuser = false;
    notifyListeners();
  }
}
