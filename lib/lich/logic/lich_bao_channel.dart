/// Bọc kênh native nhắc việc/widget module Lịch.
///
/// Hợp đồng với làn native (Android): MethodChannel
/// `com.tinhque.tinhque/lich_bao` với các phương thức:
/// - `datLichBao {moc: [{id, tieuDe, noiDung, thoiGianMs, ngayMo}]}`
///   → bool (đặt lại toàn bộ mốc báo).
/// - `xinQuyenThongBao` → bool; `moCaiDatPin` → bool;
///   `moCaiDatThongBao` → bool.
/// - `ghiAnhChupWidget {json: String}` → bool.
/// - `layNgayMoApp` → String? `yyyy-MM-dd` (tiêu thụ một lần: ngày
///   cần mở khi app khởi động từ thông báo/widget).
///
/// Mọi lỗi kênh (thiếu plugin trên web/test, PlatformException phía
/// native) đều nuốt êm thành false/null — không bao giờ làm sập app.
library;

import 'package:flutter/services.dart';

import '../data/lich_bao_store.dart';
import '../model/lich_bao_model.dart';
import 'lich_bao_logic.dart';

class LichBaoChannel {
  const LichBaoChannel([this._kenh = const MethodChannel(tenKenh)]);

  static const tenKenh = 'com.tinhque.tinhque/lich_bao';

  final MethodChannel _kenh;

  Future<bool> _goiBool(String phuongThuc, [Object? thamSo]) async {
    try {
      final ketQua = await _kenh.invokeMethod<bool>(phuongThuc, thamSo);
      return ketQua ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Đặt lại toàn bộ mốc báo xuống native.
  Future<bool> datLichBao(List<MocBao> moc) => _goiBool('datLichBao', {
    'moc': [for (final m in moc) m.toChannelMap()],
  });

  Future<bool> xinQuyenThongBao() => _goiBool('xinQuyenThongBao');

  /// Mở màn cài đặt pin của ứng dụng (hướng dẫn chống báo trễ).
  Future<bool> moCaiDatPin() => _goiBool('moCaiDatPin');

  /// Mở màn cài đặt thông báo của ứng dụng.
  Future<bool> moCaiDatThongBao() => _goiBool('moCaiDatThongBao');

  Future<bool> ghiAnhChupWidget(String json) =>
      _goiBool('ghiAnhChupWidget', {'json': json});

  /// Ngày cần mở chi tiết khi khởi động từ thông báo/widget
  /// (`yyyy-MM-dd`), tiêu thụ một lần phía native. null nếu không có.
  Future<String?> layNgayMoApp() async {
    try {
      return await _kenh.invokeMethod<String>('layNgayMoApp');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}

/// Đồng bộ toàn bộ: đọc store → tính mốc (cắt trần 400 gần nhất) →
/// đặt xuống native → ghi ảnh chụp widget ±30 ngày. Trả true khi cả
/// hai bước thành công; false thì nơi gọi (UI) phải báo người dùng
/// lịch báo chưa đặt được. Không bao giờ ném lỗi (gọi lúc khởi động
/// app, sau mỗi thay đổi). [baoBuChoSuKienId]/[baoBuTuDong] chỉ
/// truyền ở lần người dùng vừa tạo/bật nhắc (xem tinhMocBao).
/// Mốc báo bù vừa đặt ở lần lưu gần nhất, kèm thời điểm tạo. Đồng bộ
/// thường ngay sau đó (vd resume khi hộp xin quyền đóng) đặt lại toàn
/// bộ alarm mà không tính bù — không giữ lại thì mốc bù bị hủy oan
/// trước khi kịp báo. Mốc bù hết hạn (đã tới giờ báo) tự rơi.
final List<({MocBao moc, DateTime taoLuc})> _mocBaoBuGanDay = [];

Future<bool> dongBoLichBaoVaWidget({
  LichBaoStore? store,
  LichBaoChannel? channel,
  DateTime? bayGio,
  Set<String> baoBuChoSuKienId = const {},
  bool baoBuTuDong = false,
}) async {
  try {
    final duLieu = await (store ?? LichBaoStore()).doc();
    final luc = bayGio ?? DateTime.now();
    final kenh = channel ?? const LichBaoChannel();
    var moc = tinhMocBao(
      suKien: duLieu.suKien,
      cauHinh: duLieu.cauHinh,
      bayGio: luc,
      baoBuChoSuKienId: baoBuChoSuKienId,
      baoBuTuDong: baoBuTuDong,
    );
    final buMoi = [
      for (final m in moc)
        if (m.baoBu) m,
    ];
    if (buMoi.isNotEmpty) {
      _mocBaoBuGanDay
        ..removeWhere((e) => buMoi.any((m) => m.id == e.moc.id))
        ..addAll([for (final m in buMoi) (moc: m, taoLuc: luc)]);
    }
    _mocBaoBuGanDay.removeWhere((e) {
      if (!e.moc.thoiGian.isAfter(luc) || luc.isBefore(e.taoLuc)) {
        return true;
      }
      // Sự kiện bị xóa/tắt (hoặc nhắc tự động bị tắt) ngay sau khi tạo
      // thì mốc bù của nó cũng phải mất theo.
      final nguon = e.moc.nguon;
      if (nguon.startsWith('sk|')) {
        final id = nguon.split('|')[1];
        return !duLieu.suKien.any((sk) => sk.id == id && sk.bat);
      }
      if (nguon.startsWith('ram|')) return !duLieu.cauHinh.baoRam;
      if (nguon.startsWith('mungmot|')) return !duLieu.cauHinh.baoMungMot;
      if (nguon.startsWith('tiet|')) return !duLieu.cauHinh.baoTietKhi;
      return false;
    });
    final buConHan = [
      for (final e in _mocBaoBuGanDay)
        if (!moc.any((m) => m.id == e.moc.id)) e.moc,
    ];
    if (buConHan.isNotEmpty) {
      moc = [...moc, ...buConHan]
        ..sort((a, b) => a.thoiGian.compareTo(b.thoiGian));
      if (moc.length > tranMocBao) moc = moc.take(tranMocBao).toList();
    }
    final datOk = await kenh.datLichBao(moc);
    final anhOk = await kenh.ghiAnhChupWidget(
      anhChupWidgetJson(suKien: duLieu.suKien, bayGio: luc),
    );
    return datOk && anhOk;
  } catch (_) {
    // Đồng bộ hỏng không được chặn mở app / thao tác của người dùng.
    return false;
  }
}
