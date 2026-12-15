# AI luận sâu mức A — hồ sơ bằng chứng thuật toán tháng (15/12/2026)

Làn 1 mức A, repo tại commit `fb5e00b`. Căn cứ thiết kế: bản chốt
`tong-hop-thiet-ke-2026-12-15.md` mục 2, 3, 5, 7 (thuật toán tháng
đóng băng mục 3, an toàn mục 6), mẫu/rubric
`mau-bai-rubric-2026-12-15.md`, bộ lá mẫu vàng
`bo-la-mau-vang-2013.md`. Phạm vi làn này: logic thuần + test phân
bố + 3 bài mẫu tay + chấm thử rubric. Không UI, không AI service,
không đổi version, không commit/build/push.

## Sản phẩm

- Logic thuần: `lib/tuvi/luan_sau/tuvi_luan_sau_thang.dart`
  - Hồ sơ sự kiện từng tháng: kích hoạt độc lập (lưu tứ hóa
    tại/xung cung tháng; sao lưu danh sách đóng băng
    Thái Tuế/Lộc Tồn/Kình/Đà/Mã/Tang/Hổ/Khốc/Hư tại cung tháng),
    trùng lớp (tiểu hạn/đại hạn/lưu niên), phía thuận/vướng có
    căn cứ, chính tinh tại cung, sao lưu tại cung, mã căn cứ
    `NGUYET_01..12`/`TRUNG_*`/`LH_*`/`SL_*`.
  - Lưu Thái Tuế không tính kích hoạt độc lập: nó luôn trùng cung
    lưu niên, đếm nữa là đếm hai lần một căn cứ (đúng bảng chạy
    tay mẫu giả định trong mau-bai-rubric: tháng Mười hai chỉ tính
    1 kích hoạt Lộc Tồn lưu). Tên sao vẫn nằm trong hồ sơ cho tầng
    Vì sao.
  - Phía thuận: Lưu Hóa Lộc/Khoa tại/xung, Lộc Tồn lưu tại,
    chính tinh miếu/vượng tại cung kèm trùng lớp. Phía vướng:
    Lưu Hóa Kỵ tại/xung, Kình/Đà/Tang/Hổ/Khốc/Hư lưu tại, chính
    tinh hãm tại cung kèm trùng lớp. Đắc/Bình và vô chính diệu
    không tự sinh phía; Hóa Quyền/Mã/Thái Tuế là kích hoạt trung
    tính. Tang/Hổ/Khốc/Hư không nêu tên trong câu lý do thẻ tháng
    (chỉ cụm "mặt đời sống nhạy cảm hơn thường lệ"), tên sao ở
    tầng Vì sao.
  - Xếp hạng từ điển khóa bộ số: (số kích hoạt; số kích hoạt tứ
    hóa; trùng tiểu hạn; trùng đại hạn; trùng lưu niên; cả hai
    phía; tháng sớm hơn), giảm dần, không khe hòa. Trần cứng 4
    tháng nổi bật; tháng nổi bật phải có ≥1 kích hoạt độc lập
    (trùng lớp đơn thuần không tự thành nổi bật); không tháng nào
    có kích hoạt + trùng lớp thì trần 2 và cờ `namItDiemNhan`
    ("năm ít điểm nhấn tháng").
  - Nhãn Thuận / Thuận nhưng vướng / Yên / Cần thận trọng theo
    hiện diện căn cứ (cả hai phía mà Hóa Kỵ lưu tại cung tháng
    thì Cần thận trọng), luôn kèm một câu lý do; tháng Yên có
    kích hoạt trung tính ghi rõ "có kích hoạt nhưng không phía
    thuận/vướng rõ". Hằng số câu an toàn mục 6 + dòng an toàn ngắn
    mục 3 nằm trong cùng file.
  - Năm âm nhuận: 13 thẻ, thẻ nhuận chung cung/nhãn/hạng với
    tháng chính đứng trước, đặt ngay sau tháng đó, không vào xếp
    hạng/trần/phân bố. Tháng nhuận của năm xem suy bằng kiểm khứ
    hồi vnlunar (2025 nhuận 6, 2026 không nhuận — có test).
  - Tháng đã qua: mốc hôm nay cấp vào (test cấp cố định), so theo
    thứ tự tháng âm gồm thẻ nhuận; năm quá khứ qua hết, năm tương
    lai chưa qua. Lớp viết dùng cờ `daQua` để viết thì nhìn lại.
  - Năm chuyển đại hạn: tuổi tại tháng đổi nhịp từ tháng sinh
    nhật âm; trùng đại hạn xét theo đại hạn của chính tháng đó.
  - Lá cũ thiếu `thangTieuVan` thì ném `StateError` rõ, không đoán
    cung tháng.
