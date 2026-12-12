import 'dart:io' show Platform;

import 'package:flutter/services.dart';

/// Kho lưu khóa API của người dùng.
///
/// Trên Android, bản cài đặt thật là [MethodChannelApiKeyStore]: khóa API
/// được mã hóa AES-256/GCM bằng khóa nằm trong Android Keystore (khóa mã
/// hóa không xuất ra khỏi Keystore được), chỉ ciphertext + IV nằm trong
/// SharedPreferences phía native. Xem MainActivity.kt.
///
/// KHÔNG log khóa API ở bất kỳ đâu trong lớp này.
abstract interface class ApiKeyStore {
  /// Đọc khóa API; `null` nếu chưa lưu.
  Future<String?> read();

  /// Lưu (ghi đè) khóa API.
  Future<void> write(String value);

  /// Xóa khóa API đã lưu (không lỗi nếu chưa có).
  Future<void> delete();
}

/// Nền tảng không có kho an toàn (chỉ non-Android: test/desktop).
///
/// [SettingsRepository] bắt ngoại lệ này để dùng đường dự phòng đã ghi rõ
/// trong tài liệu của nó; các lỗi thật của kho an toàn (PlatformException)
/// KHÔNG bị nuốt thành ngoại lệ này. Trên Android, channel kho an toàn
/// luôn phải có (MainActivity.kt đăng ký) nên MissingPluginException ở đó
/// là lỗi thật và được ném nguyên trạng — tuyệt đối không hạ xuống dự
/// phòng chữ thường trên Android.
class ApiKeyStoreUnavailable implements Exception {
  const ApiKeyStoreUnavailable();

  @override
  String toString() => 'ApiKeyStoreUnavailable';
}

/// Kho an toàn qua MethodChannel tới Android Keystore (MainActivity.kt).
class MethodChannelApiKeyStore implements ApiKeyStore {
  const MethodChannelApiKeyStore([
    this._channel = const MethodChannel(channelName),
    this._isAndroidOverride,
  ]);

  static const channelName = 'com.tinhque.tinhque/secure_store';

  final MethodChannel _channel;

  /// Chỉ dùng cho test; null = tự nhận diện nền tảng thật.
  final bool? _isAndroidOverride;

  /// Android thật luôn có channel (MainActivity.kt); thiếu channel ở đó
  /// là lỗi thật. Chỉ non-Android mới coi là "không có kho an toàn".
  /// Dùng Platform.isAndroid (nền tảng thật) chứ không dùng
  /// defaultTargetPlatform — trong flutter test giá trị mặc định là
  /// android dù chạy trên máy chủ Linux, sẽ ném lỗi oan.
  bool get _laAndroid => _isAndroidOverride ?? Platform.isAndroid;

  Never _xuLyThieuPlugin(MissingPluginException e) {
    if (_laAndroid) throw e;
    throw const ApiKeyStoreUnavailable();
  }

  @override
  Future<String?> read() async {
    // Non-Android: không gọi channel (trong flutter test lời gọi channel
    // không handler sẽ treo fake-async, làm kẹt màn hình chờ).
    if (!_laAndroid) throw const ApiKeyStoreUnavailable();
    try {
      return await _channel.invokeMethod<String>('readApiKey');
    } on MissingPluginException catch (e) {
      _xuLyThieuPlugin(e);
    }
  }

  @override
  Future<void> write(String value) async {
    if (!_laAndroid) throw const ApiKeyStoreUnavailable();
    try {
      await _channel.invokeMethod<void>('writeApiKey', {'value': value});
    } on MissingPluginException catch (e) {
      _xuLyThieuPlugin(e);
    }
  }

  @override
  Future<void> delete() async {
    if (!_laAndroid) throw const ApiKeyStoreUnavailable();
    try {
      await _channel.invokeMethod<void>('deleteApiKey');
    } on MissingPluginException catch (e) {
      _xuLyThieuPlugin(e);
    }
  }
}
