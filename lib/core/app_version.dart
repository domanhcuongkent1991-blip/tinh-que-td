/// Số phiên bản hiển thị trong app — hằng số DUY NHẤT, do
/// `tools/build_release.py` cập nhật mỗi lần tăng bản (đồng bộ với
/// `pubspec.yaml`). Không sửa tay lệch khỏi pubspec; không thêm
/// dependency package_info chỉ để đọc số này.
///
/// Quy ước (chốt 12/12/2026, xem BUILD-NOTES.md): versionCode tăng mãi
/// không reset; bản test nội bộ dạng `X.Y.Z-XXXX`, bản công khai đầu
/// tiên versionName `1.0.0`.
const String kAppVersion = '1.0.0-2007';

/// Mã bản (versionCode) tương ứng [kAppVersion].
const int kAppVersionCode = 2007;