- Test: `test/tuvi/luan_sau/luan_sau_thang_test.dart` (23 test).
- Bài mẫu tay + chấm thử rubric: **đã chuyển khỏi repo code**
  ngày 15/12/2026 sang
  `~/workspace/your_files/ai-luan-sau/ai-luan-sau-muc-a-bai-mau-tay-2026-12-15.md`
  (kho mẫu nội bộ, không theo push lên GitHub công khai, không
  đưa nguyên văn vào prompt/provider — nên sửa 3 phản biện
  mức A 2016).

## Phân bố thật 12 lá mẫu vàng, năm xem 2026

Chạy `flutter test test/tuvi/luan_sau/luan_sau_thang_test.dart`
ngày 15/12/2026, mốc hôm nay cố định 15/12/2026. Nhãn viết tắt
T = Thuận, V = Thuận nhưng vướng, Y = Yên, ! = Cần thận trọng.
Chuỗi nhãn theo tháng 1→12.

| Lá | Nhóm | T | V | Y | ! | Nổi bật (tháng) | Theo quý | Chuỗi nhãn |
|---|---|---|---|---|---|---|---|---|
| CH1 | cát hung | 0 | 6 | 5 | 1 | 4 (1, 5, 7, 11) | 1/1/1/1 | VYY!VYVYVVVY |
| CH2 | cát hung | 5 | 1 | 1 | 5 | 4 (1, 4, 8, 12) | 1/1/1/1 | TVT!T!Y!T!T! |
| CH3 | cát hung | 4 | 3 | 3 | 2 | 4 (1, 2, 7, 8) | 2/0/2/0 | !TVTVY!TYTVY |
| CH4 | cát hung | 2 | 4 | 3 | 3 | 4 (1, 5, 7, 11) | 1/1/1/1 | VTY!!YVTVV!Y |
| CH5 | cát hung | 2 | 3 | 3 | 4 | 4 (6, 10, 11, 12) | 0/1/0/3 | V!Y!YVT!Y!TV |
| CH6 | cát hung | 3 | 2 | 3 | 4 | 4 (6, 10, 11, 12) | 0/1/0/3 | T!Y!YVT!Y!TV |
| K1 | khác | 1 | 5 | 4 | 2 | 4 (1, 4, 5, 10) | 1/2/0/1 | VYVVVTVY!!YY |
| K2 | khác | 4 | 1 | 2 | 5 | 4 (3, 8, 9, 12) | 1/0/2/1 | Y!T!T!Y!T!TV |
| K3 | khác | 2 | 3 | 3 | 4 | 4 (4, 6, 10, 12) | 0/2/0/2 | Y!!VTVY!!TYV |
| K4 | khác | 2 | 2 | 5 | 3 | 4 (3, 4, 6, 10) | 1/2/0/1 | Y!TVY!YYTVY! |
| K5 | khác | 2 | 3 | 5 | 2 | 4 (1, 2, 4, 8) | 2/1/1/0 | TVY!YYTVY!YV |
| K6 | khác | 1 | 4 | 4 | 3 | 4 (2, 4, 8, 10) | 1/1/1/1 | YVYV!!TVYV!Y |
| **Tổng 144 tháng** | | **28** | **37** | **41** | **38** | **48** | **11/13/9/15** | |

Số phụ đo cùng lần chạy:

- Tỉ lệ nhãn: Yên 41/144 (28,5%), Cần thận trọng 38 (26,4%),
  Thuận nhưng vướng 37 (25,7%), Thuận 28 (19,4%). Tháng có phía
  vướng (V + !) là 75/144 (52,1%).
- Cả 12 lá đều đúng 4 tháng nổi bật, không lá nào rơi vào nhánh
  "năm ít điểm nhấn tháng" (trần 2). Nhánh đó chỉ được phủ bằng
  phản ví dụ tổng hợp, chưa có lá thật nào kiểm chứng.
- 112/144 tháng có ≥1 kích hoạt độc lập; 30 tháng vừa kích hoạt
  vừa trùng lớp; cả 12 lá tháng hạng 5 đều có kích hoạt — trần 4
  cắt thật ở mọi lá, tháng hạng 5 viết thẻ ngắn nhắc kích hoạt
  theo thiết kế.
- Nhãn của 48 tháng nổi bật: V 25, ! 13, T 10, Y 0. Không có
  tháng Yên nổi bật nào trên bộ mẫu (9 tháng Yên có kích hoạt
  trung tính Quyền/Mã đều xếp dưới trần); câu lý do Yên-nổi-bật
  vì vậy chưa được kiểm trên lá thật, chỉ có đường code + test
  nhãn Yên có kích hoạt ở lá K5 tháng 5/11.
