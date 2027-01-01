import 'package:courseriver/services/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fake_server.dart';

void main() {
  ApiClient clientFor(http.Client client) => ApiClient(client, baseUrl: 'http://server');

  test('sends the login token once there is one', () async {
    final server = FakeServer();
    final api = clientFor(server.client);

    await api.get('/categories');
    expect(server.requests.last.headers, isNot(contains('Authorization')));

    api.token = 'abc';
    await api.get('/categories');
    expect(server.requests.last.headers['Authorization'], 'Bearer abc');
  });

  test('passes on the message and code of a failure', () async {
    final server = FakeServer({
      'POST /auth/login': (403, {'error': 'Please verify.', 'code': 'EMAIL_NOT_VERIFIED'}),
    });

    await expectLater(
      clientFor(server.client).post('/auth/login', {}),
      throwsA(
        isA<ApiException>()
            .having((error) => error.message, 'message', 'Please verify.')
            .having((error) => error.code, 'code', 'EMAIL_NOT_VERIFIED'),
      ),
    );
  });

  test('reports an expired session only when a token was sent', () async {
    final server = FakeServer({
      'GET /auth/me': (401, {'error': 'Please log in.'}),
    });
    final api = clientFor(server.client);
    var expired = 0;
    api.onSessionExpired = () => expired++;

    await expectLater(api.get('/auth/me'), throwsA(isA<ApiException>()));
    expect(expired, 0);

    api.token = 'old';
    await expectLater(api.get('/auth/me'), throwsA(isA<ApiException>()));
    expect(expired, 1);
  });

  test('explains when the server cannot be reached or answers with a web page', () async {
    final offline = clientFor(MockClient((_) => throw http.ClientException('offline')));
    await expectLater(
      offline.get('/categories'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          contains("Can't reach CourseRiver"),
        ),
      ),
    );

    final webPage = clientFor(MockClient((_) async => http.Response('<html>', 502)));
    await expectLater(webPage.get('/categories'), throwsA(isA<ApiException>()));
  });
}
