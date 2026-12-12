# API engine Lịch — làn A (12/12/2026)

Engine thuần Dart, không phụ thuộc giao diện. Đội giao diện import
một file duy nhất:

```dart
import 'package:tinhque/lich/lich.dart';
```

Nguồn dữ liệu/quy ước: `du-lieu-module-lich.md` (mục ghi trong code)
+ quyết bổ sung mục 13. File: `lib/lich/model/lich_model.dart`,
`lib/lich/data/lich_bang.dart`, `lib/lich/logic/lich_engine.dart`.
Test: `test/lich/lich_engine_test.dart` (27 test, ghim 12 vector
mục 12 tài liệu dữ liệu + biên 1900/2100/nhuận).

## Quy ước chung

- Chỉ số: can Giáp=0…Quý=9, chi Tý=0…Hợi=11. Tuần bắt đầu thứ Hai
  (`LichNgay.thu`: thứ Hai=1…Chủ nhật=7, đúng `DateTime.weekday`).
- Phạm vi năm dương **1900–2100**. `ngay()`/`thang()` ngoài phạm vi
  ném `ArgumentError` — giao diện chặn chọn năm trước.
- Lịch đổi ngày **0:00** (không theo setting Tý 23:00 của Kỳ Môn).
  Giờ Tý 23–1 trong danh sách giờ hoàng đạo thuộc ngày đang xem.
- Hoàng/hắc đạo theo **tháng âm**; trực, Nguyệt Phá, Thiên/Nguyệt
  Đức theo **tháng tiết khí** (sách cổ) — quanh giao tiết có thể lệch
  vài ngày so với lịch chỉ tính tháng âm, ghi quy ước trong app.
- Ngày giao tiết thuộc tiết/tháng tiết mới (theo ngày, không theo giờ).
- Ngày kỵ theo số ngày âm áp **cả tháng nhuận**; lễ âm chỉ **tháng
  chính**. Không tự suy ngày nghỉ bù/liền kề (ghi chú trong `LeNgay`).
- Âm lịch UTC+7 (`vnlunar`, Hồ Ngọc Đức); trước 1968 là tính ngược
  UTC+7, không phải lịch chính thức đương thời — ghi chú trong app.
- Tài thần là bảng dân gian (nhãn "theo bảng dân gian phổ biến");
  Hạc thần bảng lichvansu/Ngọc Hạp; Thiên Đức tháng Mão xét chi Thân.

## Hàm chính — `LichEngine`

| Hàm | Trả về | Ghi chú |
|---|---|---|
| `ngay(DateTime duong)` | `LichNgay` | Model đầy đủ 1 ngày; chỉ lấy phần ngày |
| `thang(int nam, int thang)` | `List<LichNgay>` | Đủ ngày tháng dương; đệm ô trống theo `first.thu` |
| `duongSangAm(DateTime)` | `NgayAm` | |
| `amSangDuong(NgayAm)` | `DateTime?` | `null` nếu ngày âm không tồn tại (30 của tháng 29, nhuận không có); không chặn 1900–2100 |
| `soNgayThangAm(nam, thang, {nhuan})` | `int?` 29/30 | `null` nếu tháng không tồn tại |
| `thangNhuanCuaNam(nam)` | `int?` | Số tháng nhuận, `null` nếu không nhuận |
| `dieuChinhNgayGio(ngayGio, soNgayThang)` | `int` | Thuần: giỗ 30 gặp tháng 29 → 29 |
| `ngayGioTrongNam({ngayAm, thangAm, namAm, nhuan=false})` | `DateTime?` | Đã áp 30→29; `nhuan` mà năm không nhuận tháng đó → tháng chính |
| `chiGioCuaGio(int gio)` | `int` chi | Giờ đồng hồ → chi giờ |
| `canChiGio(canNgay, chiGio)` | `CanChi` | Ngũ Thử Độn |

Hiệu năng: bảng giao tiết cache theo năm; `thang()` ấm ~60ms.

## `LichNgay` — trường chính

- `duong` (DateTime, giờ 0:00), `thu`, `am` (`NgayAm`: ngay/thang/nam/
  nhuan, `ten` "3/11/2026", `tenNgan` "3/11 nhuận"), `laMungMot`, `laRam`.
