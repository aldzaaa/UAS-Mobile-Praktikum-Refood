import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refood/app/core/network/api_client.dart';
import 'package:refood/app/core/storage/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('normalizes server URL with an optional API path', () {
    expect(
      ApiClient.normalizeServerAddress(' http://192.168.1.10:8000/ '),
      'http://192.168.1.10:8000/api',
    );
    expect(
      ApiClient.normalizeServerAddress('https://example.com/refood/api/'),
      'https://example.com/refood/api',
    );
    for (final invalid in [
      '192.168.1.10:8000',
      'ftp://example.com',
      'http://example.com:99999',
      'http://example.com/?other=true',
      'http://my host/',
    ]) {
      expect(
        ApiClient.normalizeServerAddress(invalid),
        isNull,
        reason: invalid,
      );
    }
  });

  test(
    'saves the demo server and clears the session before switching',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      SharedPreferences.setMockInitialValues({'auth_token': 'old-session'});
      final preferences = await SharedPreferences.getInstance();
      final tokens = TokenStorage(preferences);
      final client = ApiClient(tokens, preferences);

      await client.setServerAddress('http://192.168.1.10:8000');

      expect(tokens.hasToken, isFalse);
      expect(client.dio.options.baseUrl, 'http://192.168.1.10:8000/api');
      expect(ApiClient(tokens, preferences).baseUrl, client.baseUrl);
    },
  );
}
