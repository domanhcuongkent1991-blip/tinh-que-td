import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tinhque/core/settings/secure_api_key_store.dart';
import 'package:tinhque/core/settings/settings_repository.dart';

/// Kho an toàn giả lập trong bộ nhớ, có thể ép lỗi từng thao tác.
class _FakeStore implements ApiKeyStore {
  _FakeStore([this.value]);

  String? value;
  bool failRead = false;
  bool failWrite = false;
  bool failDelete = false;

  @override
  Future<String?> read() async {
    if (failRead) throw PlatformException(code: 'secure_store_error');
    return value;
  }

  @override
  Future<void> write(String v) async {
    if (failWrite) throw PlatformException(code: 'secure_store_error');
    value = v;
  }

  @override
  Future<void> delete() async {
    if (failDelete) throw PlatformException(code: 'secure_store_error');
    value = null;
  }
}

AppSettings _settings(String key) => AppSettings(
  aiApiKey: key,
  aiBaseUrl: 'https://a/v1',
  aiModel: 'm',
  namChiMoc: 'tet',
  tyMoNgayMoi: false,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MethodChannelApiKeyStore (mock channel)', () {
    const channel = MethodChannel(MethodChannelApiKeyStore.channelName);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    String? stored;
    final calls = <MethodCall>[];

    setUp(() {
      stored = null;
      calls.clear();
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        switch (call.method) {
          case 'readApiKey':
            return stored;
          case 'writeApiKey':
            stored = (call.arguments as Map)['value'] as String;
            return null;
          case 'deleteApiKey':
            stored = null;
            return null;
          default:
            throw MissingPluginException();
        }
      });
    });

    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    test('ghi → đọc → xóa qua channel', () async {
      const store = MethodChannelApiKeyStore(channel, true);
      expect(await store.read(), isNull);

      await store.write('sk-test');
      expect(stored, 'sk-test');
      expect(await store.read(), 'sk-test');

      await store.delete();
      expect(stored, isNull);
      expect(await store.read(), isNull);
      expect(calls.map((c) => c.method), [
        'readApiKey',
        'writeApiKey',
        'readApiKey',
        'deleteApiKey',
        'readApiKey',
      ]);
    });

    test('không có handler, non-Android → ApiKeyStoreUnavailable', () async {
      messenger.setMockMethodCallHandler(channel, null);
      const store = MethodChannelApiKeyStore(
        MethodChannel(MethodChannelApiKeyStore.channelName),
        false,
      );
      expect(store.read(), throwsA(isA<ApiKeyStoreUnavailable>()));
      expect(store.write('k'), throwsA(isA<ApiKeyStoreUnavailable>()));
      expect(store.delete(), throwsA(isA<ApiKeyStoreUnavailable>()));
    });

    test(
      'không có handler, Android → MissingPluginException (lỗi thật)',
      () async {
        messenger.setMockMethodCallHandler(channel, null);
        const store = MethodChannelApiKeyStore(
          MethodChannel(MethodChannelApiKeyStore.channelName),
          true,
        );
        expect(store.read(), throwsA(isA<MissingPluginException>()));
        expect(store.write('k'), throwsA(isA<MissingPluginException>()));
        expect(store.delete(), throwsA(isA<MissingPluginException>()));
      },
    );
  });

  group('SettingsRepository + kho an toàn', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test(
      'save khóa → vào kho an toàn, SharedPreferences KHÔNG có chữ thường',
      () async {
        final store = _FakeStore();
        final repo = await SettingsRepository.open(apiKeyStore: store);
        await repo.save(_settings('sk-moi'));

        expect(store.value, 'sk-moi');
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.containsKey('aiApiKey'), isFalse);
        expect((await repo.load()).aiApiKey, 'sk-moi');
      },
    );

    test('save khóa rỗng → xóa khỏi kho an toàn', () async {
      final store = _FakeStore('sk-cu');
      final repo = await SettingsRepository.open(apiKeyStore: store);
      await repo.save(_settings(''));

      expect(store.value, isNull);
      expect((await repo.load()).aiApiKey, '');
    });

    test(
      'chuyển đổi cũ→mới: chữ thường được chuyển + xóa khỏi prefs',
      () async {
        SharedPreferences.setMockInitialValues({'aiApiKey': 'sk-cu'});
        final store = _FakeStore();
        final repo = await SettingsRepository.open(apiKeyStore: store);

        expect((await repo.load()).aiApiKey, 'sk-cu');
        expect(store.value, 'sk-cu');
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.containsKey('aiApiKey'), isFalse);
        // Load lần nữa đọc từ kho an toàn.
        expect((await repo.load()).aiApiKey, 'sk-cu');
      },
    );

    test(
      'chữ thường còn sót khác kho an toàn → chữ thường thắng (mới nhất)',
      () async {
        SharedPreferences.setMockInitialValues({'aiApiKey': 'sk-ban-cu'});
        final store = _FakeStore('sk-trong-kho');
        final repo = await SettingsRepository.open(apiKeyStore: store);

        expect((await repo.load()).aiApiKey, 'sk-ban-cu');
        expect(store.value, 'sk-ban-cu');
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.containsKey('aiApiKey'), isFalse);
      },
    );

    test(
      'chữ thường rỗng còn sót → coi như đã xóa, kho an toàn bị xóa',
      () async {
        SharedPreferences.setMockInitialValues({'aiApiKey': ''});
        final store = _FakeStore('sk-trong-kho');
        final repo = await SettingsRepository.open(apiKeyStore: store);

        expect((await repo.load()).aiApiKey, '');
        expect(store.value, isNull);
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.containsKey('aiApiKey'), isFalse);
      },
    );

    test('chuyển đổi lỗi → giữ chữ thường, không mất khóa', () async {
      SharedPreferences.setMockInitialValues({'aiApiKey': 'sk-cu'});
      final store = _FakeStore()..failWrite = true;
      final repo = await SettingsRepository.open(apiKeyStore: store);

      expect((await repo.load()).aiApiKey, 'sk-cu');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('aiApiKey'), 'sk-cu');
    });

    test(
      'kho an toàn lỗi khi đọc, không có chữ thường → rỗng, không crash',
      () async {
        final store = _FakeStore('sk')..failRead = true;
        final repo = await SettingsRepository.open(apiKeyStore: store);
        expect((await repo.load()).aiApiKey, '');
      },
    );

    test(
      'save mà kho an toàn lỗi → ném lỗi, KHÔNG hạ xuống chữ thường',
      () async {
        final store = _FakeStore()..failWrite = true;
        final repo = await SettingsRepository.open(apiKeyStore: store);

        expect(
          repo.save(_settings('sk-moi')),
          throwsA(isA<PlatformException>()),
        );
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.containsKey('aiApiKey'), isFalse);
      },
    );
  });

  group('Dự phòng không có kho an toàn (chỉ non-Android)', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    });
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('save/load qua chữ thường như bản cũ, load không xóa mất', () async {
      // Không đăng ký mock channel → MethodChannelApiKeyStore unavailable.
      final repo = await SettingsRepository.open();
      await repo.save(_settings('sk-du-phong'));

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('aiApiKey'), 'sk-du-phong');
      expect((await repo.load()).aiApiKey, 'sk-du-phong');
      expect(prefs.getString('aiApiKey'), 'sk-du-phong');

      await repo.save(_settings(''));
      expect(prefs.containsKey('aiApiKey'), isFalse);
      expect((await repo.load()).aiApiKey, '');
    });
  });
}