- Can chi vạn niên (chính): `canChiNam`, `canChiThang`, `canChiNgay`
  (`CanChi`: can/chi/chiSo60/ten "Kỷ Mùi"). Tứ trụ (phụ):
  `canChiNamTuTru`, `canChiThangTuTru`, `tuTruKhacVanNien` — hiện dòng
  phụ chỉ khi `tuTruKhacVanNien`.
- `than` (`Than12`: ten/hoangDao/tenKhac — Kim Đường/Bảo Quang,
  Huyền Vũ/Nguyên Vũ, Câu Trận/Câu Trần), `hoangDao`.
- `truc` (enum `Truc`: ten/nghia/hop/kieng — diễn giải rút gọn, kèm
  nhãn "tham khảo"), `chiThangTiet`.
- `gioHoangDao`: 6 `GioHoangDao` (canChi/tuGio/denGio/khungGio/than),
  thứ tự chi Tý→Hợi; giờ Tý `tuGio=23, denGio=1`.
- Hướng: `hyThan` (`Huong`) + `gioHyThan` (chi giờ), `taiThan`,
  `hacThan` (`Huong?` — `null` = lên trời, không kỵ hướng).
- Tuổi: `chiTuoiXung`/`tenTuoiXung`, `chiTuoiLucHop`/`tenTuoiLucHop`,
  `chiTuoiTamHop`/`tenTuoiTamHop`.
- `ngayKy`: `List<NgayKy>` (loai/ten/moTa/nang). Kỵ nặng = Nguyệt
  Phá, Dương Công; nhẹ = Tam Nương, Nguyệt Kỵ.
- `coThienDuc`, `coThienDucHop`, `coNguyetDuc`, `coNguyetDucHop`.
- `le`: `List<LeNgay>` (ten/loai `nghiLe|truyenThong`/ghiChu).
- `tietKhi` (`TietKhiNgay`: hienHanh/tenHienHanh/giaoHienHanh/
  laNgayGiaoTiet/keTiep/tenKeTiep/giaoKeTiep; enum `TietKhi` dùng
  chung với Kỳ Môn, đã export qua barrel).
- `soNgayDenTet` (0 = hôm nay mùng 1 Tết). Đếm ngược tiết khí suy từ
  `tietKhi.giaoKeTiep`.
- `cham` (`ChamNgay`: muc + lyDo).

## Chấm ngày 3 mức — quy tắc minh bạch

- **Tốt** (`MucChamNgay.tot`): hoàng đạo và không vướng kỵ nào.
- **Xấu, nên kỵ** (`xau`): hắc đạo, hoặc vướng kỵ nặng
  (Nguyệt Phá/Dương Công kỵ nhật).
- **Bình thường** (`binh`): còn lại — hoàng đạo nhưng vướng kỵ dân
  gian nhẹ (Tam Nương/Nguyệt Kỵ).

`cham.lyDo` liệt kê từng yếu tố (thần hoàng/hắc, Thiên/Nguyệt Đức,
từng dấu kỵ kèm mô tả). Giao diện kèm dòng "tham khảo", không điểm
số. Lưu ý diễn giải quy tắc: "hoàng đạo + không kỵ nặng = Tốt" theo
nghĩa đen làm mức Bình không bao giờ xảy ra (hoàng/hắc là nhị phân),
nên kỵ nhẹ đẩy Tốt xuống Bình — cần điều phối xác nhận cách đọc này.

## Ví dụ

```dart
final homNay = LichEngine.ngay(DateTime.now());
homNay.am.ten;              // "4/11/2026"
homNay.canChiNgay.ten;      // "Canh Thân"
homNay.than.ten;            // "Thanh Long" (hoàng đạo)
homNay.truc.ten;            // "Thành"
homNay.cham.muc.nhan;       // "Tốt"
homNay.cham.lyDo;           // ["Hoàng đạo (Thanh Long)", ...]
homNay.soNgayDenTet;        // 56
final thang12 = LichEngine.thang(2026, 12); // 31 LichNgay
```

## Chưa làm (đợt sau / ngoài làn A)

Xem ngày theo việc, lọc theo tuổi người dùng, ngày kỷ niệm dương
lịch (08/03, 20/10…), dữ liệu nghỉ bù từng năm, nhắc giỗ/lưu trữ.
