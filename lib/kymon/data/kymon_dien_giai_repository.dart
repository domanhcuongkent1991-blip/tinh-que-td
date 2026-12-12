/// Diễn giải Kỳ Môn đợt 1 — loader theo mẫu `TuViDienGiaiLoader`
/// (cache Future, lỗi thì xóa cache để lần sau thử lại).
///
/// Asset `assets/data/kymon/dien_giai.json`: 40 mục TỰ VIẾT
/// (8 thần + 8 cửa + 9 tinh + 10 can kể cả Giáp ẩn + 5 thuật ngữ),
/// nhãn "tham khảo", mỗi mục có `nguon == 'tu-viet'`.
/// Asset `assets/data/kymon/cach_cuc.json`: chỉ 2 cách cục đợt 1
/// (Phục Ngâm, Phản Ngâm).
library;

import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logic/kymon_cach_cuc.dart';
import '../model/kymon_model.dart';
import '../model/kymon_ten.dart';

/// Một mục diễn giải tự viết.
class MucDienGiai {
  const MucDienGiai({
    required this.nguon,
    required this.tomTat,
    required this.doan,
  });

  /// Nguồn mục — đợt 1 luôn là 'tu-viet'.
  final String nguon;

  /// Tóm tắt 1 câu.
  final String tomTat;

  /// Các đoạn diễn giải.
  final List<String> doan;

  static MucDienGiai? fromJson(Object? v) {
    if (v is! Map) return null;
    final tomTat = v['tomTat'];
    if (tomTat is! String || tomTat.trim().isEmpty) return null;
    return MucDienGiai(
      nguon: v['nguon'] is String ? v['nguon'] as String : '',
      tomTat: tomTat,
      doan: [
        if (v['doan'] is List)
          for (final e in v['doan'] as List)
            if (e is String && e.trim().isNotEmpty) e,
      ],
    );
  }
}

/// Toàn bộ từ điển diễn giải Kỳ Môn (40 mục).
class KyMonDienGiai {
  const KyMonDienGiai({
    required this.than,
    required this.mon,
    required this.tinh,
    required this.can,
    required this.thuatToan,
    required this.nhan,
  });

  /// Key là tên enum Latin: vd `trucPhu`, `huu`, `thienTam`, `mau`.
  final Map<String, MucDienGiai> than;
  final Map<String, MucDienGiai> mon;
  final Map<String, MucDienGiai> tinh;
  final Map<String, MucDienGiai> can;
  final Map<String, MucDienGiai> thuatToan;

  /// Nhãn chung — 'tham khảo'.
  final String nhan;

  /// Tổng số mục (đợt 1 phải là 40).
  int get tongSoMuc =>
      than.length + mon.length + tinh.length + can.length + thuatToan.length;

  MucDienGiai? dienGiaiThan(BatThan t) => than[t.name];
  MucDienGiai? dienGiaiMon(BatMon m) => mon[batMonJsonTen(m)];
  MucDienGiai? dienGiaiTinh(CuuTinh t) => tinh[t.name];
  MucDienGiai? dienGiaiCan(ThienCan c) => can[c.name];
  MucDienGiai? dienGiaiThuatNgu(String khoa) => thuatToan[khoa];

  /// Khóa 5 mục thuật ngữ, đúng thứ tự hiển thị ở chi tiết cung.
  static const List<String> khoaThuatNgu = [
    'cuc',
    'nguyen',
    'trucPhu',
    'trucSu',
    'khongVong',
  ];

  /// Nhãn hiển thị của 5 mục thuật ngữ (khóa → tên tiếng Việt).
  static const Map<String, String> nhanThuatNgu = {
    'cuc': 'Cục',
    'nguyen': 'Nguyên',
    'trucPhu': 'Trực phù',
    'trucSu': 'Trực sử',
    'khongVong': 'Không vong',
  };

