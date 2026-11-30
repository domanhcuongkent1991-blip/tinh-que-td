import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tinhque/core/settings/settings_repository.dart';

/// Task 10 — SettingsRepository (shared_preferences).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('mặc định: key/baseUrl/model rỗng, mốc năm "tet", Tý khuya false',
      () async {
    final repo = await SettingsRepository.open();
    final s = await repo.load();

    expect(s.aiApiKey, '');
    expect(s.aiBaseUrl, '');
    expect(s.aiModel, '');
    expect(s.namChiMoc, 'tet');
    expect(s.tyMoNgayMoi, isFalse);
  });

  test('lưu rồi đọc lại → giữ nguyên mọi trường', () async {
    final repo = await SettingsRepository.open();
    await repo.save(const AppSettings(
      aiApiKey: 'sk-test-123',
      aiBaseUrl: 'https://api.vn/v1',
      aiModel: 'glm-4',
      namChiMoc: 'lapXuan',
      tyMoNgayMoi: true,
    ));

    final s = await repo.load();
    expect(s.aiApiKey, 'sk-test-123');
    expect(s.aiBaseUrl, 'https://api.vn/v1');
    expect(s.aiModel, 'glm-4');
    expect(s.namChiMoc, 'lapXuan');
    expect(s.tyMoNgayMoi, isTrue);
  });

  test('mốc năm chỉ nhận "tet" | "lapXuan" — giá trị lạ → fallback "tet"',
      () async {
    SharedPreferences.setMockInitialValues({'namChiMoc': 'khac'});
    final repo = await SettingsRepository.open();
    final s = await repo.load();
    expect(s.namChiMoc, 'tet');
  });

  test('lưu lại mặc định (key rỗng) → đọc ra rỗng', () async {
    final repo = await SettingsRepository.open();
    await repo.save(const AppSettings(
      aiApiKey: 'sk-cu',
      aiBaseUrl: 'https://a/v1',
      aiModel: 'm',
      namChiMoc: 'tet',
      tyMoNgayMoi: false,
    ));
    await repo.save(const AppSettings(
      aiApiKey: '',
      aiBaseUrl: '',
      aiModel: '',
      namChiMoc: 'tet',
      tyMoNgayMoi: false,
    ));

    final s = await repo.load();
    expect(s.aiApiKey, '');
    expect(s.aiBaseUrl, '');
    expect(s.aiModel, '');
  });

  test('AI đã cấu hình đủ → hasApiKey true; thiếu model → false', () async {
    final repo = await SettingsRepository.open();
    await repo.save(const AppSettings(
      aiApiKey: 'k',
      aiBaseUrl: 'https://a/v1',
      aiModel: 'm',
      namChiMoc: 'tet',
      tyMoNgayMoi: false,
    ));
    expect((await repo.load()).hasApiKey, isTrue);

    await repo.save(const AppSettings(
      aiApiKey: 'k',
      aiBaseUrl: 'https://a/v1',
      aiModel: '',
      namChiMoc: 'tet',
      tyMoNgayMoi: false,
    ));
    expect((await repo.load()).hasApiKey, isFalse);
  });
}
