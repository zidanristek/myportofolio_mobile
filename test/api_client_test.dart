import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';

const _experienceJson = {
  'id': '7d1c',
  'title': 'Asisten Dosen PBP',
  'description': 'Membantu lab Flutter.',
  'category': 'part-time',
  'category_display': 'Part-Time',
  'thumbnail': '',
  'thumbnail_url': '',
  'position': 0,
  'started_at': '2026-09-01T00:00:00Z',
  'ended_at': null,
  'is_ongoing': true,
  'star_count': 1,
  'is_starred': false,
  'starred_by_names': 'owner',
};

/// [ApiClient] dengan server tiruan; setiap request dicatat di [requests].
(ApiClient, List<http.Request>) _client(
  http.Response Function(http.Request request) handler,
) {
  final requests = <http.Request>[];
  final client = MockClient((request) async {
    requests.add(request);
    return handler(request);
  });
  return (ApiClient(client: client, baseUrl: 'http://test'), requests);
}

void main() {
  test('getExperiences reads the public list without a token', () async {
    final (api, requests) = _client(
      (_) => http.Response(jsonEncode([_experienceJson]), 200),
    );

    final experiences = await api.getExperiences();

    expect(experiences.single.title, 'Asisten Dosen PBP');
    expect(experiences.single.starredByNames, 'owner');
    final request = requests.single;
    expect(request.method, 'GET');
    expect(request.url.toString(), 'http://test/api/v1/experiences/');
    expect(request.headers.containsKey('Authorization'), isFalse);
  });

  test('getExperience reads one entry by id', () async {
    final (api, requests) = _client(
      (_) => http.Response(jsonEncode(_experienceJson), 200),
    );

    final experience = await api.getExperience('7d1c');

    expect(experience.categoryDisplay, 'Part-Time');
    expect(requests.single.url.path, '/api/v1/experiences/7d1c/');
  });

  test('createExperience posts writable fields with the token', () async {
    final (api, requests) = _client(
      (_) => http.Response(jsonEncode(_experienceJson), 201),
    );

    final saved = await api.createExperience(
      Experience(
        title: 'Asisten Dosen PBP',
        description: 'Membantu lab Flutter.',
        category: 'part-time',
      ),
      token: 'abc',
    );

    expect(saved.id, '7d1c');
    final request = requests.single;
    expect(request.method, 'POST');
    expect(request.headers['Authorization'], 'Token abc');
    expect(request.headers['Content-Type'], startsWith('application/json'));
    expect(jsonDecode(request.body), {
      'title': 'Asisten Dosen PBP',
      'description': 'Membantu lab Flutter.',
      'category': 'part-time',
      'thumbnail': '',
      'position': 0,
      'is_finished': false,
    });
  });

  test('a 401 carries the DRF detail message', () async {
    final (api, _) = _client(
      (_) => http.Response('{"detail": "Invalid token."}', 401),
    );

    final call = api.createExperience(
      Experience(title: 'a', description: 'b'),
      token: 'revoked',
    );

    await expectLater(
      call,
      throwsA(
        isA<ApiException>()
            .having((e) => e.isUnauthorized, 'isUnauthorized', isTrue)
            .having((e) => e.message, 'message', 'Invalid token.'),
      ),
    );
  });

  test('a 400 names the first invalid field', () async {
    final (api, _) = _client(
      (_) => http.Response('{"title": ["This field is required."]}', 400),
    );

    await expectLater(
      api.createExperience(
        Experience(title: '', description: 'b'),
        token: 'abc',
      ),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'title: This field is required.',
        ),
      ),
    );
  });

  test('an HTML error page becomes an ApiException, not a crash', () async {
    final (api, _) = _client(
      (_) => http.Response('<h1>Server Error</h1>', 500),
    );

    await expectLater(
      api.getExperiences(),
      throwsA(
        isA<ApiException>().having((e) => e.statusCode, 'statusCode', 500),
      ),
    );
  });

  group('AuthState', () {
    test('login stores the token and logout revokes it', () async {
      final (api, requests) = _client(
        (request) => request.url.path == '/api/v1/auth/login/'
            ? http.Response(
                '{"token": "abc", "username": "owner", "is_superuser": true}',
                200,
              )
            : http.Response('', 204),
      );
      final auth = AuthState(api);

      await auth.login('owner', 'password');
      expect(auth.token, 'abc');
      expect(auth.isSuperuser, isTrue);
      expect(jsonDecode(requests.first.body), {
        'username': 'owner',
        'password': 'password',
      });

      await auth.logout();
      expect(auth.isLoggedIn, isFalse);
      expect(requests.last.url.path, '/api/v1/auth/logout/');
      expect(requests.last.headers['Authorization'], 'Token abc');
    });

    test('wrong credentials keep the user logged out', () async {
      final (api, _) = _client(
        (_) => http.Response(
          '{"non_field_errors": '
          '["Unable to log in with provided credentials."]}',
          400,
        ),
      );
      final auth = AuthState(api);

      await expectLater(
        auth.login('owner', 'wrong'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            'Unable to log in with provided credentials.',
          ),
        ),
      );
      expect(auth.isLoggedIn, isFalse);
    });

    test('logout clears the session even when the server is down', () async {
      final (api, _) = _client(
        (request) => request.url.path == '/api/v1/auth/login/'
            ? http.Response('{"token": "abc", "username": "owner"}', 200)
            : http.Response('', 503),
      );
      final auth = AuthState(api);
      await auth.login('owner', 'password');

      await auth.logout();

      expect(auth.token, isNull);
    });
  });
}