  /// Diễn giải các thành phần của một cung KÈM NHÃN hiển thị, theo
  /// thứ tự đọc bàn: bát thần → bát môn thiên → cửu tinh thiên
  /// (+ Thiên Cầm nếu cung nhận gửi) → thiên can → can địa bàn
  /// (+ can giữa gửi tới nếu khác hai can trên). Đây là đường
  /// hiển thị của trang chi tiết cung (nối 12/12/2026 — trước đó
  /// 40 mục diễn giải chưa hiện ở trang nào). Bỏ qua thành phần
  /// thiếu (trung cung không có thần/cửa/tinh); thiên can trùng
  /// can địa bàn thì gộp 1 mục, nhãn ghi cả hai vai.
  List<({String nhan, MucDienGiai muc})> mucChoCung(CungKyMon c) {
    final out = <({String nhan, MucDienGiai muc})>[];
    void them(String nhan, MucDienGiai? muc) {
      if (muc != null) out.add((nhan: nhan, muc: muc));
    }

    if (c.than != null) {
      them('Bát thần — ${tenVietThan(c.than!)}', dienGiaiThan(c.than!));
    }
    if (c.monThienBan != null) {
      them(
        'Bát môn — ${tenVietMon(c.monThienBan!)} Môn',
        dienGiaiMon(c.monThienBan!),
      );
    }
    if (c.tinhThienBan != null) {
      them(
        'Cửu tinh — ${tenVietTinh(c.tinhThienBan!)}',
        dienGiaiTinh(c.tinhThienBan!),
      );
    }
    // Thiên Cầm không đứng trực tiếp trên thiên/địa bàn — cung
    // nhận gửi (coThienCam) là nơi mục Thiên Cầm được hiển thị.
    if (c.coThienCam) {
      them(
        'Cửu tinh — Thiên Cầm (gửi tới cung này)',
        dienGiaiTinh(CuuTinh.thienCam),
      );
    }
    final canThien = c.canThienBan;
    final canDia = c.canDiaBan;
    if (canThien != null && canThien == canDia) {
      them(
        'Thiên can / can địa bàn — ${tenViet(canThien)}',
        dienGiaiCan(canThien),
      );
    } else {
      if (canThien != null) {
        them('Thiên can — ${tenViet(canThien)}', dienGiaiCan(canThien));
      }
      if (canDia != null) {
        them('Can địa bàn — ${tenViet(canDia)}', dienGiaiCan(canDia));
      }
    }
    final canGui = c.canGiuaGui;
    if (canGui != null && canGui != canThien && canGui != canDia) {
      them('Can giữa gửi tới — Cầm ${tenViet(canGui)}', dienGiaiCan(canGui));
    }
    return out;
  }

  /// Diễn giải các thành phần của một cung (không nhãn) — cùng
  /// thứ tự với [mucChoCung].
  List<MucDienGiai> docCho(CungKyMon c) => [
    for (final e in mucChoCung(c)) e.muc,
  ];

  /// 5 mục thuật ngữ + can Giáp ẩn kèm nhãn — phần tra cứu chung
  /// ở cuối chi tiết cung. Giáp không xuất hiện trực tiếp trên
  /// bàn nên đây là đường hiển thị duy nhất của mục Giáp; 5 thuật
  /// ngữ (cục/nguyên/trực phù/trực sử/không vong) là khái niệm
  /// của cả bàn, không thuộc riêng một cung.
  List<({String nhan, MucDienGiai muc})> mucThuatNguVaGiapAn() {
    final out = <({String nhan, MucDienGiai muc})>[];
    for (final khoa in khoaThuatNgu) {
      final m = dienGiaiThuatNgu(khoa);
      if (m != null) {
        out.add((nhan: 'Thuật ngữ — ${nhanThuatNgu[khoa]}', muc: m));
      }
    }
    final giap = dienGiaiCan(ThienCan.giap);
    if (giap != null) {
      out.add((nhan: 'Thiên can — Giáp (ẩn)', muc: giap));
    }
    return out;
  }

  static KyMonDienGiai fromJson(String raw) {
    final decoded = jsonDecode(raw);
    final data = decoded is Map<String, dynamic>
        ? decoded
        : const <String, dynamic>{};
    Map<String, MucDienGiai> muc(Object? v) {
      final out = <String, MucDienGiai>{};
      if (v is Map) {
        for (final e in v.entries) {
          final m = MucDienGiai.fromJson(e.value);
          if (m != null) out['${e.key}'] = m;
        }
      }
      return out;
    }

    return KyMonDienGiai(
      than: muc(data['than']),
      mon: muc(data['mon']),
      tinh: muc(data['tinh']),
      can: muc(data['can']),
      thuatToan: muc(data['thuatToan']),
      nhan: data['nhan'] is String ? data['nhan'] as String : '',
    );
  }
}

/// Nạp từ điển diễn giải — cache một lần cho cả phiên app.
///
/// Lỗi nạp thì xóa cache để lần gọi sau thử lại, và lỗi được ném ra
/// cho nơi gọi hiển thị thông báo (không nuốt im lặng).
/// [docAsset] chỉ để test đếm số lần đọc asset.
class KyMonDienGiaiRepository {
  KyMonDienGiaiRepository._();

  static Future<KyMonDienGiai>? _cache;

  static Future<KyMonDienGiai> load({Future<String> Function()? docAsset}) {
    return _cache ??= () async {
      try {
        final raw =
            await (docAsset ??
                () => rootBundle.loadString(
                  'assets/data/kymon/dien_giai.json',
                ))();
        final dg = KyMonDienGiai.fromJson(raw);
        // Asset thiếu mục không được nuốt im lặng (S5): đủ 40 mục
        // đợt 1 mới coi là nạp thành công; thiếu thì ném lỗi để UI
        // hiện nút Thử lại, cache bị xóa ở catch dưới.
        if (dg.tongSoMuc != 40) {
          throw StateError('Diễn giải Kỳ Môn thiếu mục: ${dg.tongSoMuc}/40');
        }
        return dg;
      } catch (_) {
        _cache = null;
        rethrow;
      }
    }();
  }

