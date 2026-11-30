import 'package:shared_preferences/shared_preferences.dart';

/// Cấu hình app — lưu bằng shared_preferences.
///
/// Cố ý KHÔNG nhúng API key: key do người dùng nhập, mặc định rỗng.
class AppSettings {
  const AppSettings({
    required this.aiApiKey,
    required this.aiBaseUrl,
    required this.aiModel,
    required this.namChiMoc,
    required this.tyMoNgayMoi,
  });

  final String aiApiKey;
  final String aiBaseUrl;
  final String aiModel;

  /// Mốc tính năm chi: 'tet' (Tết âm lịch — mặc định) | 'lapXuan' (Lập Xuân).
  final String namChiMoc;

  /// true = Tý khuya 23:00–24:00 mở ngày mới (mặc định false: dùng ngày hiện tại).
  final bool tyMoNgayMoi;

  /// Đủ key + baseUrl + model để gọi AI.
  bool get hasApiKey =>
      aiApiKey.trim().isNotEmpty &&
      aiBaseUrl.trim().isNotEmpty &&
      aiModel.trim().isNotEmpty;

  AppSettings copyWith({
    String? aiApiKey,
    String? aiBaseUrl,
    String? aiModel,
    String? namChiMoc,
    bool? tyMoNgayMoi,
  }) {
    return AppSettings(
      aiApiKey: aiApiKey ?? this.aiApiKey,
      aiBaseUrl: aiBaseUrl ?? this.aiBaseUrl,
      aiModel: aiModel ?? this.aiModel,
      namChiMoc: namChiMoc ?? this.namChiMoc,
      tyMoNgayMoi: tyMoNgayMoi ?? this.tyMoNgayMoi,
    );
  }
}

/// Đọc/ghi cấu hình.
class SettingsRepository {
  SettingsRepository._(this._prefs);

  final SharedPreferences _prefs;

  static const _kApiKey = 'aiApiKey';
  static const _kBaseUrl = 'aiBaseUrl';
  static const _kModel = 'aiModel';
  static const _kNamChiMoc = 'namChiMoc';
  static const _kTyMoNgayMoi = 'tyMoNgayMoi';

  static Future<SettingsRepository> open() async =>
      SettingsRepository._(await SharedPreferences.getInstance());

  Future<AppSettings> load() async {
    // Chuẩn hóa null trước → `moc` là String (không cần type promotion).
    final moc = _prefs.getString(_kNamChiMoc) ?? 'tet';
    // Giá trị lạ → fallback mặc định an toàn.
    final namChiMoc = (moc == 'tet' || moc == 'lapXuan') ? moc : 'tet';
    return AppSettings(
      aiApiKey: _prefs.getString(_kApiKey) ?? '',
      aiBaseUrl: _prefs.getString(_kBaseUrl) ?? '',
      aiModel: _prefs.getString(_kModel) ?? '',
      namChiMoc: namChiMoc,
      tyMoNgayMoi: _prefs.getBool(_kTyMoNgayMoi) ?? false,
    );
  }

  Future<void> save(AppSettings s) async {
    await _prefs.setString(_kApiKey, s.aiApiKey);
    await _prefs.setString(_kBaseUrl, s.aiBaseUrl);
    await _prefs.setString(_kModel, s.aiModel);
    await _prefs.setString(_kNamChiMoc, s.namChiMoc);
    await _prefs.setBool(_kTyMoNgayMoi, s.tyMoNgayMoi);
  }
}
