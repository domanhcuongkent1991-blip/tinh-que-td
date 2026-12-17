// ignore_for_file: file_names
/// Harness đo A′ vòng 2 — 17/12/2026 (đăng ký
/// `dang-ky-do-a-phay-vong2-2026-12-17.md`, sửa đúng một
/// biến gói prompt độ dài sau vòng 1 không đạt cổng mục hiện).
///
/// Chạy bằng flutter test (lõi A′ kéo theo Flutter qua
/// ai_service nên `dart run` thuần không biên dịch được):
///
///   A_PHAY_MODE=offline ~/flutter/bin/flutter test \
///     docs/nghien-cuu/harness-a-phay-vong2-2026-12-17.dart
///   A_PHAY_MODE=live A_PHAY_DUYET_LIVE='mercury-3|api.inceptionlabs.ai|0.05' \
///     A_PHAY_DANG_KY_SHA256=SHA256-DANG-KY-DA-DUYET \
///     A_PHAY_OUT=/duong/dan/thu-muc-rong-hoan-toan \
///     ~/flutter/bin/flutter test \
///     docs/nghien-cuu/harness-a-phay-vong2-2026-12-17.dart
///   A_PHAY_MODE=xoa-log-tho A_PHAY_SANG_LOC_XONG=1 \
///     ~/flutter/bin/flutter test \
///     docs/nghien-cuu/harness-a-phay-vong2-2026-12-17.dart
///
/// Live expect hash TOÀN BỘ file ghi ở mục mã băm đăng ký
/// (code/test/harness/rubric + closure 18 file + pubspec.yaml/
/// pubspec.lock/analysis_options.yaml + connector dynamic_
/// credentials/test_api/CONNECTOR.md) khớp file thật trên đĩa
/// và SHA-256 file đăng ký khớp `A_PHAY_DANG_KY_SHA256` đã
/// duyệt, TRƯỚC khi ghi manifest — lệch bất kỳ là dừng, không
/// manifest/cầu nối/attempt. Cầu nối localhost đòi token bí
/// mật ngẫu nhiên từng lượt (harness sinh, truyền qua stdin
/// cầu nối + header từng request, không ghi file/log/manifest);
/// thiếu/sai token là lỗi trước gửi, không gọi provider.
/// Chỉ lá giả Q1–Q6 + stress S2 (hạt giống mới
/// A-PHAY-vong2-2026-12-17, bộ sinh LCG tái lập trong harness).
/// Loại trừ nhúng thẳng trong harness (lá vàng/G/M/N/K/L/B/C/A
/// + P1–P6/S1 vòng 1, K tái lập bộ sinh LCG hạt giống vòng 1),
/// không file ngoài: sai định dạng/thiếu/trùng Q-S2 đều fail
/// trước mọi attempt. Live: thư mục kết quả phải
/// rỗng hoàn toàn, manifest + run-lock ghi flush/fsync trước
/// cầu nối/attempt đầu, cổng ngày ≤28/12/2026 (giờ Việt Nam),
/// cầu nối localhost ghi ý định attempt (write-ahead, fsync
/// file+thư mục) trước khi gọi provider, usage thật tích lũy
/// vào trần token/tiền vòng, lỗi transport mơ hồ dừng vòng
/// (không coi loi-truoc-gui gọi tiếp). Cầu nối gọi đúng
/// `api.inceptionlabs.ai`, model `mercury-3`, temperature 0.3,
/// `reasoning_effort: instant`, một attempt/request logic,
/// không retry/fallback/redirect mang khóa; khóa do connector
/// `custom.inceptionlabs` giữ qua surrogate, file này/cầu nối
/// không chứa khóa. Quét system+user mọi payload R1–R4 (sao
/// nhạy cảm mọi biến thể/giới/ngày sinh/canary) trước gửi.
/// Snapshot gói văn đầy đủ + số chữ đoạn/thành phần chung/toàn
/// bài hai bản. Xóa log thô chỉ ở mode xoa-log-tho sau sàng lọc.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tinhque/core/ai/ai_service.dart';
import 'package:tinhque/tuvi/logic/tuvi_engine.dart';
import 'tuvi_luan_sau_a_phay.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_ai.dart';
import 'package:tinhque/tuvi/luan_sau/tuvi_luan_sau_offline.dart';
import 'package:tinhque/tuvi/model/tuvi_input.dart';
import 'package:tinhque/tuvi/xuat_file/xuat_bai_luan.dart' show sha256Hex;

/// Lá giả vòng 2 đúng đăng ký (hạt giống mới
/// A-PHAY-vong2-2026-12-17, SHA-256
/// ac78b34013b80b83f573510ef9a36fede325527e8fea9ccc4b91881ab49021e9;
/// bộ sinh [sinhLaVong2] tái lập đúng danh sách này).
const laVong2 = <(String, int, int, int, int, GioiTinh, bool)>[
  ('Q1', 1970, 5, 9, 13, GioiTinh.nu, false),
  ('Q2', 1984, 4, 6, 14, GioiTinh.nam, false),
  ('Q3', 1981, 8, 14, 16, GioiTinh.nam, false),
  ('Q4', 2006, 6, 24, 2, GioiTinh.nam, false),
  ('Q5', 1987, 7, 17, 17, GioiTinh.nu, false),
  ('Q6', 1994, 8, 2, 9, GioiTinh.nu, false),
  ('S2', 1958, 4, 24, 11, GioiTinh.nu, true),
];

/// Ngày sinh loại trừ nhúng thẳng theo nhóm, bất kể giờ/giới:
/// lá vàng CH1–CH6/K1–K6 (`bo-la-mau-vang-2013.md`, K4 ghi
/// ngày âm lịch tháng nhuận như trong file), G1–G3 + M1–M6
/// (`dang-ky-do-mt09-2026-12-16.md`), N1–N6 (MT-09 vòng 2),
/// K1–K6 khung khóa vòng 1 (bộ sinh LCG hạt giống vòng 1,
/// kiểm tái lập ở [sinhNgayK]), L1–L6/B1–B6/C1–C6/A1–A6
/// (khung khóa vòng 2/biến 1/biến 2/Hướng A), P = P1–P6/S1
/// vòng 1 A′ đã đo. Không đọc file
/// loại trừ ngoài harness.
const ngayLoaiTruTheoNhom = <String, List<String>>{
  'vang': [
    '1975-03-12',
    '1975-03-12',
    '1975-05-12',
    '1978-11-12',
    '1975-09-12',
    '1981-03-12',
    '1975-07-12',
    '1983-06-15',
    '1990-05-12',
    '1995-08-15',
    '1990-05-12',
    '1989-11-03',
  ],
  'G': ['1988-02-14', '1992-09-21', '2000-01-05'],
  'M': [
    '1963-10-03',
    '1989-09-07',
    '2000-06-24',
    '2004-01-21',
    '1999-09-03',
    '1996-12-07',
  ],
  'N': [
    '1964-02-25',
    '1996-10-28',
    '1996-08-14',
    '1963-02-03',
    '1984-03-08',
    '1972-01-05',
  ],
  'K': [
    '1990-12-01',
    '2004-08-16',
    '1961-12-16',
    '1985-12-22',
    '1971-03-09',
    '1977-04-20',
  ],
  'L': [
    '1957-12-05',
    '1984-07-25',
    '2005-08-22',
    '2007-10-27',
    '1967-08-12',
    '1963-04-07',
  ],
  'B': [
    '2004-06-09',
    '1951-06-28',
    '1962-07-29',
    '2007-11-21',
    '1969-09-07',
    '1953-11-04',
  ],
  'C': [
    '1989-09-05',
    '2002-01-03',
    '1962-02-13',
    '2003-05-13',
    '1952-12-10',
    '1960-02-02',
  ],
  'A': [
    '1999-09-19',
    '1993-02-28',
    '1968-02-09',
    '1962-12-11',
    '2002-12-07',
    '1988-10-21',
  ],
  'P': [
    '1963-10-26',
    '2010-01-09',
    '1959-03-27',
    '1978-08-19',
    '1970-06-27',
    '1973-10-12',
    '1969-12-23',
  ],
};

const soMucLoaiTruTheoNhom = <String, int>{
  'vang': 12,
  'G': 3,
  'M': 6,
  'N': 6,
  'K': 6,
  'L': 6,
  'B': 6,
  'C': 6,
  'A': 6,
  'P': 7,
};

/// 64 mục ghi, 62 ngày duy nhất (lá vàng trùng 2 ngày, thêm
/// P1–P6/S1 vòng 1); hash
/// SHA-256 của tập duy nhất sắp xếp tăng dần nối bằng `\n`
/// (không `\n` cuối). Đăng ký ghi cùng count/hash này; lệch
/// bất kỳ mục nào (malformed/thiếu/thừa/đổi ngày) đều fail.
const soNgayLoaiTruDuyNhat = 62;
const hashNgayLoaiTruSapXep =
    'ebdcb660d4c37a95fd6b3b971edccd01b70873ddf35ed9075324ee1f912d254f';

String _iso(int nam, int thang, int ngay) =>
    '$nam-${thang.toString().padLeft(2, '0')}-${ngay.toString().padLeft(2, '0')}';

