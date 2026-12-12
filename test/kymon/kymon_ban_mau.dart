/// Bàn mẫu dùng chung cho test làn C — dựng tay theo B1 (spec §8,
/// 05/12/2026 18:18, Âm độn 5 cục, Tiểu Tuyết) ở các trường đọc được;
/// các cung chưa đọc đủ từ ảnh thì điền giá trị hợp lệ, KHÔNG tự nhận
/// là vector vàng (vector vàng thuộc làn B + fixture).
library;

import 'package:tinhque/kymon/model/kymon_model.dart';

CungKyMon cungMau({
  required int soCung,
  BatThan? than,
  BatMon? monThienBan,
  ThienCan? canThienBan,
  CuuTinh? tinhThienBan,
  bool coThienCam = false,
  ThienCan? canDiaBan,
  CuuTinh? tinhDiaBan,
  BatMon? monDiaBan,
  ThienCan? canGiuaGui,
}) => CungKyMon(
  soCung: soCung,
  than: than,
  monThienBan: monThienBan,
  canThienBan: canThienBan,
  tinhThienBan: tinhThienBan,
  coThienCam: coThienCam,
  canDiaBan: canDiaBan,
  tinhDiaBan: tinhDiaBan,
  monDiaBan: monDiaBan,
  canGiuaGui: canGiuaGui,
);

/// Bàn mẫu: Âm 5, Tiểu Tuyết, Thượng nguyên, bát tự B1.
/// Cung 2 giữ đúng B1 (Trực Phù / Cảnh / Quý / Thiên Anh / Tân /
/// Thiên Nhuế / Tử); cung 7 có Cầm Mậu gửi như B1.
KyMonBan banMau({KyMonInput? input}) {
  final inp =
      input ??
      KyMonInput(
        thoiDiem: DateTime(2026, 12, 5, 18, 18, 9),
        nhomViec: 'Công việc',
        moTaViec: 'Có nên nhận việc mới không?',
      );
  return KyMonBan(
    input: inp,
    truNam: const Tru(can: ThienCan.binh, chi: 6),
    truThang: const Tru(can: ThienCan.ky, chi: 11),
    truNgay: const Tru(can: ThienCan.quy, chi: 1),
    truGio: const Tru(can: ThienCan.tan, chi: 9),
    khongVong: const [
      [2, 3],
      [4, 5],
      [2, 3],
      [0, 1],
    ],
    tiet: TietKhi.tieuTuyet,
    gioGiaoTiet: DateTime(2026, 11, 22, 14, 22, 41),
    amDan: true,
    nguyen: Nguyen.thuong,
    cuc: 5,
    truc: ThienCan.quy,
    cungTrucPhu: 9,
    cungGio: 2,
    cungTrucSu: 2,
    trucPhuTinh: null,
    trucSuMon: BatMon.canh,
    trucSuGui: false,
    canGiua: ThienCan.mau,
    cung: [
      cungMau(
        soCung: 1,
        than: BatThan.huyenVu,
        monThienBan: BatMon.khai,
        canThienBan: ThienCan.at,
        tinhThienBan: CuuTinh.thienTam,
        canDiaBan: ThienCan.nham,
        tinhDiaBan: CuuTinh.thienBong,
        monDiaBan: BatMon.huu,
      ),
      cungMau(
        soCung: 2,
        than: BatThan.trucPhu,
        monThienBan: BatMon.canh,
        canThienBan: ThienCan.quy,
        tinhThienBan: CuuTinh.thienAnh,
        canDiaBan: ThienCan.tan,
        tinhDiaBan: CuuTinh.thienNhue,
        monDiaBan: BatMon.tu,
      ),
      cungMau(
        soCung: 3,
        than: BatThan.lucHop,
        monThienBan: BatMon.sinh,
        canThienBan: ThienCan.dinh,
        tinhThienBan: CuuTinh.thienNham,
        canDiaBan: ThienCan.canh,
        tinhDiaBan: CuuTinh.thienXung,
        monDiaBan: BatMon.thuong,
      ),
      cungMau(
        soCung: 4,
        than: BatThan.thaiAm,
        monThienBan: BatMon.thuong,
        canThienBan: ThienCan.canh,
        tinhThienBan: CuuTinh.thienXung,
        canDiaBan: ThienCan.ky,
        tinhDiaBan: CuuTinh.thienPhu,
        monDiaBan: BatMon.doMon,
      ),
      cungMau(
        soCung: 5,
        canDiaBan: ThienCan.mau,
      ),
      cungMau(
        soCung: 6,
        than: BatThan.cuuDia,
        monThienBan: BatMon.kinh,
        canThienBan: ThienCan.binh,
        tinhThienBan: CuuTinh.thienTru,
        canDiaBan: ThienCan.at,
        tinhDiaBan: CuuTinh.thienTam,
        monDiaBan: BatMon.khai,
      ),
      cungMau(
        soCung: 7,
        than: BatThan.cuuThien,
        monThienBan: BatMon.tu,
        canThienBan: ThienCan.tan,
        tinhThienBan: CuuTinh.thienNhue,
        canDiaBan: ThienCan.binh,
        tinhDiaBan: CuuTinh.thienTru,
        monDiaBan: BatMon.kinh,
        coThienCam: true,
        canGiuaGui: ThienCan.mau,
      ),
      cungMau(
        soCung: 8,
        than: BatThan.bachHo,
        monThienBan: BatMon.doMon,
        canThienBan: ThienCan.mau,
        tinhThienBan: CuuTinh.thienTam,
        canDiaBan: ThienCan.dinh,
        tinhDiaBan: CuuTinh.thienNham,
        monDiaBan: BatMon.sinh,
      ),
      cungMau(
        soCung: 9,
        than: BatThan.dangXa,
        monThienBan: BatMon.doMon,
        canThienBan: ThienCan.ky,
        tinhThienBan: CuuTinh.thienPhu,
        canDiaBan: ThienCan.quy,
        tinhDiaBan: CuuTinh.thienAnh,
        monDiaBan: BatMon.canh,
      ),
    ],
  );
}
