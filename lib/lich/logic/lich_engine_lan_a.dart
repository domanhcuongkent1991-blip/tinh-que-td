import '../lich.dart' as a;
import '../model/lich_ngay.dart';
import 'lich_engine_tam.dart';

/// Adapter nối engine làn A (`lib/lich/lich.dart`, API ở
/// `docs/nghien-cuu/lich-api-lan-a.md`) vào model hiển thị của giao
/// diện. Đây là điểm nối duy nhất: widget không import engine trực
/// tiếp, đổi engine chỉ sửa file này.
///
/// Lưu ý trùng tên có chủ đích: model giao diện [LichNgay]/[LichEngine]
/// (lib/lich/model/lich_ngay.dart) khác model engine `a.LichNgay`/
/// `a.LichEngine` — adapter dịch trường giữa hai bên.
class LichEngineLanA implements LichEngine {
  const LichEngineLanA();

  /// Ô đệm ngoài phạm vi 1900–2100 của engine (vd lưới tháng 12/2100
  /// đệm sang 1/2101) dùng engine tạm chỉ âm/dương, không sập màn.
  static const _tam = LichEngineTam();

  @override
  LichNgay ngay(DateTime duong) {
    final a.LichNgay n;
    try {
      n = a.LichEngine.ngay(duong);
    } on ArgumentError {
      return _tam.ngay(duong);
    }
    return LichNgay(
      duong: n.duong,
      amNgay: n.am.ngay,
      amThang: n.am.thang,
      amNam: n.am.nam,
      amNhuan: n.am.nhuan,
      canChiNgay: n.canChiNgay.ten,
      canChiThang: n.canChiThang.ten,
      canChiNam: n.canChiNam.ten,
      // Nạp âm engine chưa cấp — để trống, giao diện tự ẩn.
      tuTru: n.tuTruKhacVanNien
          ? 'năm ${n.canChiNamTuTru.ten} · tháng ${n.canChiThangTuTru.ten}'
          : null,
      hoangDao: n.hoangDao,
      thanNgay: n.than.ten,
      truc: n.truc.ten,
      mucDanhGia: switch (n.cham.muc) {
        a.MucChamNgay.tot => MucDanhGiaNgay.tot,
        a.MucChamNgay.binh => MucDanhGiaNgay.binh,
        a.MucChamNgay.xau => MucDanhGiaNgay.xau,
      },
      lyDoDanhGia: n.cham.lyDo,
      gioHoangDao: [
        for (final gio in n.gioHoangDao)
          GioHoangDao(
            chi: gio.canChi.tenChi,
            khungGio:
                '${gio.tuGio.toString().padLeft(2, '0')}:00–'
                '${gio.denGio.toString().padLeft(2, '0')}:00',
          ),
      ],
      nenLam: [n.truc.hop],
      nenTranh: [n.truc.kieng],
      huongHyThan: n.hyThan.ten,
      huongTaiThan: n.taiThan.ten,
      huongHacThan: n.hacThan?.ten ?? 'Lên trời (không kỵ hướng)',
      tuoiXung: [n.tenTuoiXung],
      tuoiHop: [n.tenTuoiLucHop, ...n.tenTuoiTamHop],
      tietKhiHienTai: n.tietKhi.tenHienHanh,
      tietKhiKeTiep: n.tietKhi.tenKeTiep,
      ngayGiaoTietKeTiep: n.tietKhi.giaoKeTiep,
      ngayKy: [for (final ky in n.ngayKy) ky.ten],
      le: [
        for (final le in n.le)
          LeNgay(ten: le.ten, laNgayNghi: le.loai == a.LoaiLe.nghiLe),
      ],
      saoTot: [
        if (n.coThienDuc) 'Thiên Đức',
        if (n.coThienDucHop) 'Thiên Đức hợp',
        if (n.coNguyetDuc) 'Nguyệt Đức',
        if (n.coNguyetDucHop) 'Nguyệt Đức hợp',
      ],
      soNgayDenTet: n.soNgayDenTet,
      ngayDuongTet: n.duong.add(Duration(days: n.soNgayDenTet)),
    );
  }

  @override
  List<LichNgay> luoiThang(int nam, int thang) =>
      _tam.luoiThang(nam, thang).map((o) => ngay(o.duong)).toList();

  @override
  DateTime? amSangDuong(int ngay, int thang, int nam, {bool nhuan = false}) =>
      a.LichEngine.amSangDuong(
        a.NgayAm(ngay: ngay, thang: thang, nam: nam, nhuan: nhuan),
      );
}