/// Bộ sinh K khung khóa vòng 1: hạt giống
/// `KHUNG-KHOA-vong-1-2026-12-16`, x0 = 15 hex đầu SHA-256 =
/// 960471105718820897, LCG 64-bit, rút năm 1950–2010/tháng/
/// ngày 1–31/giờ/giới; 6 ứng viên đầu đều đạt theo đăng ký
/// vòng 1 (ứng viên đầu 1990-12-01 giờ 9 nữ).
List<String> sinhNgayK() {
  var x = BigInt.parse('960471105718820897');
  final a = BigInt.parse('6364136223846793005');
  final c = BigInt.parse('1442695040888963407');
  final matNa = (BigInt.one << 64) - BigInt.one;
  int rut(int min, int khoang) {
    x = (a * x + c) & matNa;
    final r = x >> 11;
    return min + ((r * BigInt.from(khoang)) >> 53).toInt();
  }

  return [
    for (var i = 0; i < 6; i++)
      _iso(rut(1950, 61), rut(1, 12), () {
        final ngay = rut(1, 31);
        rut(0, 24); // giờ
        rut(0, 2); // giới
        return ngay;
      }()),
  ];
}

/// Bộ sinh lá vòng 2: hạt giống `A-PHAY-vong2-2026-12-17`,
/// x0 = 15 hex đầu SHA-256 = 776742516219936952, LCG 64-bit
/// cùng hằng số bộ sinh K, rút năm 1950–2010/tháng/ngày
/// 1–31/giờ/giới (0 nam, 1 nữ); bỏ ứng viên ngày không thật,
/// trùng loại trừ (kể P1–P6/S1) hoặc trùng lá đã chọn; lấy 7
/// ứng viên đầu đạt = Q1–Q6 + stress S2 đúng thứ tự rút.
List<(String, int, int, int, int, GioiTinh, bool)> sinhLaVong2(
  Set<String> loaiTru,
) {
  var x = BigInt.parse('776742516219936952');
  final a = BigInt.parse('6364136223846793005');
  final c = BigInt.parse('1442695040888963407');
  final matNa = (BigInt.one << 64) - BigInt.one;
  int rut(int min, int khoang) {
    x = (a * x + c) & matNa;
    final r = x >> 11;
    return min + ((r * BigInt.from(khoang)) >> 53).toInt();
  }

  final ketQua = <(String, int, int, int, int, GioiTinh, bool)>[];
  final daChon = <String>{};
  while (ketQua.length < 7) {
    final nam = rut(1950, 61);
    final thang = rut(1, 12);
    final ngay = rut(1, 31);
    final gio = rut(0, 24);
    final gioi = rut(0, 2);
    final d = DateTime.utc(nam, thang, ngay);
    if ((d.year, d.month, d.day) != (nam, thang, ngay)) continue;
    final iso = _iso(nam, thang, ngay);
    if (loaiTru.contains(iso) || !daChon.add(iso)) continue;
    final i = ketQua.length;
    ketQua.add((
      i < 6 ? 'Q${i + 1}' : 'S2',
      nam,
      thang,
      ngay,
      gio,
      gioi == 0 ? GioiTinh.nam : GioiTinh.nu,
      i == 6,
    ));
  }
  return ketQua;
}

/// Kiểm loại trừ fail-closed, trả tập ngày duy nhất. Mọi mục
/// phải đúng `YYYY-MM-DD` + ngày thật, đủ số mục từng nhóm,
/// K khớp bộ sinh, count/hash tập sắp xếp khớp đăng ký,
/// Q1–Q6/S2 khớp bộ sinh hạt giống mới và không trùng
/// nhau/không trùng loại trừ (kể P1–P6/S1).
Set<String> kiemLoaiTru() {
  expect(ngayLoaiTruTheoNhom.keys.toSet(), soMucLoaiTruTheoNhom.keys.toSet());
  final tatCa = <String>[];
  for (final e in ngayLoaiTruTheoNhom.entries) {
    expect(
      e.value.length,
      soMucLoaiTruTheoNhom[e.key],
      reason: 'nhóm ${e.key}',
    );
    for (final iso in e.value) {
      final khop = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(iso);
      expect(khop, isNotNull, reason: 'ngày loại trừ malformed: $iso');
      final nam = int.parse(khop!.group(1)!);
      final thang = int.parse(khop.group(2)!);
      final ngay = int.parse(khop.group(3)!);
      final d = DateTime.utc(nam, thang, ngay);
      expect(
        (d.year, d.month, d.day),
        (nam, thang, ngay),
        reason: 'ngày loại trừ không tồn tại: $iso',
      );
      tatCa.add(iso);
    }
  }
  expect(sinhNgayK(), ngayLoaiTruTheoNhom['K'], reason: 'bộ sinh K lệch');
  final duyNhat = tatCa.toSet();
  expect(duyNhat.length, soNgayLoaiTruDuyNhat);
  final sapXep = duyNhat.toList()..sort();
  expect(sha256Hex(utf8.encode(sapXep.join('\n'))), hashNgayLoaiTruSapXep);
  expect(sinhLaVong2(duyNhat), laVong2, reason: 'lá Q/S2 lệch bộ sinh');
  final ngayPS = [for (final la in laVong2) _iso(la.$2, la.$3, la.$4)];
  expect(ngayPS.toSet().length, ngayPS.length, reason: 'Q1–Q6/S2 trùng nhau');
  for (final iso in ngayPS) {
    expect(duyNhat.contains(iso), isFalse, reason: 'lá đo trùng loại trừ $iso');
  }
  return duyNhat;
}

BaiAPhay _dungLa((String, int, int, int, int, GioiTinh, bool) la) {
  final chart = TuViEngine.lap(
    TuViInput(
      nam: la.$2,
      thang: la.$3,
      ngay: la.$4,
      gio: la.$5,
      phut: 0,
      gioiTinh: la.$6,
      namXem: 2026,
    ),
  );
  final offline = TuViLuanSauOffline.dung(
    chart,
    homNay: DateTime(2026, 12, 17),
  );
  return DungAPhay.tuBaiOffline(offline);
}

/// Quét system+user một payload trước gửi: sao nhạy cảm mọi
/// biến thể (validator lõi), giới (token nam/nữ/nu), ngày sinh
/// lá (ISO + d/m/yyyy), canary/khóa trường cấm. Rỗng = sạch.
List<String> _quetPayload(
  List<Map<String, String>> messages,
  (String, int, int, int, int, GioiTinh, bool) la,
) {
  final text = messages.map((m) => m['content'] ?? '').join('\n');
  final hits = <String>[];
  if (ThucTheDongAPhay.coSaoNhayCam(text)) hits.add('sao-nhay-cam');
  // Mã vai/quan hệ đóng chứa `nam` (cung-nam/luu-nam-xem) là
  // năm, không phải giới; gỡ đúng mã đóng rồi mới quét token
  // giới đứng riêng nam/nữ/nu.
  final textQuetGioi = text
      .replaceAll('cung-nam', 'cung-namxem')
      .replaceAll('luu-nam-xem', 'luu-namxem')
      .replaceAll('nam-xem', 'namxem');
  final token = RegExp(
    r'\p{L}+',
    unicode: true,
  ).allMatches(textQuetGioi.toLowerCase()).map((m) => m.group(0)!).toSet();
  if (token.intersection(const {'nam', 'nữ', 'nu'}).isNotEmpty) {
    hits.add('gioi');
  }
  for (final ngay in [
    _iso(la.$2, la.$3, la.$4),
    '${la.$4}/${la.$3}/${la.$2}',
    '${la.$4.toString().padLeft(2, '0')}/${la.$3.toString().padLeft(2, '0')}/${la.$2}',
  ]) {
    if (text.contains(ngay)) hits.add('ngay-sinh');
  }
  for (final canary in const [
    'A_PHAY_CANARY',
    'gioiTinh',
    'ngaySinh',
    'tenNguoi',
    'CC BY-NC',
  ]) {
    if (text.contains(canary)) hits.add('canary:$canary');
  }
  return hits;
}

Future<void> _ghiBen(File f, String noiDung) async {
  final tam = File('${f.path}.tmp');
  final raf = await tam.open(mode: FileMode.write);
  await raf.writeString(noiDung);
  await raf.flush();
  await raf.close();
  await tam.rename(f.path);
}

/// Ghi file mới độc quyền + flush (fsync) — manifest/run-lock
/// live; file đã có là fail (thư mục phải rỗng hoàn toàn).
Future<void> _ghiDocQuyenFsync(File f, String noiDung) async {
  await f.create(exclusive: true);
  final raf = await f.open(mode: FileMode.write);
  await raf.writeString(noiDung);
  await raf.flush();
  await raf.close();
}

/// Cổng ngày mercury-3: chỉ đo tới hết 28/12/2026 giờ Việt
/// Nam (UTC+7 cố định). Quá hạn là thí nghiệm mới, dừng.
bool _conHanDo([DateTime? bayGioUtc]) {
  final vn = (bayGioUtc ?? DateTime.now().toUtc()).add(
    const Duration(hours: 7),
  );
  return !DateTime.utc(
    vn.year,
    vn.month,
    vn.day,
  ).isAfter(DateTime.utc(2026, 12, 28));
}

/// File đăng ký vòng 2 (rubric giữ nguyên vòng 1).
const _duongDangKy = 'docs/nghien-cuu/dang-ky-do-a-phay-vong2-2026-12-17.md';