  /// Xóa cache — chỉ dùng trong test.
  static void xoaCacheChoTest() => _cache = null;
}

final kyMonDienGiaiProvider = FutureProvider<KyMonDienGiai>(
  (ref) => KyMonDienGiaiRepository.load(),
);

/// Một cách cục đợt 1 (Phục Ngâm / Phản Ngâm).
class CachCuc {
  const CachCuc({
    required this.nguon,
    required this.ten,
    required this.dieuKien,
    required this.loaiPhatHien,
    required this.tomTat,
    required this.doan,
  });

  final String nguon;
  final String ten;

  /// Điều kiện phát hiện, viết bằng chữ cho người đọc.
  final String dieuKien;

  /// Mã điều kiện máy đọc: 'canThienBangCanDia' (Phục Ngâm) |
  /// 'saoMonDoiCungGoc' (Phản Ngâm — sao/môn đến cung đối diện
  /// cung gốc, đổi 12/12/2026).
  final String loaiPhatHien;
  final String tomTat;
  final List<String> doan;

  static CachCuc? fromJson(Object? v) {
    if (v is! Map) return null;
    final ten = v['ten'];
    final loai = v['loaiPhatHien'];
    final tomTat = v['tomTat'];
    if (ten is! String ||
        loai is! String ||
        tomTat is! String ||
        tomTat.trim().isEmpty) {
      return null;
    }
    return CachCuc(
      nguon: v['nguon'] is String ? v['nguon'] as String : '',
      ten: ten,
      dieuKien: v['dieuKien'] is String ? v['dieuKien'] as String : '',
      loaiPhatHien: loai,
      tomTat: tomTat,
      doan: [
        if (v['doan'] is List)
          for (final e in v['doan'] as List)
            if (e is String && e.trim().isNotEmpty) e,
      ],
    );
  }
}

/// Nạp bảng cách cục đợt 1 (2 mục) + phát hiện từ bàn đã lập.
///
/// Phát hiện là hàm thuần trên bàn đã lập, không tính lại bàn
/// (logic ở [KyMonCachCucLogic]): Phục Ngâm = can thiên bàn bằng
/// can địa bàn cùng cung (từng cung); Phản Ngâm = sao và/hoặc
/// cửa thiên bàn đến cung đối diện cung gốc (toàn bàn, 3 mức:
/// chỉ sao / chỉ môn / cả sao lẫn môn — định nghĩa chuẩn, đổi
/// 12/12/2026 theo `docs/nghien-cuu/phan-ngam-tra-cuu.md`).
class KyMonCachCucRepository {
  KyMonCachCucRepository._();

  static Future<Map<String, CachCuc>>? _cache;

  static Future<Map<String, CachCuc>> load({
    Future<String> Function()? docAsset,
  }) {
    return _cache ??= () async {
      try {
        final raw =
            await (docAsset ??
                () =>
                    rootBundle.loadString('assets/data/kymon/cach_cuc.json'))();
        final decoded = jsonDecode(raw);
        final data = decoded is Map<String, dynamic>
            ? decoded
            : const <String, dynamic>{};
        final out = <String, CachCuc>{};
        final bang = data['cachCuc'];
        if (bang is Map) {
          for (final e in bang.entries) {
            final c = CachCuc.fromJson(e.value);
            if (c != null) out['${e.key}'] = c;
          }
        }
        // Thiếu Phục/Phản Ngâm thì mục Cách cục biến mất im lặng
        // (S5) — ném lỗi rõ thay vì trả bảng thiếu.
        if (!out.containsKey('phucNgan') || !out.containsKey('phanNgan')) {
          throw StateError('Bảng cách cục thiếu Phục Ngâm/Phản Ngâm');
        }
        return out;
      } catch (_) {
        _cache = null;
        rethrow;
      }
    }();
  }

  /// Xóa cache — chỉ dùng trong test.
  static void xoaCacheChoTest() => _cache = null;

  /// Phát hiện cách cục trong bàn: Phục Ngâm từng cung
  /// (soCung = cung đó, muc = null) + tối đa một mục Phản Ngâm
  /// toàn bàn (soCung = null, muc = 'chỉ sao' | 'chỉ môn' |
  /// 'cả sao lẫn môn' để UI hiển thị rõ mức).
  static List<({int? soCung, CachCuc cachCuc, String? muc})> phatHien(
    KyMonBan ban,
    Map<String, CachCuc> bang,
  ) {
    final out = <({int? soCung, CachCuc cachCuc, String? muc})>[];
    final phuc = bang['phucNgan'];
    if (phuc != null) {
      for (final so in KyMonCachCucLogic.cungPhucNgan(ban)) {
        out.add((soCung: so, cachCuc: phuc, muc: null));
      }
    }
    final phan = bang['phanNgan'];
    final muc = KyMonCachCucLogic.nhanMucPhanNgan(ban);
    if (phan != null && muc != null) {
      out.add((soCung: null, cachCuc: phan, muc: muc));
    }
    return out;
  }
}
