import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:myportofolio_mobile/models/experience.dart';

/// Alamat backend Django, diganti lewat `--dart-define=API_BASE_URL=...`.
/// Emulator Android memakai `http://10.0.2.2:8000`.
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8000',
);

/// Respons non-2xx dari API, membawa status code dan pesan dari DRF.
class ApiException implements Exception {
  ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Hasil login: token DRF dan nama user pemiliknya.
typedef LoginResult = ({String token, String username, bool isSuperuser});

/// Satu pintu untuk semua request ke `/api/v1/`.
///
/// GET experience bersifat publik; request yang mengubah data
/// mengirim header `Authorization: Token <key>`.
class ApiClient {
  ApiClient({http.Client? client, String baseUrl = apiBaseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl;

  final http.Client _client;
  final String _baseUrl;

  Uri _uri(String path) => Uri.parse('$_baseUrl/api/v1/$path');

  Map<String, String> _headers([String? token]) => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Token $token',
  };

  Future<List<Experience>> getExperiences() async {
    final response = await _client.get(
      _uri('experiences/'),
      headers: _headers(),
    );
    final data = _decode(response) as List<dynamic>;
    return data
        .map((item) => Experience.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Experience> getExperience(String id) async {
    final response = await _client.get(
      _uri('experiences/$id/'),
      headers: _headers(),
    );
    return Experience.fromJson(_decode(response) as Map<String, dynamic>);
  }

  Future<Experience> createExperience(
    Experience experience, {
    required String token,
  }) async {
    final response = await _client.post(
      _uri('experiences/'),
      headers: _headers(token),
      body: jsonEncode(experience.toJson()),
    );
    return Experience.fromJson(_decode(response) as Map<String, dynamic>);
  }

  Future<LoginResult> login(String username, String password) async {
    final response = await _client.post(
      _uri('auth/login/'),
      headers: _headers(),
      body: jsonEncode({'username': username, 'password': password}),
    );
    final data = _decode(response) as Map<String, dynamic>;
    return (
      token: data['token'] as String,
      username: data['username'] as String,
      isSuperuser: data['is_superuser'] as bool? ?? false,
    );
  }

  Future<void> logout(String token) async {
    final response = await _client.post(
      _uri('auth/logout/'),
      headers: _headers(token),
    );
    _decode(response);
  }

  /// Mengembalikan body JSON, atau melempar [ApiException] untuk non-2xx.
  dynamic _decode(http.Response response) {
    final ok = response.statusCode >= 200 && response.statusCode < 300;
    if (response.body.isEmpty) {
      if (ok) return null;
      throw ApiException(response.statusCode, 'Request gagal');
    }
    final text = utf8.decode(response.bodyBytes);
    if (ok) return jsonDecode(text);
    // Halaman error Django (misalnya 500) berupa HTML, bukan JSON.
    final body = text.trimLeft().startsWith('{') ? jsonDecode(text) : null;
    throw ApiException(response.statusCode, _errorMessage(body));
  }

  /// DRF menaruh pesan di `detail`, atau per field seperti
  /// `{"title": ["This field is required."]}`.
  static String _errorMessage(dynamic body) {
    if (body is Map<String, dynamic>) {
      final detail = body['detail'];
      if (detail is String) return detail;
      for (final MapEntry(:key, :value) in body.entries) {
        final text = value is List && value.isNotEmpty ? value.first : value;
        return key == 'non_field_errors' ? '$text' : '$key: $text';
      }
    }
    return 'Request gagal';
  }
}