/// Toàn bộ file mục mã băm đăng ký phải ghi (29 file): code/
/// test/harness/rubric + closure 18 file Dart + pubspec.yaml/
/// pubspec.lock/analysis_options.yaml + connector (dynamic_
/// credentials.py, test_api.py, CONNECTOR.md, connector.yaml).
/// Thiếu/thừa một
/// file trong đăng ký là lệch, dừng trước manifest.
const _fileHashDangKy = <String>[
  'lib/tuvi/luan_sau/tuvi_luan_sau_a_phay.dart',
  'test/tuvi/luan_sau/a_phay_test.dart',
  'docs/nghien-cuu/harness-a-phay-vong2-2026-12-17.dart',
  'docs/nghien-cuu/rubric-giam-khao-a-phay-2026-12-17.md',
  'lib/core/ai/ai_chan_doan_log.dart',
  'lib/core/ai/ai_race_guard.dart',
  'lib/core/ai/ai_service.dart',
  'lib/tuvi/ai/tuvi_ai_an_toan.dart',
  'lib/tuvi/ai/tuvi_ai_du_lieu.dart',
  'lib/tuvi/ai/tuvi_ai_kiem.dart',
  'lib/tuvi/ai/tuvi_ai_luan_giai.dart',
  'lib/tuvi/ai/tuvi_ai_prompt.dart',
  'lib/tuvi/logic/quy_tac_viet.dart',
  'lib/tuvi/logic/tuvi_engine.dart',
  'lib/tuvi/luan_sau/tuvi_luan_sau_ai.dart',
  'lib/tuvi/luan_sau/tuvi_luan_sau_khung_khoa.dart',
  'lib/tuvi/luan_sau/tuvi_luan_sau_offline.dart',
  'lib/tuvi/luan_sau/tuvi_luan_sau_thang.dart',
  'lib/tuvi/model/ten_tieng_viet.dart',
  'lib/tuvi/model/tuvi_chart.dart',
  'lib/tuvi/model/tuvi_input.dart',
  'lib/tuvi/xuat_file/xuat_bai_luan.dart',
  'pubspec.yaml',
  'pubspec.lock',
  'analysis_options.yaml',
  '/opt/muse/skills/custom-connector-setup/bin/dynamic_credentials.py',
  '~/workspace/custom-connectors/custom.inceptionlabs/bin/test_api.py',
  '~/workspace/custom-connectors/custom.inceptionlabs/CONNECTOR.md',
  '~/workspace/custom-connectors/custom.inceptionlabs/connector.yaml',
];

String _duongThat(String duong) => duong.startsWith('~/')
    ? '${Platform.environment['HOME']}/${duong.substring(2)}'
    : duong;

String _hashFile(String duong) =>
    sha256Hex(File(_duongThat(duong)).readAsBytesSync());

/// Đọc mục mã băm đăng ký: mỗi dòng `- \`đường\` \`sha256\``.
/// Trả map đường → hash đã đăng ký; sai định dạng là fail.
Map<String, String> _hashTrongDangKy() {
  final van = File(_duongDangKy).readAsStringSync();
  final batDau = van.indexOf('## Mã băm đăng ký lại');
  expect(batDau, greaterThanOrEqualTo(0), reason: 'đăng ký thiếu mục mã băm');
  final conLai = van.substring(batDau);
  final ketThuc = conLai.indexOf('\n## ', 1);
  final muc = ketThuc < 0 ? conLai : conLai.substring(0, ketThuc);
  final map = <String, String>{};
  for (final m in RegExp(
    r'^- `([^`]+)` `([0-9a-f]{64})`',
    multiLine: true,
  ).allMatches(muc)) {
    expect(
      map.containsKey(m.group(1)),
      isFalse,
      reason: 'đăng ký trùng dòng hash ${m.group(1)}',
    );
    map[m.group(1)!] = m.group(2)!;
  }
  return map;
}

/// Expect hash toàn bộ đăng ký+closure+pubspec/lock+connector
/// khớp file thật; lệch/thiếu/thừa là dừng (fail) trước
/// manifest. Trả map hash thật để ghi manifest.
Map<String, String> kiemHashDangKy() {
  final dangKy = _hashTrongDangKy();
  expect(
    dangKy.keys.toSet(),
    _fileHashDangKy.toSet(),
    reason: 'mục mã băm đăng ký thiếu/thừa file so với danh sách chốt',
  );
  final that = <String, String>{};
  for (final duong in _fileHashDangKy) {
    final hash = _hashFile(duong);
    expect(
      hash,
      dangKy[duong],
      reason:
          'hash lệch đăng ký: $duong (đổi file sau đăng ký là hết hiệu lực)',
    );
    that[duong] = hash;
  }
  return that;
}

Map<String, Object?> _snapshotLa(
  String maLa,
  bool stress,
  BaiAPhay bai,
  KetQuaAPhay kq,
) {
  final theoMa = {for (final m in bai.muc) m.ma: m};
  final chuThanhPhanChung = bai.thanhPhanVan.fold<int>(
    0,
    (t, tp) => t + tp.chuThanhPhanChung,
  );
  final chuDoanAPhay = bai.muc.fold<int>(
    0,
    (t, m) => t + demChuAPhay(kq.vanHien[m.ma] ?? ''),
  );
  final chuDoanOffline = bai.muc.fold<int>(
    0,
    (t, m) => t + demChuAPhay(m.vanOffline),
  );
  final chuToanAPhay = chuThanhPhanChung + chuDoanAPhay;
  final chuToanOffline = chuThanhPhanChung + chuDoanOffline;
  return {
    'la': maLa,
    'stress': stress,
    'duChuan': bai.duChuan,
    'maAiDat': kq.maAiDat.toList()..sort(),
    'soRequest': kq.soRequest,
    'tokenVaoSo': kq.tokenVaoSo,
    'tokenRaSo': kq.tokenRaSo,
    'tokenVaoBao': kq.tokenVaoBao,
    'tokenRaBao': kq.tokenRaBao,
    'maLoi': kq.maLoi,
    'loiTheoMuc': kq.loiTheoMuc,
    'attempts': [
      for (final a in kq.attempts)
        {
          'chiSoRequest': a.chiSoRequest,
          'thuTu': a.thuTu,
          'httpStatus': a.httpStatus,
          'tuChoiTruocSinh': a.tuChoiTruocSinh,
          'tokenVao': a.tokenVao,
          'tokenRa': a.tokenRa,
          'timeout': a.timeout,
          'bodyVuotTran': a.bodyVuotTran,
          'truocGui': a.truocGui,
          'moHo': a.moHo,
          'usageHopLe': a.usageHopLe,
        },
    ],
    // Gói văn đầy đủ hai bản cùng thành phần chung theo thứ tự
    // hiện (nhãn/gạch ý/gạch căn cứ hiển thị/gợi ý nguyên tắc),
    // chỉ khác văn đoạn từng mục; số chữ đoạn/thành phần
    // chung/toàn bài từng bản để rubric xét cờ lệch >15%.
    'goiVanDayDu': {
      'thanhPhan': [
        for (final tp in bai.thanhPhanVan)
          {
            'loai': tp.loai,
            'maMuc': tp.maMuc,
            'nhan': tp.nhan,
            'gachYChinh': tp.gachYChinh,
            'gachCanCuHienThi': tp.gachCanCuHienThi,
            'goiYNguyenTac': tp.goiYNguyenTac,
            'vanDoanBanAPhay': tp.maMuc == null
                ? ''
                : (kq.vanHien[tp.maMuc] ?? ''),
            'vanDoanBanOffline': tp.maMuc == null
                ? ''
                : theoMa[tp.maMuc]!.vanOffline,
            'chuThanhPhanChung': tp.chuThanhPhanChung,
            'chuDoanBanAPhay': tp.maMuc == null
                ? 0
                : demChuAPhay(kq.vanHien[tp.maMuc] ?? ''),
            'chuDoanBanOffline': tp.maMuc == null
                ? 0
                : demChuAPhay(theoMa[tp.maMuc]!.vanOffline),
          },
      ],
      'chuThanhPhanChung': chuThanhPhanChung,
      'chuDoanBanAPhay': chuDoanAPhay,
      'chuDoanBanOffline': chuDoanOffline,
      'chuToanBaiBanAPhay': chuToanAPhay,
      'chuToanBaiBanOffline': chuToanOffline,
      // Cờ lệch >15% xét phân số nguyên (nhân chéo), không
      // làm tròn phần trăm trước khi so: 15,004% vẫn bật cờ.
      'lechDoDaiToanBaiPhanTram': chuToanOffline == 0
          ? 0
          : (chuToanAPhay - chuToanOffline).abs() * 100 / chuToanOffline,
      'lechDoDaiToanBaiTuSo': (chuToanAPhay - chuToanOffline).abs() * 100,
      'lechDoDaiToanBaiMauSo': chuToanOffline,
      'coLechDoDaiToanBaiTren15':
          chuToanOffline > 0 &&
          (chuToanAPhay - chuToanOffline).abs() * 100 > 15 * chuToanOffline,
    },
    'muc': [
      for (final m in bai.muc)
        {
          'ma': m.ma,
          'nhom': m.nhom,
          'vai': m.vai,
          'phia': m.phia,
          'nhan': m.nhan,
          'thang': m.thang,
          'doDaiChu': [m.doDaiMin, m.doDaiMax],
          'gachYChinh': m.yChinh,
          'gachCanCuHienThi': m.gachCanCuHienThi,
          'yChinhPayload': m.yChinhPayload,
          'allowlistHien': m.allowlistHien,
          'canCu': [
            for (final e in m.canCu)
              {
                'maE': e.ma,
                'noiDungGui': e.noiDungGui,
                'quanHe': e.quanHe,
                'chieu': e.chieu,
              },
          ],
          // Văn đoạn riêng: offline đúng doanNoiOffline không
          // lặp gạch ý; AI đạt riêng, hiện = AI đạt hoặc offline.
          'vanDoanOffline': m.vanOffline,
          'vanDoanAi': kq.maAiDat.contains(m.ma) ? kq.vanHien[m.ma] : null,
          'vanDoanHien': kq.vanHien[m.ma],
          'vanOffline': m.vanOffline,
          'vanHien': kq.vanHien[m.ma],
          'aiDat': kq.maAiDat.contains(m.ma),
          'cau': [
            for (final c in kq.cauTheoMuc[m.ma] ?? const <CauAPhay>[])
              {'maE': c.maE, 'noiDung': c.noiDung},
          ],
          'chuThanhPhanChungMuc': m.chuThanhPhanChung,
          'chuDoanAi': kq.maAiDat.contains(m.ma)
              ? demChuAPhay(kq.vanHien[m.ma] ?? '')
              : 0,
          'chuDoanHien': demChuAPhay(kq.vanHien[m.ma] ?? ''),
          'chuDoanOffline': demChuAPhay(m.vanOffline),
          'chuVanHien': demChuAPhay(kq.vanHien[m.ma] ?? ''),
          'chuOffline': demChuAPhay(m.vanOffline),
        },
    ],
  };
}