- Theo quý 11/13/9/15 so mức đều 12/12/12/12: quý 4 cao hơn 3,
  quý 3 thấp hơn 3. Khóa hòa "tháng sớm hơn" không cho thấy thiên
  lệch đầu năm (quý 1 = 11, dưới mức đều); lệch quý 4 chủ yếu do
  CH5/CH6 cùng 0/1/0/3. Mẫu 48 tháng quá nhỏ để kết luận thiên
  lệch hệ thống — ghi nhận để phản biện quyết có sửa khóa hay
  không, làn này không tự sửa thuật toán đóng băng.

Nhận xét cho phản biện (không tự đổi thiết kế):

1. Nhãn Cần thận trọng chiếm hơn 1/4 số tháng. Nguyên nhân cấu
   trúc: một sao vướng lưu đơn lẻ (kể cả Khốc/Hư) mà không phía
   thuận đi kèm đã đủ nhãn !. Đúng định nghĩa đóng băng, nhưng
   mật độ "!" trên dải nhịp cần kiểm người đọc thật trước khi
   khóa giao diện (nguy cơ gây lo, giật tít ngược ý mục 6).
2. Tháng nổi bật nghiêng mạnh về V (25/48): bài tháng dài sẽ chủ
   yếu là bài cân hai phía. Đây là hệ quả thật của dữ kiện năm
   2026 trên bộ mẫu, không phải lỗi xếp hạng; mẫu văn offline cần
   đủ biến thể mở bài cân hai phía để không lặp khuôn.
3. CH1 không có tháng Thuận nào (0/12) nhưng có 6 tháng V — nhãn
   tháng không tự lật kết luận năm; kiểm mâu thuẫn tháng–năm
   (hàm `canCauGiaiThichLopNho`) chỉ bắt tháng Thuận trong năm
   vướng và tháng ! trong năm thuận.

## Test đã chạy

`flutter test test/tuvi/luan_sau/luan_sau_thang_test.dart`:
**23/23 đạt** (12 lá phân bố + tổng chốt số + 10 phản ví dụ).
`dart analyze` file logic: không lỗi.

Phản ví dụ phủ: hòa điểm (1 tứ hóa + 1 sao lưu thắng 2 sao lưu;
hòa cuối tháng sớm thắng), trần 4 (hạng 5 có kích hoạt vẫn tháng
thường), không kích hoạt + trùng lớp (ít điểm nhấn, trần 2),
không kích hoạt nào (0 nổi bật, Yên hết), Kỵ tại/xung đổi nhãn
V/!, chính tinh miếu/hãm chỉ sinh phía khi trùng lớp và Đắc
không sinh phía, năm nhuận 2025 (13 thẻ chung cung tháng 6,
ngoài phân bố), tháng đã qua/năm quá khứ/tương lai, năm chuyển
đại hạn K2 (đổi nhịp từ tháng sinh nhật âm), câu giải thích lớp
nhỏ. Bất biến kiểm trên 12 lá: 12 thẻ, hạng hoán vị 1–12 khóa
giảm dần, nhãn khớp phía, câu lý do không rỗng và không lộ tên
Tang/Hổ/Khốc/Hư, Lưu Thái Tuế không là kích hoạt, phân bố cộng
khớp, chạy hai lần cùng kết quả. Tổng phân bố chốt cứng trong
test (28/37/41/38, 48 nổi bật, quý 11/13/9/15): đổi thuật toán
hay engine làm lệch số thì test đỏ và hồ sơ này phải cập nhật kèm
lý do.

## Giới hạn

- Chỉ thuật toán tháng + bằng chứng + mẫu tay. Chưa dàn ý nhận
  định `ND-…`, chưa validator, chưa offline/AI viết bài, chưa UI,
  chưa mẫu màn 360×640, chưa kiểm máy thật.
- 3 bài mẫu tay do agent tự viết từ dữ kiện engine (không nguyên
  văn kho mẫu/CC BY-NC), chưa biên tập viên/chuyên gia duyệt;
  chấm rubric là tự chấm theo neo mục 7 để sửa neo mơ hồ, không
  thay cổng chuyên gia/người đọc mù và không gỡ nhãn thử nghiệm.
- Phân bố chỉ trên 12 lá mẫu vàng năm 2026; năm xem khác sao lưu/
  lưu hóa đổi vị trí nên phân bố đổi. Nhánh ít điểm nhấn và tháng
  Yên nổi bật chưa xuất hiện trên lá thật.
- Lưu nguyệt Tân Biên cách 1 là quy ước phái đã chốt, dị bản khác
  cho cung tháng khác; nhịp đại hạn đổi từ tháng sinh nhật âm là
  quyết thiết kế mục 3, chưa chuyên gia xác nhận.
- Câu lý do là câu lắp từ căn cứ cho thẻ tháng/tầng Vì sao, chưa
  phải văn chương lớp 3; độ tự nhiên của nó chưa qua người đọc.
