import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'secure_api_key_store.dart';

/// Cấu hình app — lưu bằng shared_preferences, TRỪ khóa API.
///
/// Khóa API do người dùng nhập (mặc định rỗng, cố ý KHÔNG nhúng sẵn) và
/// được lưu trong kho an toàn Android Keystore qua [ApiKeyStore], không
/// nằm dạng chữ thường trong SharedPreferences. Xem [SettingsRepository].
/// KHÔNG log khóa API ở bất kỳ đâu.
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
///
/// Khóa API nằm trong kho an toàn ([ApiKeyStore] — Android Keystore).
/// Các trường còn lại (không nhạy cảm) nằm trong SharedPreferences.
///
/// Tương thích bản cũ: bản trước lưu khóa API dạng chữ thường ở khóa
/// `aiApiKey` trong SharedPreferences. Khi [load] còn thấy khóa chữ thường
/// đó, nó được coi là bản mới nhất người dùng đã nhập (kể cả khi rỗng =
/// đã xóa ở bản cũ): chuyển vào kho an toàn, đọc lại kiểm khớp, rồi mới
/// xóa bản chữ thường. Chuyển thất bại thì GIỮ bản chữ thường (không mất
/// khóa) và lần [load] sau thử lại.
///
/// Dự phòng khi không có kho an toàn (chỉ non-Android: test/desktop —
/// Android thật luôn có channel): khóa API tạm lưu dạng chữ thường trong
/// SharedPreferences như bản cũ. Đây là dự phòng KHÔNG mã hóa, chỉ để
/// test/desktop chạy được; trên Android, MissingPluginException (channel
/// kho an toàn biến mất) là lỗi thật được ném ra, KHÔNG hạ xuống chữ
/// thường.
///
/// Lỗi thật của kho an toàn khi [save] được ném ra cho nơi gọi (không âm
/// thầm hạ xuống chữ thường, không báo "đã lưu" khi chưa lưu). Khi [load]
/// mà kho an toàn lỗi và không có bản chữ thường, khóa API trả về rỗng để
/// app không crash — người dùng nhập lại khóa trong Cài đặt.
class SettingsRepository {
  SettingsRepository._(this._prefs, this._apiKeyStore);

  final SharedPreferences _prefs;
  final ApiKeyStore _apiKeyStore;

  /// Khóa chữ thường của bản cũ — chỉ còn để chuyển đổi/dự phòng, xem trên.
  static const _kApiKey = 'aiApiKey';
  static const _kBaseUrl = 'aiBaseUrl';
  static const _kModel = 'aiModel';
  static const _kNamChiMoc = 'namChiMoc';
  static const _kTyMoNgayMoi = 'tyMoNgayMoi';

  static Future<SettingsRepository> open({ApiKeyStore? apiKeyStore}) async =>
      SettingsRepository._(
        await SharedPreferences.getInstance(),
        apiKeyStore ?? const MethodChannelApiKeyStore(),
      );

  Future<AppSettings> load() async {
    // Chuẩn hóa null trước → `moc` là String (không cần type promotion).
    final moc = _prefs.getString(_kNamChiMoc) ?? 'tet';
    // Giá trị lạ → fallback mặc định an toàn.
    final namChiMoc = (moc == 'tet' || moc == 'lapXuan') ? moc : 'tet';
    return AppSettings(
      aiApiKey: await _loadApiKey(),
      aiBaseUrl: _prefs.getString(_kBaseUrl) ?? '',
      aiModel: _prefs.getString(_kModel) ?? '',
      namChiMoc: namChiMoc,
      tyMoNgayMoi: _prefs.getBool(_kTyMoNgayMoi) ?? false,
    );
  }

  Future<String> _loadApiKey() async {
    if (_prefs.containsKey(_kApiKey)) {
      // Còn bản chữ thường của bản cũ → chuyển sang kho an toàn.
      final cu = _prefs.getString(_kApiKey) ?? '';
      try {
        if (cu.isEmpty) {
          await _apiKeyStore.delete();
        } else {
          await _apiKeyStore.write(cu);
          // Chỉ xóa bản chữ thường khi đọc lại từ kho an toàn khớp.
          if (await _apiKeyStore.read() != cu) return cu;
        }
        await _prefs.remove(_kApiKey);
      } on MissingPluginException {
        // Android mà thiếu channel kho an toàn = lỗi thật, ném ra —
        // không âm thầm giữ/dùng bản chữ thường như dự phòng.
        rethrow;
      } catch (_) {
        // Không có kho an toàn (dự phòng non-Android) hoặc chuyển lỗi:
        // giữ bản chữ thường, không mất khóa, lần load sau thử lại.
      }
      return cu;
    }
    try {
      return await _apiKeyStore.read() ?? '';
    } on MissingPluginException {
      // Android thiếu channel kho an toàn = lỗi thật (xem trên).
      rethrow;
    } catch (_) {
      // Không có kho an toàn / kho lỗi: coi như chưa nhập khóa, không crash.
      return '';
    }
  }

  Future<void> save(AppSettings s) async {
    // Lưu khóa API TRƯỚC: lỗi kho an toàn thì ném ra, chưa ghi gì khác,
    // và tuyệt đối không hạ xuống chữ thường trên nền tảng có kho an toàn.
    try {
      if (s.aiApiKey.isEmpty) {
        await _apiKeyStore.delete();
      } else {
        await _apiKeyStore.write(s.aiApiKey);
      }
      // Đã vào kho an toàn → xóa mọi bản chữ thường còn sót.
      await _prefs.remove(_kApiKey);
    } on ApiKeyStoreUnavailable {
      // Dự phòng test/desktop (không mã hóa — xem tài liệu lớp).
      if (s.aiApiKey.isEmpty) {
        await _prefs.remove(_kApiKey);
      } else {
        await _prefs.setString(_kApiKey, s.aiApiKey);
      }
    }
    await _prefs.setString(_kBaseUrl, s.aiBaseUrl);
    await _prefs.setString(_kModel, s.aiModel);
    await _prefs.setString(_kNamChiMoc, s.namChiMoc);
    await _prefs.setBool(_kTyMoNgayMoi, s.tyMoNgayMoi);
  }
}