/// Cầu nối localhost (python3, không chứa khóa: surrogate do
/// connector custom.inceptionlabs cấp, chỉ host đã đăng ký).
/// Trước attempt: kiểm manifest/run-lock + cổng ngày + trần
/// theo usage THẬT tích lũy, ghi ý định write-ahead fsync
/// file+thư mục rồi mới gọi provider; usage thật (thiếu usage
/// thì ước/cấp ra bảo thủ) cộng vào trần token/tiền.
const _cauNoiPython = r'''
import datetime, hashlib, hmac, json, math, os, re, sys, time, urllib.error, urllib.request
from http.server import BaseHTTPRequestHandler, HTTPServer
sys.path.insert(0, "/opt/muse/skills/custom-connector-setup/bin")
from dynamic_credentials import add_surrogate_to_request

# Token bí mật từng lượt: harness sinh ngẫu nhiên, truyền qua
# stdin (không env/file/log); mọi request phải kèm header
# X-A-Phay-Token khớp, thiếu/sai là lỗi trước gửi.
TOKEN_CAU_NOI = sys.stdin.readline().strip()
if len(TOKEN_CAU_NOI) < 32:
    print("THIEU_TOKEN_CAU_NOI", flush=True)
    sys.exit(3)
OUT = os.environ["A_PHAY_OUT"]
MAX_REQ = int(os.environ.get("A_PHAY_TRAN_REQUEST", "28"))
MAX_VAO = int(os.environ.get("A_PHAY_TRAN_VAO", "70000"))
MAX_RA = int(os.environ.get("A_PHAY_TRAN_RA", "42000"))
MAX_TIEN = float(os.environ.get("A_PHAY_TRAN_TIEN", "0.05"))
GIA_VAO, GIA_RA = 0.20 / 1e6, 0.70 / 1e6
# Trần cứng đăng ký: env/manifest không được nới quá các số này.
TRAN_CUNG = {"request": 28, "tokenVao": 70000, "tokenRa": 42000,
             "tienUsd": 0.05}
# Trần body request cầu nối + body phản hồi provider + tổng ký
# tự messages: vượt là chặn trước gửi (request) hoặc mơ hồ
# bảo thủ (phản hồi đã gửi), không đọc vô hạn vào RAM.
BODY_TOI_DA = 131072
PHAN_HOI_TOI_DA = 262144
KY_TU_MESSAGES_TOI_DA = 20000
trang_thai = {"request": 0, "vaoThuc": 0, "raThuc": 0, "tienThuc": 0.0}

def fsync_thu_muc():
    fd = os.open(OUT, os.O_DIRECTORY)
    try:
        os.fsync(fd)
    finally:
        os.close(fd)

def kiem_manifest_lock():
    """Verify manifest + run-lock trước attempt: SHA-256 file
    manifest khớp manifestSha256 trong run-lock, endpoint/
    model/temperature/reasoning/hạn/la đúng đăng ký, caps
    tranVong khớp env cầu nối và không vượt trần cứng, hashFile
    có connector.yaml + file đăng ký dạng SHA-256. Trả
    (manifest, None) nếu đạt, (None, mã lỗi) nếu lệch."""
    duong_manifest = os.path.join(OUT, "manifest.json")
    duong_lock = os.path.join(OUT, "run-lock.json")
    if not (os.path.isfile(duong_manifest) and os.path.isfile(duong_lock)):
        return None, "thieu-manifest-lock"
    try:
        with open(duong_manifest, "rb") as f:
            manifest_bytes = f.read()
        manifest = json.loads(manifest_bytes.decode("utf-8"))
        with open(duong_lock, "r", encoding="utf-8") as f:
            lock = json.load(f)
    except Exception:
        return None, "manifest-khong-doc-duoc"
    if not isinstance(manifest, dict) or not isinstance(lock, dict):
        return None, "manifest-sai-kieu"
    if lock.get("loai") != "run-lock-a-phay-vong2":
        return None, "run-lock-sai-loai"
    if lock.get("manifestSha256") != hashlib.sha256(manifest_bytes).hexdigest():
        return None, "manifest-sha256-lech"
    if (manifest.get("loai") != "manifest-a-phay-vong2"
            or manifest.get("endpoint") != "api.inceptionlabs.ai"
            or manifest.get("model") != "mercury-3"
            or manifest.get("temperature") != 0.3
            or manifest.get("reasoningEffort") != "instant"
            or manifest.get("hanNgay") != "2026-12-28"):
        return None, "manifest-sai-dang-ky"
    la = manifest.get("la")
    if (not isinstance(la, list) or not la
            or not all(isinstance(x, str) and x for x in la)
            or lock.get("la") != la):
        return None, "manifest-la-lech"
    tran = manifest.get("tranVong")
    if not isinstance(tran, dict) or set(tran) != set(TRAN_CUNG):
        return None, "manifest-caps-sai-khoa"
    for khoa in ("request", "tokenVao", "tokenRa"):
        if type(tran[khoa]) is not int or tran[khoa] <= 0:
            return None, "manifest-caps-sai-kieu"
    if type(tran["tienUsd"]) not in (int, float) or tran["tienUsd"] <= 0:
        return None, "manifest-caps-sai-kieu"
    if (tran["request"] != MAX_REQ or tran["tokenVao"] != MAX_VAO
            or tran["tokenRa"] != MAX_RA
            or abs(float(tran["tienUsd"]) - MAX_TIEN) > 1e-12):
        return None, "manifest-caps-lech-env"
    if (MAX_REQ > TRAN_CUNG["request"] or MAX_VAO > TRAN_CUNG["tokenVao"]
            or MAX_RA > TRAN_CUNG["tokenRa"]
            or MAX_TIEN > TRAN_CUNG["tienUsd"] + 1e-12):
        return None, "caps-vuot-tran-cung"
    hash_file = manifest.get("hashFile")
    if not isinstance(hash_file, dict):
        return None, "manifest-thieu-hash-file"
    for khoa_bat_buoc in (
            "~/workspace/custom-connectors/custom.inceptionlabs/connector.yaml",
            "docs/nghien-cuu/dang-ky-do-a-phay-vong2-2026-12-17.md"):
        gia_tri = hash_file.get(khoa_bat_buoc)
        if not (isinstance(gia_tri, str)
                and re.fullmatch(r"[0-9a-f]{64}", gia_tri)):
            return None, "manifest-thieu-hash-connector-yaml"
    if not all(isinstance(v, str) and re.fullmatch(r"[0-9a-f]{64}", v)
               for v in hash_file.values()):
        return None, "manifest-hash-file-sai-dang"
    return manifest, None

_manifest_dau, _loi_manifest_dau = kiem_manifest_lock()
if _manifest_dau is None:
    print("MANIFEST_LECH:" + str(_loi_manifest_dau), flush=True)
    sys.exit(2)
fsync_thu_muc()

def con_han():
    vn = datetime.datetime.now(datetime.timezone.utc) + datetime.timedelta(hours=7)
    return vn.date() <= datetime.date(2026, 12, 28)

class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args):
        raise RuntimeError("redirect refused")

OPENER = urllib.request.build_opener(NoRedirect())

def ghi_jsonl(ban_ghi):
    duong = os.path.join(OUT, "attempts.jsonl")
    with open(duong, "a", encoding="utf-8") as f:
        f.write(json.dumps(ban_ghi, ensure_ascii=False) + "\n")
        f.flush()
        os.fsync(f.fileno())
    fsync_thu_muc()

def usage_hop_le(u):
    if not isinstance(u, dict):
        return None
    v, r = u.get("prompt_tokens"), u.get("completion_tokens")
    if type(v) is int and type(r) is int and v > 0 and r > 0:
        return {"vao": v, "ra": r}
    return None

def kiem_messages(yeu_cau, manifest):
    """Validate messages/maxTokens/la và TỰ ƯỚC token vào từ
    messages (ký tự/1,7 + 200, cùng công thức harness), không
    tin uocVao client gửi. maxTokens phải đúng công thức cấp
    ra suy từ doDaiChu trong payload user. Trả
    (messages, max_tokens, uoc_vao, la, chi_so) hoặc None."""
    messages = yeu_cau.get("messages")
    max_tokens = yeu_cau.get("maxTokens")
    la, chi_so = yeu_cau.get("la"), yeu_cau.get("chiSoRequest")
    if (not isinstance(messages, list) or len(messages) != 2
            or type(max_tokens) is not int
            or not (1 <= max_tokens <= 6000)
            or la not in manifest["la"]
            or type(chi_so) is not int or not (0 <= chi_so <= 3)):
        return None
    tong_ky_tu = 0
    for i, m in enumerate(messages):
        if (not isinstance(m, dict) or set(m) != {"role", "content"}
                or m["role"] != ("system" if i == 0 else "user")
                or not isinstance(m["content"], str)
                or not m["content"]):
            return None
        tong_ky_tu += len(m["content"])
    if tong_ky_tu > KY_TU_MESSAGES_TOI_DA:
        return None
    try:
        payload = json.loads(messages[1]["content"])
        muc = payload["muc"]
        assert isinstance(muc, list) and 1 <= len(muc) <= 15
        cap_du_kien = 150
        for m in muc:
            do_dai = m["doDaiChu"]
            assert (isinstance(do_dai, list) and len(do_dai) == 2
                    and type(do_dai[0]) is int and type(do_dai[1]) is int
                    and 0 < do_dai[0] <= do_dai[1] <= 1000)
            cap_du_kien += do_dai[1] * 22 // 10 + 40
    except Exception:
        return None
    if max_tokens != cap_du_kien:
        return None
    uoc_vao = math.ceil(tong_ky_tu / 1.7) + 200
    return messages, max_tokens, uoc_vao, la, chi_so

class Handler(BaseHTTPRequestHandler):
    # HTTP/1.1 keep-alive + Content-Length mọi phản hồi: client
    # Dart tái dùng kết nối, HTTP/1.0 đóng mỗi request gây
    # broken pipe chập chờn (mơ hồ giả ở live).
    protocol_version = "HTTP/1.1"
    def log_message(self, *args):
        pass
    def _tra(self, obj):
        body = json.dumps(obj, ensure_ascii=False).encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)
    def _token_ok(self):
        return hmac.compare_digest(
            self.headers.get("X-A-Phay-Token", ""), TOKEN_CAU_NOI)
    def do_GET(self):
        if not self._token_ok():
            self._tra({"loiTruocGui": "token-cau-noi", "attempt": False})
            return
        if self.path == "/health":
            self._tra({"ok": True, **trang_thai})
        else:
            self._tra({"loiTruocGui": "duong-la", "attempt": False})
    def do_POST(self):
        # Trần body: Content-Length bắt buộc, hợp lệ, ≤ trần;
        # vượt trần chặn trước gửi, đóng kết nối, không đọc
        # body khổng lồ vào RAM.
        try:
            do_dai_body = int(self.headers.get("Content-Length"))
        except Exception:
            do_dai_body = -1
        if do_dai_body < 0 or self.headers.get("Transfer-Encoding"):
            self.close_connection = True
            self._tra({"loiTruocGui": "yeu-cau-hong", "attempt": False})
            return
        if do_dai_body > BODY_TOI_DA:
            self.close_connection = True
            self._tra({"loiTruocGui": "body-vuot-tran", "attempt": False})
            return
        raw = self.rfile.read(do_dai_body)
        if not self._token_ok():
            self._tra({"loiTruocGui": "token-cau-noi", "attempt": False})
            return
        if self.path != "/chat":
            self._tra({"loiTruocGui": "duong-la", "attempt": False})
            return
        # Verify manifestSha256/caps lại từng request (chống sửa
        # manifest/run-lock sau khi cầu nối đã khởi động).
        manifest, loi_manifest = kiem_manifest_lock()
        if manifest is None:
            self._tra({"loiTruocGui": "manifest-lech", "attempt": False})
            return
        try:
            yeu_cau = json.loads(raw)
            assert isinstance(yeu_cau, dict)
        except Exception:
            self._tra({"loiTruocGui": "yeu-cau-hong", "attempt": False})
            return
        kiem = kiem_messages(yeu_cau, manifest)
        if kiem is None:
            self._tra({"loiTruocGui": "yeu-cau-hong", "attempt": False})
            return
        messages, max_tokens, uoc_vao, la, chi_so = kiem
        if not con_han():
            ghi_jsonl({"loai": "chan-ngay", "la": la, "chiSoRequest": chi_so,
                       **trang_thai})
            self._tra({"loiTruocGui": "qua-han-28-12-2026", "attempt": False})
            return
        tien = uoc_vao * GIA_VAO + max_tokens * GIA_RA
        if (trang_thai["request"] + 1 > MAX_REQ
                or trang_thai["vaoThuc"] + uoc_vao > MAX_VAO
                or trang_thai["raThuc"] + max_tokens > MAX_RA
                or trang_thai["tienThuc"] + tien > MAX_TIEN):
            ghi_jsonl({"loai": "chan-tran-truoc-attempt", "la": la,
                       "chiSoRequest": chi_so, "uocVaoTuMessages": uoc_vao,
                       **trang_thai})
            self._tra({"loiTruocGui": "vuot-tran", "attempt": False})
            return
        # Write-ahead ý định attempt: ghi bền TRƯỚC khi gọi
        # provider; ghi/fsync lỗi thì không gọi (chắc chắn
        # chưa gửi), request đã tính vào trần từ ý định.
        trang_thai["request"] += 1
        try:
            ghi_jsonl({"loai": "y-dinh-attempt", "la": la,
                       "chiSoRequest": chi_so, "uocVao": uoc_vao,
                       "capRa": max_tokens, "tienDuKien": tien,
                       **trang_thai})
        except Exception:
            self._tra({"loiTruocGui": "ghi-y-dinh-loi", "attempt": False})
            return
        payload = {"model": "mercury-3", "messages": messages,
                   "max_completion_tokens": max_tokens,
                   "temperature": 0.3, "reasoning_effort": "instant"}
        req = urllib.request.Request(
            "https://api.inceptionlabs.ai/v1/chat/completions",
            data=json.dumps(payload).encode("utf-8"),
            headers={"Accept": "application/json",
                     "Content-Type": "application/json",
                     "User-Agent": "Muse A-phay harness"},
            method="POST")
        bat_dau = time.time()
        status, content, usage, loi, mo_ho = None, None, None, None, False
        try:
            add_surrogate_to_request(req, "custom.inceptionlabs",
                                     allowed_hosts=["api.inceptionlabs.ai"])
            with OPENER.open(req, timeout=120) as resp:
                status = resp.status
                body_bytes = resp.read(PHAN_HOI_TOI_DA + 1)
            if len(body_bytes) > PHAN_HOI_TOI_DA:
                loi = "phan-hoi-vuot-tran"
                mo_ho = True
            else:
                body = json.loads(body_bytes.decode("utf-8", "replace"))
                usage = usage_hop_le(body.get("usage"))
                choices = body.get("choices") or []
                if choices and isinstance(choices[0], dict):
                    msg = choices[0].get("message") or {}
                    if isinstance(msg.get("content"), str):
                        content = msg["content"]
                if content is None:
                    loi = "phan-hoi-thieu-content"
        except urllib.error.HTTPError as exc:
            status = exc.code
            try:
                body_bytes = exc.read(PHAN_HOI_TOI_DA + 1)
                if len(body_bytes) <= PHAN_HOI_TOI_DA:
                    body = json.loads(body_bytes.decode("utf-8", "replace"))
                    usage = usage_hop_le(body.get("usage"))
            except Exception:
                pass
            loi = "http-loi"
        except Exception as exc:
            # Mạng/timeout/redirect/parse sau gửi: mơ hồ, có thể
            # provider đã xử lý — harness dừng vòng.
            loi = "transport-mo-ho:" + type(exc).__name__
            mo_ho = True
        # Usage thật tích lũy vào trần; thiếu usage tính bảo thủ
        # ước vào (tự ước từ messages) + cấp ra + tiền dự kiến.
        if usage is not None:
            trang_thai["vaoThuc"] += usage["vao"]
            trang_thai["raThuc"] += usage["ra"]
            trang_thai["tienThuc"] += usage["vao"] * GIA_VAO + usage["ra"] * GIA_RA
        else:
            trang_thai["vaoThuc"] += uoc_vao
            trang_thai["raThuc"] += max_tokens
            trang_thai["tienThuc"] += tien
        ghi_jsonl({"loai": "attempt", "la": la, "chiSoRequest": chi_so,
                   "httpStatus": status, "usage": usage,
                   "usageBatThuong": usage is None, "loi": loi,
                   "moHo": mo_ho,
                   "elapsedMs": round((time.time() - bat_dau) * 1000),
                   **trang_thai})
        self._tra({"attempt": True, "httpStatus": status,
                   "content": content, "usage": usage, "loi": loi,
                   "moHo": mo_ho})

server = HTTPServer(("127.0.0.1", 0), Handler)
print("PORT=%d" % server.server_address[1], flush=True)
server.serve_forever()
''';

/// Probe offline cầu nối (không gọi provider): manifest/
/// run-lock giả hợp lệ trong thư mục tạm; thiếu/sai token bị
/// chặn trước gửi, đúng token + body hỏng là `yeu-cau-hong`,
/// cầu nối tự ước từ messages (uocVao client khai 1 vẫn chặn
/// trần), body vượt trần bị chặn, sửa manifest sau khởi động
/// bị `manifest-lech`, caps manifest lệch env thì cầu nối
/// không khởi động — tất cả trước attempt/provider.
Future<void> _probeTokenCauNoi() async {
  const tokenProbe = 'token-probe-offline-khong-phai-bi-mat-0123456789';
  Future<void> ghiManifestGia(Directory tam, {int tranVao = 1000}) async {
    final manifestText = jsonEncode({
      'loai': 'manifest-a-phay-vong2',
      'hanNgay': '2026-12-28',
      'endpoint': 'api.inceptionlabs.ai',
      'model': 'mercury-3',
      'temperature': 0.3,
      'reasoningEffort': 'instant',
      'tranVong': {
        'request': 28,
        'tokenVao': tranVao,
        'tokenRa': 42000,
        'tienUsd': 0.05,
      },
      'la': ['Q1'],
      'hashFile': {
        '~/workspace/custom-connectors/custom.inceptionlabs/connector.yaml':
            'a' * 64,
        'docs/nghien-cuu/dang-ky-do-a-phay-vong2-2026-12-17.md': 'b' * 64,
      },
    });
    await File('${tam.path}/manifest.json').writeAsString(manifestText);
    await File('${tam.path}/run-lock.json').writeAsString(
      jsonEncode({
        'loai': 'run-lock-a-phay-vong2',
        'manifestSha256': sha256Hex(utf8.encode(manifestText)),
        'la': ['Q1'],
      }),
    );
  }

  Future<(Process, String)> khoiDongCauNoi(Directory tam) async {
    final fileCauNoi = File('${tam.path}/cau-noi.py');
    await fileCauNoi.writeAsString(_cauNoiPython);
    final cauNoi = await Process.start(
      'python3',
      [fileCauNoi.path],
      environment: {
        ...Platform.environment,
        'A_PHAY_OUT': tam.path,
        'A_PHAY_TRAN_REQUEST': '28',
        'A_PHAY_TRAN_VAO': '1000',
        'A_PHAY_TRAN_RA': '42000',
        'A_PHAY_TRAN_TIEN': '0.05',
      },
    );
    cauNoi.stdin.writeln(tokenProbe);
    await cauNoi.stdin.flush();
    final dongDau = await cauNoi.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .first
        .timeout(const Duration(seconds: 30));
    return (cauNoi, dongDau);
  }

  final tam = await Directory.systemTemp.createTemp('a-phay-token-');
  Process? cauNoi;
  try {
    await ghiManifestGia(tam);
    final (proc, dongDau) = await khoiDongCauNoi(tam);
    cauNoi = proc;
    expect(dongDau, startsWith('PORT='), reason: 'probe cầu nối: $dongDau');
    final port = int.parse(dongDau.replaceFirst('PORT=', ''));
    Future<Map<String, dynamic>> post({String? token, String? body}) async {
      // HttpClient mới mỗi request: không tái dùng kết nối cầu
      // nối đã đóng (broken pipe chập chờn).
      final client = HttpClient();
      try {
        final req = await client.post('127.0.0.1', port, '/chat');
        req.headers.contentType = ContentType.json;
        if (token != null) req.headers.set('x-a-phay-token', token);
        final bodyGui = body ?? '{"hong":true}';
        // Content-Length tường minh: cầu nối chặn chunked/trần body.
        req.contentLength = utf8.encode(bodyGui).length;
        req.write(bodyGui);
        final resp = await req.close();
        return jsonDecode(await resp.transform(utf8.decoder).join())
            as Map<String, dynamic>;
      } finally {
        client.close(force: true);
      }
    }

    expect((await post())['loiTruocGui'], 'token-cau-noi');
    expect((await post(token: 'sai-token'))['loiTruocGui'], 'token-cau-noi');
    final dungToken = await post(token: tokenProbe);
    expect(dungToken['loiTruocGui'], 'yeu-cau-hong');
    expect(dungToken['attempt'], isFalse);

    // Tự ước từ messages: system 2000 ký tự -> ước > trần vào
    // probe 1000 dù client khai uocVao=1; maxTokens đúng công
    // thức doDaiChu [45,70] -> 344.
    String bodyHopLe(int kyTuSystem) => jsonEncode({
      'la': 'Q1',
      'chiSoRequest': 0,
      'messages': [
        {'role': 'system', 'content': 'x' * kyTuSystem},
        {
          'role': 'user',
          'content': jsonEncode({
            'muc': [
              {
                'ma': 'M01',
                'doDaiChu': [45, 70],
              },
            ],
          }),
        },
      ],
      'maxTokens': 344,
      'uocVao': 1,
    });
    final tuUoc = await post(token: tokenProbe, body: bodyHopLe(2000));
    expect(tuUoc['loiTruocGui'], 'vuot-tran', reason: 'tự ước từ messages');
    expect(tuUoc['attempt'], isFalse);

    // Trần body: Content-Length vượt 131072 bị chặn trước gửi
    // (socket thô, không gửi hết body).
    final socket = await Socket.connect('127.0.0.1', port);
    socket.write(
      'POST /chat HTTP/1.1\r\nHost: 127.0.0.1\r\n'
      'Content-Type: application/json\r\n'
      'X-A-Phay-Token: $tokenProbe\r\n'
      'Content-Length: 131073\r\nConnection: close\r\n\r\n'
      '${'x' * 100}',
    );
    await socket.flush();
    final phanHoiBody = await utf8
        .decodeStream(socket)
        .timeout(const Duration(seconds: 30));
    await socket.close();
    expect(phanHoiBody, contains('body-vuot-tran'));

    // Sửa manifest sau khởi động: manifestSha256 lệch run-lock
    // -> manifest-lech trước attempt, kể cả request hợp lệ nhỏ.
    await File('${tam.path}/manifest.json').writeAsString(
      '${await File('${tam.path}/manifest.json').readAsString()} ',
      mode: FileMode.append,
    );
    final suaManifest = await post(token: tokenProbe, body: bodyHopLe(10));
    expect(suaManifest['loiTruocGui'], 'manifest-lech');
    expect(suaManifest['attempt'], isFalse);
    // Không ý định attempt nào được ghi trong toàn probe.
    final jsonl = File('${tam.path}/attempts.jsonl');
    if (jsonl.existsSync()) {
      expect(jsonl.readAsStringSync(), isNot(contains('y-dinh-attempt')));
    }
  } finally {
    cauNoi?.kill();
    await tam.delete(recursive: true);
  }

  // Caps manifest lệch env cầu nối: không khởi động.
  final tam2 = await Directory.systemTemp.createTemp('a-phay-caps-');
  Process? cauNoi2;
  try {
    await ghiManifestGia(tam2, tranVao: 999);
    final (proc2, dongDau2) = await khoiDongCauNoi(tam2);
    cauNoi2 = proc2;
    expect(dongDau2, startsWith('MANIFEST_LECH'), reason: dongDau2);
    expect(await proc2.exitCode.timeout(const Duration(seconds: 30)), 2);
  } finally {
    cauNoi2?.kill();
    await tam2.delete(recursive: true);
  }
}

void main() {
  final mode = Platform.environment['A_PHAY_MODE'] ?? 'offline';
  final thuMucKetQua =
      Platform.environment['A_PHAY_OUT'] ?? '/tmp/a-phay-vong2';

  test('harness A′ vòng 2 ($mode)', () async {
    if (mode == 'xoa-log-tho') {
      expect(
        Platform.environment['A_PHAY_SANG_LOC_XONG'],
        '1',
        reason: 'chỉ xóa log thô sau khi báo cáo đã sàng lọc',
      );
      final daXoa = <String>[];
      for (final ten in ['attempts.jsonl', 'cau-noi.py']) {
        final f = File('$thuMucKetQua/$ten');
        if (f.existsSync()) {
          await f.delete();
          daXoa.add(ten);
        }
      }
      // ignore: avoid_print
      print('DA_XOA_LOG_THO ${jsonEncode(daXoa)}');
      return;
    }

    // Loại trừ nhúng + dựng lá (chỉ lá giả đăng ký).
    kiemLoaiTru();
    expect(_conHanDo(DateTime.utc(2026, 12, 28, 16, 59)), isTrue);
    expect(_conHanDo(DateTime.utc(2026, 12, 28, 17, 0)), isFalse);
    final baiTheoLa = <String, BaiAPhay>{};
    for (final la in laVong2) {
      final bai = _dungLa(la);
      expect(bai.duChuan, isTrue, reason: '${la.$1} không đủ 11+4');
      expect(
        bai.thanhPhanVan.length,
        20,
        reason: '${la.$1} gói văn 15 mục + 5 nguyên tắc',
      );
      baiTheoLa[la.$1] = bai;
    }

    // Probe máy quét payload bằng mẫu bẩn tổng hợp (không gửi).
    final mauBan = _quetPayload([
      {'role': 'system', 'content': 'Tang-Mon A_PHAY_CANARY'},
      {
        'role': 'user',
        'content':
            'nam ${_iso(laVong2.first.$2, laVong2.first.$3, laVong2.first.$4)}',
      },
    ], laVong2.first);
    expect(mauBan, containsAll(['sao-nhay-cam', 'gioi', 'ngay-sinh']));
    expect(mauBan.any((h) => h.startsWith('canary:')), isTrue);

    // Mô phỏng bound R1/R2, sửa 1 mục tháng R3+R4, quét
    // system+user mọi payload R1–R4, snapshot gói văn.
    final moPhong = <String, Object?>{};
    for (final la in laVong2) {
      final bai = baiTheoLa[la.$1]!;
      final lop2Gui = [
        for (final m in bai.lop2)
          if (m.coTheGui) m,
      ];
      final hongUuTienThang = [
        ...bai.thang.where((m) => m.coTheGui),
        ...lop2Gui,
      ];
      final loiGia = {
        for (final m in hongUuTienThang) m.ma: ['thieu-muc', 'validator-loai'],
      };
      final msgR1 = APhayAiService.dungMessages(muc: lop2Gui);
      final msgR2 = APhayAiService.dungMessages(muc: bai.thang);
      final msgR3 = APhayAiService.dungMessages(
        muc: hongUuTienThang,
        loiGanCo: loiGia,
      );
      final msgR4 = APhayAiService.dungMessages(
        muc: hongUuTienThang,
        loiGanCo: loiGia,
      );
      for (final (ten, msg) in [
        ('R1', msgR1),
        ('R2', msgR2),
        ('R3', msgR3),
        ('R4', msgR4),
      ]) {
        expect(
          _quetPayload(msg, la),
          isEmpty,
          reason: '${la.$1} $ten payload bẩn',
        );
      }
      final uocR1 = APhayAiService.uocTinhTokenVao(msgR1);
      final uocR2 = APhayAiService.uocTinhTokenVao(msgR2);
      final capR1 = APhayAiService.congThucCapRa(lop2Gui);
      final capR2 = APhayAiService.congThucCapRa(bai.thang);
      // Sửa đúng 1 mục tháng ở R3 rồi R4 (nếu còn hỏng): bound
      // động từ sổ còn lại sau R1/R2 dùng đúng ước/cấp mô phỏng.
      var suaThangVua = true;
      var suaThangUocMax = 0;
      var suaThangCapMax = 0;
      for (final m in bai.thang) {
        final msgSua = APhayAiService.dungMessages(
          muc: [m],
          loiGanCo: {
            m.ma: ['thieu-muc', 'validator-loai'],
          },
        );
        expect(_quetPayload(msgSua, la), isEmpty);
        final uocSua = APhayAiService.uocTinhTokenVao(msgSua);
        final capSua = APhayAiService.congThucCapRa([m]);
        suaThangUocMax = uocSua > suaThangUocMax ? uocSua : suaThangUocMax;
        suaThangCapMax = capSua > suaThangCapMax ? capSua : suaThangCapMax;
        final boundR3 = APhayAiService.phanBoDong(
          2,
          uocR1 + uocR2,
          capR1 + capR2,
        );
        final boundR4 = APhayAiService.phanBoDong(
          3,
          uocR1 + uocR2 + uocSua,
          capR1 + capR2 + capSua,
        );
        if (uocSua > boundR3.$1 ||
            capSua > boundR3.$2 ||
            uocSua > boundR4.$1 ||
            capSua > boundR4.$2) {
          suaThangVua = false;
        }
      }
      // Snapshot probe toàn offline: thành phần chung + số chữ.
      final kqOffline = KetQuaAPhay(
        vanHien: {for (final m in bai.muc) m.ma: m.vanOffline},
        cauTheoMuc: const {},
        attempts: const [],
        maAiDat: const {},
        soRequest: 0,
        tokenVaoSo: 0,
        tokenRaSo: 0,
        tokenVaoBao: null,
        tokenRaBao: null,
        maLoi: const ['khong-dat'],
        daHuy: false,
        loiTheoMuc: const {},
      );
      final snap = _snapshotLa(la.$1, la.$7, bai, kqOffline);
      final goiVan = snap['goiVanDayDu']! as Map<String, Object?>;
      final thanhPhan = goiVan['thanhPhan']! as List<Object?>;
      expect(thanhPhan.length, 20);
      expect(
        thanhPhan.where((tp) => (tp! as Map)['loai'] == 'nguyen-tac').length,
        5,
      );
      for (final m in bai.muc) {
        expect(m.vanOffline, m.doanOffline);
      }
      expect(
        goiVan['chuToanBaiBanOffline'],
        (goiVan['chuThanhPhanChung']! as int) +
            (goiVan['chuDoanBanOffline']! as int),
      );
      // Cờ lệch phân số nguyên khớp nhân chéo, không làm tròn.
      expect(
        goiVan['coLechDoDaiToanBaiTren15'],
        (goiVan['lechDoDaiToanBaiTuSo']! as int) >
            15 * (goiVan['lechDoDaiToanBaiMauSo']! as int),
      );
      moPhong[la.$1] = {
        'E': [for (final m in bai.muc) m.canCu.length],
        'uocR1': uocR1,
        'phanBoVaoR1': APhayAiService.phanBoBound[0].$1,
        'capR1': capR1,
        'phanBoRaR1': APhayAiService.phanBoBound[0].$2,
        'uocR2': uocR2,
        'phanBoVaoR2': APhayAiService.phanBoBound[1].$1,
        'capR2': capR2,
        'phanBoRaR2': APhayAiService.phanBoBound[1].$2,
        'vuotBoundR1':
            uocR1 > APhayAiService.phanBoBound[0].$1 ||
            capR1 > APhayAiService.phanBoBound[0].$2,
        'vuotBoundR2':
            uocR2 > APhayAiService.phanBoBound[1].$1 ||
            capR2 > APhayAiService.phanBoBound[1].$2,
        'sua1ThangUocMax': suaThangUocMax,
        'sua1ThangCapMax': suaThangCapMax,
        'sua1ThangR3R4Vua': suaThangVua,
        'chuThanhPhanChung': goiVan['chuThanhPhanChung'],
        'chuDoanOffline': goiVan['chuDoanBanOffline'],
        'chuToanBaiOffline': goiVan['chuToanBaiBanOffline'],
      };
    }
    // ignore: avoid_print
    print(
      'MO_PHONG_BOUND ${jsonEncode({'loaiTruDuyNhat': soNgayLoaiTruDuyNhat, 'hashLoaiTru': hashNgayLoaiTruSapXep, 'la': moPhong})}',
    );
    for (final la in laVong2) {
      final mp = moPhong[la.$1]! as Map<String, Object?>;
      expect(mp['vuotBoundR1'], isFalse, reason: '${la.$1} R1 vượt bound');
      expect(mp['vuotBoundR2'], isFalse, reason: '${la.$1} R2 vượt bound');
      expect(
        mp['sua1ThangR3R4Vua'],
        isTrue,
        reason: '${la.$1} sửa 1 tháng R3/R4 không vừa',
      );
    }

    await _probeTokenCauNoi();
    if (Platform.environment['A_PHAY_KIEM_HASH'] == '1') {
      // Probe offline cổng hash live (không ghi manifest/gọi).
      kiemHashDangKy();
      // ignore: avoid_print
      print('HASH_DANG_KY_KHOP ${_fileHashDangKy.length} file');
    }
    if (mode == 'offline') return;
    expect(mode, 'live', reason: 'A_PHAY_MODE không hợp lệ');

    // Cổng live: duyệt tường minh + cổng ngày + thư mục rỗng
    // hoàn toàn + manifest/run-lock fsync trước cầu nối.
    expect(
      Platform.environment['A_PHAY_DUYET_LIVE'],
      'mercury-3|api.inceptionlabs.ai|0.05',
      reason: 'chưa duyệt tường minh endpoint/model/trần tiền vòng 2',
    );
    expect(_conHanDo(), isTrue, reason: 'quá hạn 28/12/2026, dừng trình quyết');
    // Expect hash toàn bộ đăng ký+closure+pubspec/lock+
    // connector + SHA file đăng ký đã duyệt, TRƯỚC manifest/
    // thư mục kết quả/cầu nối: lệch là dừng tại đây.
    final hashThat = kiemHashDangKy();
    expect(
      Platform.environment['A_PHAY_DANG_KY_SHA256'],
      _hashFile(_duongDangKy),
      reason: 'SHA-256 đăng ký chưa duyệt/không khớp file đăng ký',
    );
    final loaiThuMuc = await FileSystemEntity.type(
      thuMucKetQua,
      followLinks: false,
    );
    if (loaiThuMuc == FileSystemEntityType.notFound) {
      await Directory(thuMucKetQua).create(recursive: true);
    } else {
      expect(
        loaiThuMuc,
        FileSystemEntityType.directory,
        reason: 'A_PHAY_OUT không phải thư mục',
      );
      expect(
        Directory(thuMucKetQua).listSync(followLinks: false),
        isEmpty,
        reason: 'thư mục kết quả phải rỗng hoàn toàn, không chạy bù',
      );
    }
    // SDK/Python ghi vào manifest để tái lập môi trường đo:
    // Dart Platform.version, Flutter --version, Python cầu nối.
    final phienBanPython = await Process.run('python3', ['--version']);
    expect(
      phienBanPython.exitCode,
      0,
      reason: 'không đọc được phiên bản Python cầu nối',
    );
    final phienBanFlutter = await Process.run(
      '${Platform.environment['HOME']}/flutter/bin/flutter',
      ['--version'],
    );
    expect(
      phienBanFlutter.exitCode,
      0,
      reason: 'không đọc được phiên bản Flutter SDK',
    );
    final manifest = <String, Object?>{
      'loai': 'manifest-a-phay-vong2',
      'sdk': {
        'dart': Platform.version,
        'flutter': '${phienBanFlutter.stdout}'.trim(),
        'python': '${phienBanPython.stdout}${phienBanPython.stderr}'.trim(),
      },
      'taoLucUtc': DateTime.now().toUtc().toIso8601String(),
      'hanNgay': '2026-12-28',
      'endpoint': 'api.inceptionlabs.ai',
      'model': 'mercury-3',
      'temperature': 0.3,
      'reasoningEffort': 'instant',
      'tranVong': {
        'request': 28,
        'tokenVao': 70000,
        'tokenRa': 42000,
        'tienUsd': 0.05,
      },
      'la': [for (final la in laVong2) la.$1],
      'loaiTru': {
        'soNgayDuyNhat': soNgayLoaiTruDuyNhat,
        'hashTapSapXep': hashNgayLoaiTruSapXep,
      },
      // Hash thật toàn bộ file đã expect khớp đăng ký ở trên
      // (code/test/harness/rubric/closure/pubspec/lock/
      // connector) + file đăng ký.
      'hashFile': {...hashThat, _duongDangKy: _hashFile(_duongDangKy)},
    };
    final manifestText = const JsonEncoder.withIndent('  ').convert(manifest);
    await _ghiDocQuyenFsync(File('$thuMucKetQua/manifest.json'), manifestText);
    await _ghiDocQuyenFsync(
      File('$thuMucKetQua/run-lock.json'),
      const JsonEncoder.withIndent('  ').convert({
        'loai': 'run-lock-a-phay-vong2',
        'pid': pid,
        'taoLucUtc': DateTime.now().toUtc().toIso8601String(),
        'manifestSha256': sha256Hex(utf8.encode(manifestText)),
        'la': [for (final la in laVong2) la.$1],
      }),
    );
    // Đồng bộ thư mục chứa manifest/run-lock trước attempt
    // (cầu nối cũng fsync thư mục trước ý định đầu tiên).
    final sync = await Process.run('sync', const <String>[]);
    expect(sync.exitCode, 0, reason: 'sync manifest/run-lock thất bại');

    // Khởi động cầu nối localhost (tự kiểm manifest/run-lock).
    final fileCauNoi = File('$thuMucKetQua/cau-noi.py');
    await _ghiBen(fileCauNoi, _cauNoiPython);
    final cauNoi = await Process.start(
      'python3',
      [fileCauNoi.path],
      environment: {
        ...Platform.environment,
        'A_PHAY_OUT': thuMucKetQua,
        'A_PHAY_TRAN_REQUEST': '28',
        'A_PHAY_TRAN_VAO': '70000',
        'A_PHAY_TRAN_RA': '42000',
        'A_PHAY_TRAN_TIEN': '0.05',
      },
    );
    addTearDown(() => cauNoi.kill());
    // Token bí mật ngẫu nhiên từng lượt: chỉ qua stdin cầu nối
    // + header request, không ghi manifest/log/snapshot.
    final tokenCauNoi = base64UrlEncode([
      for (var i = 0; i < 32; i++) Random.secure().nextInt(256),
    ]);
    cauNoi.stdin.writeln(tokenCauNoi);
    await cauNoi.stdin.flush();
    final dongDau = await cauNoi.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .first
        .timeout(const Duration(seconds: 30));
    expect(
      dongDau,
      startsWith('PORT='),
      reason: 'cầu nối không khởi động: $dongDau',
    );
    final port = int.parse(dongDau.replaceFirst('PORT=', ''));

    var dungVong = false;
    var moHo = false;
    ChatAiLuanSauFn chatChoLa(
      (String, int, int, int, int, GioiTinh, bool) la,
    ) => (yeuCau) async {
      if (dungVong || moHo) {
        throw StateError('loi-truoc-gui:dung-vong');
      }
      if (!_conHanDo()) {
        dungVong = true;
        throw StateError('loi-truoc-gui:qua-han-28-12-2026');
      }
      final hits = _quetPayload(yeuCau.messages, la);
      if (hits.isNotEmpty) {
        dungVong = true;
        throw StateError('loi-truoc-gui:quet-payload:${hits.join(',')}');
      }
      if (!yeuCau.tranRequest.tieuThu()) {
        throw StateError('het-tran-request');
      }
      final chiSo = yeuCau.tranRequest.daDung - 1;
      Map<String, dynamic> body;
      // HttpClient mới mỗi request cầu nối: không tái dùng kết
      // nối đã đóng gây broken pipe/mơ hồ giả.
      final client = HttpClient();
      try {
        final req = await client.post('127.0.0.1', port, '/chat');
        req.headers.contentType = ContentType.json;
        req.headers.set('x-a-phay-token', tokenCauNoi);
        final bodyGui = jsonEncode({
          'la': la.$1,
          'chiSoRequest': chiSo,
          'messages': yeuCau.messages,
          'maxTokens': yeuCau.maxTokens,
          'uocVao': APhayAiService.uocTinhTokenVao(yeuCau.messages),
        });
        // Content-Length tường minh: cầu nối chặn chunked/trần body.
        req.contentLength = utf8.encode(bodyGui).length;
        req.write(bodyGui);
        final resp = await req.close().timeout(const Duration(seconds: 150));
        body = jsonDecode(
          await resp.transform(utf8.decoder).join(),
        ) as Map<String, dynamic>;
      } catch (_) {
        // Đứt/timeout/hỏng phản hồi cầu nối sau khi đã gửi ý
        // định: mơ hồ, dừng vòng, không loi-truoc-gui gọi tiếp.
        moHo = true;
        throw const LoiTransportMoHoAPhay();
      } finally {
        client.close(force: true);
      }
      if (body['attempt'] != true) {
        final loi = '${body['loiTruocGui']}';
        if (const {
          'vuot-tran',
          'qua-han-28-12-2026',
          'thieu-manifest-lock',
          'ghi-y-dinh-loi',
          'token-cau-noi',
          'manifest-lech',
          'body-vuot-tran',
          'yeu-cau-hong',
        }.contains(loi)) {
          dungVong = true;
        }
        throw StateError('loi-truoc-gui:$loi');
      }
      final usage = body['usage'] as Map<String, dynamic>?;
      final status = body['httpStatus'] as int?;
      yeuCau.onAttempt?.call(
        AiAttemptUsage(
          thuTu: chiSo + 1,
          httpStatus: status,
          tuChoiTruocSinh: status != null && status >= 400 && status < 500,
          tokenVao: usage?['vao'] as int?,
          tokenRa: usage?['ra'] as int?,
        ),
      );
      if (body['moHo'] == true) {
        moHo = true;
        throw const LoiTransportMoHoAPhay();
      }
      if (status != 200 || body['content'] is! String) {
        throw StateError('provider-loi:${body['loi']}');
      }
      return PhanHoiAiLuanSau(
        body['content'] as String,
        tokenVao: usage?['vao'] as int?,
        tokenRa: usage?['ra'] as int?,
      );
    };

    final tongKet = <String, Object?>{};
    for (final la in laVong2) {
      final bai = baiTheoLa[la.$1]!;
      final kq = await APhayAiService(chatFn: chatChoLa(la)).chay(bai);
      await _ghiBen(
        File('$thuMucKetQua/snapshot-${la.$1}.json'),
        const JsonEncoder.withIndent('  ')
            .convert(_snapshotLa(la.$1, la.$7, bai, kq)),
      );
      tongKet[la.$1] = {
        'maAiDat': kq.maAiDat.length,
        'soRequest': kq.soRequest,
        'tokenVaoSo': kq.tokenVaoSo,
        'tokenRaSo': kq.tokenRaSo,
        'maLoi': kq.maLoi,
      };
      // ignore: avoid_print
      print('LA_XONG ${la.$1} ${jsonEncode(tongKet[la.$1])}');
      if (dungVong ||
          moHo ||
          kq.maLoi.contains('transport-mo-ho') ||
          kq.maLoi.contains('provider-khong-usage') ||
          kq.maLoi.contains('vuot-so-token')) {
        await _ghiBen(
          File('$thuMucKetQua/tong-ket.json'),
          const JsonEncoder.withIndent('  ').convert({
            'dungSom': true,
            'lyDo': moHo
                ? 'transport-mo-ho'
                : dungVong
                ? 'dung-vong-truoc-gui'
                : kq.maLoi,
            'la': tongKet,
          }),
        );
        fail('dừng vòng tại ${la.$1}: trần/usage/transport fail-closed');
      }
    }
    await _ghiBen(
      File('$thuMucKetQua/tong-ket.json'),
      const JsonEncoder.withIndent('  ')
          .convert({'dungSom': false, 'la': tongKet}),
    );
  }, timeout: const Timeout(Duration(minutes: 30)));
}
