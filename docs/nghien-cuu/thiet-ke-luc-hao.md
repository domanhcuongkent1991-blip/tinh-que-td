# Thiết kế lớp Lục Hào cho module Kinh Dịch (chỉ thiết kế, chưa code)

> Ngày viết: 12/12/2026. Phạm vi: nghiên cứu + thiết kế, **không sửa code**.
> Vector đối chiếu chuẩn: kết quả web tuvivietnam.vn 07:15 ngày 12/12/2026 trong
> `ket-qua-web-2026-12-12.md` §1 (quẻ Thủy Hỏa Ký Tế, hào 3 động, ngày Canh Thân,
> tháng Canh Tí). Mọi quy tắc dưới đây đã được thử tay trên vector này; chỗ nào
> không khớp web thì ghi rõ là điểm lệch, không tự sửa cho khớp.
>
> Nhãn bằng chứng: **[BẰNG CHỨNG]** = cổ tịch + nhiều nguồn độc lập khớp nhau và/hoặc
> khớp vector web; **[NHẬN ĐỊNH]** = đề xuất thiết kế của lượt này;
> **[GIỚI HẠN]** = chưa rõ/tranh cãi giữa trường phái, app phải ghi quy ước đã chọn.
> Luận cát hung là quy ước của môn phái, không phải sự kiện kiểm chứng khoa học.

## 1. Lục Hào là gì, khác Mai Hoa hiện tại ở đâu [BẰNG CHỨNG]

- Lục Hào (nạp giáp, Bốc Phệ, Hỏa Châu Lâm, Văn Vương quái) gắn cho **mỗi hào một
  can chi + ngũ hành** (nạp giáp), an **lục thân, lục thú, Thế–Ứng**, rồi xét vượng suy
  theo **nguyệt kiến** (chi tháng tiết) và **nhật thần** (can chi ngày gieo), chọn
  **dụng thần** theo việc hỏi để luận. Nền móng gắn với Kinh Phòng đời Hán; hệ thống
  hóa trong *Tăng San Bốc Dịch*, *Bốc Phệ Chính Tông*, *Hỏa Châu Lâm*.
- Khác Mai Hoa (app hiện tại): Mai Hoa lập quẻ từ thời gian/số, luận Thể–Dụng, quẻ
  hỗ/biến và lời quẻ/hào. Lục Hào luận chủ yếu qua sinh khắc can chi từng hào và dụng
  thần, ít dựa lời hào. Hai lớp **dùng chung một quẻ** được: cùng quẻ chủ/biến/hào động,
  khác cách đọc. Đây là căn cứ thiết kế "bảng Lục Hào cạnh quẻ Mai Hoa" ở đợt 1.
- Cách lập quẻ gốc của Lục Hào là gieo 3 đồng xu 6 lần (mỗi hào 6/7/8/9: lão âm động,
  thiếu dương, thiếu âm, lão dương động), có thể có **0–6 hào động**. App hiện tại chỉ
  có đúng **1 hào động** (`KetQuaGieo.haoDong` int 1–6, chế độ `maiHoa`/`soNgauNhien`).
  Vì vậy chia đợt: đợt 1 phủ bảng Lục Hào lên quẻ Mai Hoa hiện tại (1 hào động);
  đợt 2 mới thêm chế độ gieo xu Lục Hào riêng (nhiều hào động) — xem §8.

## 2. Quy tắc an quẻ (dữ liệu + công thức)

### 2.1 Nạp giáp — can chi từng hào [BẰNG CHỨNG, chắc chắn cao]

Chỉ cần bảng 8 quái; quẻ kép lấy nội quái cho hào 1–3, ngoại quái cho hào 4–6:

| Quái | Nội (hào 1→3) | Ngoại (hào 4→6) |
|---|---|---|
| Càn ☰ | Giáp Tý, Giáp Dần, Giáp Thìn | Nhâm Ngọ, Nhâm Thân, Nhâm Tuất |
| Khảm ☵ | Mậu Dần, Mậu Thìn, Mậu Ngọ | Mậu Thân, Mậu Tuất, Mậu Tý |
| Cấn ☶ | Bính Thìn, Bính Ngọ, Bính Thân | Bính Tuất, Bính Tý, Bính Dần |
| Chấn ☳ | Canh Tý, Canh Dần, Canh Thìn | Canh Ngọ, Canh Thân, Canh Tuất |
| Tốn ☴ | Tân Sửu, Tân Hợi, Tân Dậu | Tân Mùi, Tân Tỵ, Tân Mão |
| Ly ☲ | Kỷ Mão, Kỷ Sửu, Kỷ Hợi | Kỷ Dậu, Kỷ Mùi, Kỷ Tỵ |
| Khôn ☷ | Ất Mùi, Ất Tỵ, Ất Mão | Quý Sửu, Quý Hợi, Quý Dậu |
| Đoài ☱ | Đinh Tỵ, Đinh Mão, Đinh Sửu | Đinh Hợi, Đinh Dậu, Đinh Mùi |

Khẩu quyết can: "Càn nội Giáp ngoại Nhâm, Khôn nội Ất ngoại Quý, tam nam (Cấn Khảm
Chấn) Bính Mậu Canh, tam nữ (Đoài Ly Tốn) Đinh Kỷ Tân". Quái dương chi đi thuận cách
một chi, quái âm đi nghịch cách một chi. Hành của chi: Tý/Hợi Thủy, Dần/Mão Mộc,
Tỵ/Ngọ Hỏa, Thân/Dậu Kim, Thìn/Tuất/Sửu/Mùi Thổ.
**Khớp vector web:** Ký Tế nội Ly → Kỷ Mão, Kỷ Sửu, Kỷ Hợi; ngoại Khảm → Mậu Thân,
Mậu Tuất, Mậu Tý — trùng cả 6 hào với bảng web.

### 2.2 Bát cung, Thế–Ứng [BẰNG CHỨNG, chắc chắn cao]

64 quẻ chia 8 cung theo 8 quẻ thuần; mỗi cung 8 quẻ theo thứ tự bát thuần → nhất thế
→ nhị thế → tam thế → tứ thế → ngũ thế → du hồn → quy hồn, sinh bằng cách lần lượt
đổi hào 1, 2, 3, 4, 5 của quẻ thuần, rồi du hồn đổi ngược hào 4, quy hồn đổi ngược
hào 1–3. Hành cung = hành quái thuần (Càn/Đoài Kim, Chấn/Tốn Mộc, Khảm Thủy, Ly Hỏa,
Cấn/Khôn Thổ). Hào Thế theo bậc: bát thuần 6, nhất–ngũ thế 1–5, du hồn 4, quy hồn 3;
Ứng cách Thế 3 vị (Thế 1↔Ứng 4, 2↔5, 3↔6, 4↔1, 5↔2, 6↔3).
**Khớp vector web:** Ký Tế thuộc cung Khảm (Thủy), bậc tam thế → Thế hào 3, Ứng hào 6.
Quẻ biến Thủy Lôi Truân thuộc cung Khảm bậc nhị thế → web ghi Thế hào 2, Ứng hào 5,
tức web an Thế–Ứng cho cả quẻ biến theo cung của quẻ biến (điểm cần chủ nhân chốt
có hiển thị hay không, §9).
[NHẬN ĐỊNH] Engine **tự sinh** bát cung bằng thuật toán đổi hào trên, không chép bảng
64 quẻ tay; test khẳng định sinh đủ 64 quẻ không trùng và Thế–Ứng đúng 64/64.

### 2.3 Lục thân [BẰNG CHỨNG, chắc chắn cao]

Theo quan hệ hành hào với hành cung quẻ chủ: sinh cung = Phụ Mẫu, cùng hành =
Huynh Đệ, cung sinh = Tử Tôn, cung khắc = Thê Tài, khắc cung = Quan Quỷ.
Lục thân của **quẻ biến vẫn an theo hành cung quẻ chủ**, không theo cung quẻ biến.
**Khớp vector web:** cung Khảm Thủy — Tý/Hợi Thủy Huynh Đệ, Tuất/Sửu Thổ Quan Quỷ,
Thân Kim Phụ Mẫu, Mão Mộc Tử Tôn; hào biến Canh Thìn (Thổ) Quan Quỷ. Trùng cả hai bảng.

### 2.4 Lục thú (lục thần) [BẰNG CHỨNG, chắc chắn cao]

An theo **can ngày gieo**, hào 1 khởi rồi đi lên theo vòng Thanh Long → Chu Tước →
Câu Trần → Đằng Xà → Bạch Hổ → Huyền Vũ: Giáp/Ất khởi Thanh Long, Bính/Đinh Chu Tước,
Mậu Câu Trần, Kỷ Đằng Xà, Canh/Tân Bạch Hổ, Nhâm/Quý Huyền Vũ.
**Khớp vector web:** ngày Canh Thân → hào 1 Bạch Hổ, 2 Huyền Vũ, 3 Thanh Long,
4 Chu Tước, 5 Câu Trần, 6 Đằng Xà. Trùng cả 6 hào.
Ý nghĩa sắc thái (Thanh Long vui/quý nhân, Chu Tước lời nói/văn thư, Câu Trần đất đai/
chậm nặng, Đằng Xà mơ hồ/lo nghĩ, Bạch Hổ mạnh bạo/thương tổn, Huyền Vũ ẩn khuất/
mất mát) là lớp diễn giải phụ, tự viết, không quyết cát hung một mình.

### 2.5 Nguyệt kiến, nhật thần, vượng suy [BẰNG CHỨNG quy tắc chung; chi tiết trường phái khác nhau]

- **Nguyệt kiến** = chi tháng theo **tiết khí** (tháng Dần từ Lập Xuân, Mão từ Kinh
  Trập…), không theo mùng 1 âm lịch. **Nhật thần** = can chi ngày gieo. Năm đổi tại
  Lập Xuân. Đây là cùng chuẩn tứ trụ app đã dùng ở Kỳ Môn (`KyMonCanChi` +
  `ephemeris_lite` tiết khí) — tái dùng, không viết lịch thứ hai.
- Vượng suy theo tháng: cùng hành tháng = vượng, được tháng sinh = tướng, sinh tháng
  = hưu, khắc tháng = tù, bị tháng khắc = tử. Chi hào xung chi tháng = **nguyệt phá**.
- Ngày sinh/khắc/hợp/xung hào tương tự; hào tĩnh bị ngày xung: đang vượng/tướng thì
  **ám động**, đang suy thì **nhật phá**. Quyền ngày ngang tháng trong nhiều sách.
- **Khớp vector web:** tháng Canh Tí (Thủy), ngày Canh Thân (Kim) — đúng tứ trụ
  tiết khí 12/12/2026 07:15. Web không ghi bậc vượng suy từng hào nên phần này
  chưa có vector đối chiếu trực tiếp; khi code phải đối chiếu web cùng thời điểm
  theo cổng quy trình Tinh Quẻ trước bàn giao.

### 2.6 Không vong (tuần không) [BẰNG CHỨNG, chắc chắn cao]

Theo tuần giáp của ngày gieo: 10 ngày một tuần, 2 chi không có can đi kèm là không
vong (Giáp Tý tuần → Tuất Hợi; Giáp Tuất → Thân Dậu; Giáp Thân → Ngọ Mùi; Giáp Ngọ →
Thìn Tỵ; Giáp Thìn → Dần Mão; Giáp Dần → Tý Sửu). Hào mang chi không vong đánh dấu
"Không Vong"; luận: việc chưa thực, chờ ngày điền thực/xung không.
**Khớp vector web:** ngày Canh Thân thuộc tuần Giáp Dần → không vong Tý Sửu; web đánh
hào 6 (Mậu Tý) và hào 2 (Kỷ Sửu) Không Vong. Trùng.

### 2.7 Phục thần / phi thần [BẰNG CHỨNG, chắc chắn cao]

Lục thân nào không xuất hiện trên 6 hào quẻ chủ thì tìm ở quẻ bát thuần của cung:
hào cùng vị trí trong quẻ thuần là **phục thần** (ẩn), hào quẻ chủ cùng vị trí là
**phi thần** (che). Xét sinh khắc phi–phục (phi sinh phục, phi khắc phục…).
**Khớp vector web:** Ký Tế thiếu Thê Tài; thuần Khảm hào 3 Mậu Ngọ (Hỏa, Thê Tài) →
web ghi "Phục Thần Thê Tài - Ngọ (Hỏa)" dưới hào 3 Kỷ Hợi, cả ở quẻ chủ lẫn quẻ biến.

### 2.8 Hào động biến [BẰNG CHỨNG khung nhận diện; phán cát hung tùy trường phái]

Hào động đổi âm dương thành quẻ biến; hào biến an nạp giáp theo quái mới, lục thân
theo cung chủ (§2.3). Quan hệ động–biến engine tính sẵn và gắn nhãn: hồi đầu sinh
(biến sinh động), hồi đầu khắc (biến khắc động), hóa tiến thần (cùng hành, chi tiến:
Hợi→Tý, Dần→Mão, Tỵ→Ngọ, Thân→Dậu, Sửu→Thìn, Mùi→Tuất), hóa thoái thần (ngược lại),
hóa không (biến vào tuần không), hóa phá (biến nguyệt phá), hóa mộ/hóa tuyệt (theo
vòng trường sinh của hành hào động), phục ngâm (động biến cùng chi), phản ngâm
(cùng hành chi xung nhau). Lưu ý không trộn với Phục Ngâm/Phản Ngâm của Kỳ Môn
(định nghĩa khác, đã tra cứu riêng trong `phan-ngam-tra-cuu.md`).
**Khớp vector web:** hào 3 Kỷ Hợi (Thủy) động biến Canh Thìn (Thổ): Thổ khắc Thủy =
hồi đầu khắc (web không ghi nhãn này, chỉ ghi can chi/lục thân — nhãn là phần app
tính thêm theo khung trên).

### 2.9 Dụng thần, nguyên/kỵ/cừu thần [BẰNG CHỨNG bảng chọn phổ biến; ca khó tùy người luận]

| Hỏi về | Dụng thần |
|---|---|
| Tiền bạc, hàng hóa, đòi nợ; nam hỏi vợ/người yêu | Thê Tài |
| Việc làm, chức vụ, cơ quan; nữ hỏi chồng; bệnh tật, kiện tụng, nỗi lo | Quan Quỷ |
| Cha mẹ, thầy; nhà cửa, xe; giấy tờ, hợp đồng, bài thi, văn bằng | Phụ Mẫu |
| Con cháu, học trò, vật nuôi; thuốc men, giải ưu | Tử Tôn |
| Anh chị em, bạn bè, người ngang vai, đối thủ | Huynh Đệ |
| Chính mình, chuyến đi của mình | hào Thế |
| Đối tác, người lạ, nơi định đến | hào Ứng |

Quanh dụng thần: **nguyên thần** sinh dụng thần, **kỵ thần** khắc dụng thần,
**cừu thần** khắc nguyên thần + sinh kỵ thần (theo hai vòng lục thân sinh/khắc cố
định). Hỏi cho người khác thì lấy theo quan hệ người hỏi với người đó.
**Khớp vector web:** đầu vào web chọn "Dụng thần Quan quỷ" — quẻ có Quan Quỷ ở hào 5
(Mậu Tuất) và hào 2 (Kỷ Sửu, không vong); app phải chỉ rõ cả hai hào ứng viên, không
tự chọn một hào duy nhất khi có nhiều hào cùng lục thân (quy tắc chọn giữa các hào
trùng là điểm trường phái khác nhau [GIỚI HẠN] — hiển thị tất cả + trạng thái từng
hào, để người dùng/AI luận, engine không phán thay).

### 2.10 Lớp phụ: quái thân, trường sinh, thần sát [GIỚI HẠN — đề xuất hoãn]

- **Quái thân (nguyệt quái thân)** cổ pháp: Thế dương khởi Tý tại hào 1 đếm thuận tới
  Thế, Thế âm khởi Ngọ; chi tới Thế là quái thân, hào nào trong quẻ mang chi đó thì
  đánh dấu, không có thì "thân không nhập quẻ". Áp vào vector: Thế hào 3 dương →
  quái thân Dần, quẻ Ký Tế không hào nào mang Dần. Nhưng web đánh "Quái thân" ở
  hào 1 Kỷ Mão — **không khớp cổ pháp trên, chưa giải thích được** (có thể web dùng
  phép khác như nhật quái thân/thế thân). Không đưa vào đợt 1; muốn đưa phải có thêm
  vector web và chốt phép an.
- Cột "Lục Thần" của web (Thai, Mộ, Bệnh, Lâm Quan, Suy, Tử…) thực chất là **12 trường
  sinh** của chi hào theo hành Kim của ngày Canh Thân (Kim: Tỵ trường sinh … Mão thai,
  Thìn dưỡng, Sửu mộ, Hợi bệnh, Tý tử, Tuất suy, Thân lâm quan — khớp cả 6 hào).
  Chưa rõ web lấy hành theo can ngày hay chi ngày (cả hai đều Kim trong vector này)
  nên chưa đủ căn cứ chốt công thức; hoãn cùng quái thân.
- **Thần sát** web liệt kê nhiều (Thái Tuế, Nguyệt Lệnh, Nhật Thần, Thời Thần, Nguyệt
  Giải, Nguyệt Phá, Nhật Giải, Thiên Xá, Yết Tấn, Lộc Tồn, Thiên Mã, Hoàng Ân, Thân Y,
  Quan Quỷ Sát, Đào Hoa, Mộ Môn Khai Sát, Tang Xa Sát, Bạch Hổ Sát…). Mỗi sao một phép
  an riêng, nhiều dị bản; đưa hết vào đợt 1 là phình phạm vi và khó kiểm chứng.
  [NHẬN ĐỊNH] Đợt 1 chỉ lấy các mốc đã rõ công thức và dùng trực tiếp khi luận:
  nguyệt kiến, nhật thần, tuần không, nguyệt phá. Thần sát chọn lọc để đợt 3, duyệt
  riêng từng sao kèm nguồn.

## 3. Dữ liệu cần có + nguồn/giấy phép

- **Không cần dataset ngoài**: nạp giáp 8 quái, thuật toán bát cung, lục thân, lục thú,
  tuần không, phục thần, quan hệ động biến đều là bảng/công thức cổ truyền ngắn,
  tự viết thành hằng số + hàm thuần trong code, kèm test. Tên quẻ/hào dùng dữ liệu
  Kinh Dịch app đã có (không chép thêm text).
- **Nguồn quy tắc**: cổ tịch hết bản quyền (*Tăng San Bốc Dịch*, *Bốc Phệ Chính Tông*,
  *Hỏa Châu Lâm*, *Chu Dịch Cổ Phệ Khảo* — phần nạp giáp/lục thân/thế ứng/lục thú/
  phi phục/quái thân) đối chiếu nguồn Việt hiện đại (mục 10). Chỉ lấy **dữ kiện quy
  tắc**, diễn giải tiếng Việt tự viết; không chép văn bản/bảng trình bày của web
  hiện đại. Bổ sung một mục Credits "Lục Hào nạp giáp — quy tắc cổ truyền, diễn giải
  tự viết" khi code.
- **Oracle đối chiếu test** (không bê code vào app): thư viện mã nguồn mở Lục Hào
  (vd `najia`, `yigram-najia-rules`, `liuyao-engine` — kết quả tra cứu ghi giấy phép
  MIT/Apache-2.0 nhưng **chưa kiểm trực tiếp tại lượt thiết kế này**) chỉ dùng chạy
  ngoài để sinh vector kiểm tra sau khi kiểm giấy phép tại thời điểm code; và đối
  chiếu tuvivietnam.vn cùng thời điểm theo cổng quy trình trước bàn giao.
- Lịch can chi/tiết khí: tái dùng `ephemeris_lite` + logic tứ trụ đã có phía Kỳ Môn
  (đã khai báo trực tiếp, đã ghi Credits); [NHẬN ĐỊNH] tách thành dịch vụ can chi
  dùng chung thay vì copy `KyMonCanChi` sang Kinh Dịch.

## 4. Engine tính [NHẬN ĐỊNH]

- Module thuần Dart, không phụ thuộc UI/mạng: đầu vào = 6 hào (âm/dương + động/tĩnh,
  đợt 1 suy từ quẻ chủ + 1 hào động hiện tại), thời điểm gieo, loại việc/dụng thần
  (tùy chọn). Đầu ra = cấu trúc bất biến: cung + bậc + hành cung, Thế/Ứng, từng hào
  (can chi, hành, lục thân, lục thú, động/tĩnh, không vong, nguyệt phá, ám động/nhật
  phá, bậc vượng suy theo tháng, quan hệ với ngày), hào biến tương ứng + nhãn động
  biến, phục thần theo từng lục thân thiếu, nguyệt kiến/nhật thần/tuần không, danh
  sách hào dụng thần + nguyên/kỵ/cừu.
- Mọi nhãn quan hệ do engine tính sẵn; UI và AI chỉ trình bày, không tự an lại.
- Quy ước thời gian phải chốt trước code (§9): nguyệt kiến theo tiết khí, năm Lập
  Xuân (khớp Kỳ Môn + web); đổi ngày lúc 23:00 cho nhật thần (khớp Kỳ Môn + đa số
  sách Lục Hào) — nhưng Mai Hoa hiện có setting "Tý mở ngày mới" mặc định tắt, nên
  cần quyết Lục Hào theo 23:00 cố định hay theo setting chung.

## 5. Hiển thị trong app [NHẬN ĐỊNH]

- Vị trí: mục/tab **"Lục Hào"** trong trang kết quả Kinh Dịch, cạnh phần Mai Hoa hiện
  tại (không thay Mai Hoa, không đổi luồng gieo đợt 1). Mẫu giao diện duyệt trước khi
  code theo quy trình Tinh Quẻ bản 2.
- Đầu mục: cung + bậc (vd "Cung Khảm · Tam Thế"), nguyệt kiến, nhật thần, tuần không,
  dụng thần đang chọn. Bảng 6 hàng hào 6→1, cột: lục thú | lục thân + can chi (hành) |
  nét hào + dấu động | Thế/Ứng | ghi chú (Không Vong, Nguyệt Phá, Phục Thần…) | cột
  quẻ biến tương ứng (lục thân + can chi). Màn hẹp: hai cột chủ/biến xếp dọc hoặc
  cuộn ngang có cột hào cố định; chữ thuật ngữ kèm chú giải ngắn bấm mở (người mới).
- Chọn loại việc để chỉ dụng thần: danh sách theo bảng §2.9, hào dụng thần được làm
  nổi bật; chưa chọn thì bảng vẫn hiện đủ, không ép chọn để xem.
- Ghi rõ trong mục: "Lục Hào đọc theo nạp giáp/dụng thần, khác cách đọc Mai Hoa ở
  trên" để người dùng không trộn hai lớp.

## 6. Lịch sử [NHẬN ĐỊNH]

- Đợt 1 không đổi schema bắt buộc: bảng Lục Hào tính lại được từ `kingWenGoc`,
  `haoDong`, `thoiDiem` đã lưu. Nhưng để tránh lệch khi đổi quy ước sau này, lưu thêm
  trường tùy chọn trong JSON kết quả: `lucHao: {phienBanEngine, loaiViec, dungThan,
  nguyetKien, nhatThan}` (snapshot mốc thời gian + lựa chọn của người dùng). Bản ghi
  cũ không có trường này: tính hồi tố theo quy ước hiện tại và không ghi đè lịch sử.
- Đợt 2 (gieo xu): thêm chế độ `lucHao` + lưu 6 giá trị hào 6/7/8/9; `haoDong` một số
  nguyên hiện tại không đủ cho nhiều hào động nên phải mở rộng model có tương thích
  ngược JSON cũ (bản cũ vẫn mở được, thẻ hỏng vẫn hiện thẻ hỏng như hiện tại).

## 7. AI ngữ cảnh [NHẬN ĐỊNH]

- Prompt nhận **bảng Lục Hào đã tính sẵn** dạng text/JSON gọn: cung/bậc, nguyệt kiến,
  nhật thần, tuần không, 6 hào chủ + biến (lục thân, can chi, hành, lục thú, Thế/Ứng,
  động, không vong, nguyệt phá, phục thần), dụng thần + nguyên/kỵ/cừu, nhãn động biến.
- Chỉ thị prompt: luận theo dụng thần → vượng suy tháng/ngày → hào động biến → Thế/Ứng;
  phân biệt rõ với phần Mai Hoa; không tự an thêm thần sát/quái thân ngoài bảng được
  cấp; không khẳng định chắc chắn; việc y tế/pháp lý/tài chính chỉ tham khảo.
- Luận giải AI lưu vào đúng bản ghi lịch sử như cơ chế hiện tại; đổi loại việc/dụng
  thần sau khi đã luận thì coi là ngữ cảnh mới (không sửa luận giải cũ âm thầm).

## 8. Chia đợt + ước lượng [NHẬN ĐỊNH, đơn vị: buổi code]

| Đợt | Nội dung | Ước lượng |
|---|---|---|
| 1 | Engine nạp giáp/bát cung/lục thân/lục thú/tuần không/phục thần/vượng suy/động biến + bảng Lục Hào cạnh Mai Hoa + chọn dụng thần + AI ngữ cảnh + test vector + đối chiếu web | 2–3 buổi |
| 2 | Chế độ gieo 3 xu 6 lần (0–6 hào động), mở rộng model/lịch sử tương thích ngược, nhập tay 6/7/8/9 | 2 buổi |
| 3 | Luận sâu: nguyên/kỵ/cừu chi tiết, ứng kỳ, thần sát chọn lọc từng sao có nguồn, quái thân/trường sinh sau khi chốt phép an bằng thêm vector | 2–3 buổi, duyệt riêng |

Mỗi đợt: soát bug độc lập sau chuyến code, đối chiếu quẻ với tuvivietnam.vn cùng thời
điểm, kiểm điện thoại thật trước bàn giao — theo quy trình Tinh Quẻ bản 2.

## 9. Test vector [BẰNG CHỨNG + NHẬN ĐỊNH]

1. **Vector web 07:15 12/12/2026** (Ký Tế động hào 3, tháng Canh Tí, ngày Canh Thân):
   khớp toàn bộ nạp giáp, lục thân, lục thú, Thế/Ứng chủ + biến, không vong Tý Sửu
   (hào 6, 2), phục thần Thê Tài Ngọ dưới hào 3 — đã thử tay ở §2. Hai điểm **không**
   lấy làm chuẩn: quái thân hào 1 và cột trường sinh (chưa rõ phép an, §2.10).
2. Bát cung tự sinh: đủ 64 quẻ, mỗi cung 8, Thế/Ứng đúng bảng bậc; nạp giáp 8 quẻ
   thuần đúng bảng §2.1; lục thú đủ 10 can ngày; tuần không đủ 6 tuần giáp.
3. Phục thần ca thiếu lục thân khác: Thiên Phong Cấu (cung Càn) thiếu Thê Tài, phục
   Giáp Dần dưới hào 2 (phi Tân Sửu Thổ sinh Mộc).
4. Biên thời gian: 22:59/23:00 đổi nhật thần, giao tiết đổi nguyệt kiến, Lập Xuân đổi
   trụ năm; quẻ tĩnh 0 hào động và quẻ 6 hào động (đợt 2).
5. Đối chiếu ngoài trước bàn giao: tuvivietnam.vn cùng thời điểm (cổng quy trình) +
   oracle mã nguồn mở sau khi kiểm giấy phép, chạy quét 64 quẻ × 10 can ngày cho
   nạp giáp/lục thân/lục thú/Thế Ứng/phục thần.

## 10. Nguồn tra cứu (12/12/2026) + mức chắc chắn

- Cổ tịch (hết bản quyền, qua bản số hóa): *Chu Dịch Cổ Phệ Khảo* quyển 8 "Nạp Giáp
  Khảo" — nạp giáp, lục thân, thế ứng, thế thân, lục thần, phi phục, quái thân:
  https://shuyuan.zhiming.life/read/%E5%91%A8%E6%98%93%E5%8F%A4%E7%AD%AE%E8%80%83/8
  Khẩu quyết quái thân cũng ghi trong *Bốc Phệ Chính Tông*/*Tăng San Bốc Dịch*/*Hỏa
  Châu Lâm* theo nguồn tổng hợp: https://libokang.com/wiki/liuyao/%E5%8D%A6%E8%BA%AB/
- Nguồn Việt (quy tắc + bảng): nạp giáp tám quái
  https://kinhdichtuvi.com/bai-viet/nap-giap-vi-sao-moi-hao-mang-mot-dia-chi/ ;
  lục hào cơ bản (nạp giáp, bát cung, thế ứng, lục thân, lục thú, tuần không)
  https://phantichtuvi.com/kinh-dich/huong-dan/luc-hao-co-ban ;
  bát cung đủ 64 quẻ https://chucmungnammoi.com/boi/bat-cung ;
  dụng thần + vượng suy https://luangiaituvi.net/post/dung-than-suc-manh-hao-luc-hao ;
  hào động biến https://nhatnguyet.org/kien-thuc/bai-viet/hao-dong-hoa-hao-bien-trong-luc-hao-doc-the-nao-d962b4 ;
  công cụ gieo xu + bảng chọn dụng thần https://aihuyenhoc.com/cong-cu/luc-hao ;
  nhập môn gieo xu https://Vugioi.com/bai-viet/luc-hao-nhap-mon-cach-lap-que
- Vector chuẩn trong repo: `ket-qua-web-2026-12-12.md` §1 (tuvivietnam.vn/boidich1/,
  tab Mai Hoa theo tiết khí nhưng bảng hào là lớp Lục Hào đầy đủ).
- **Mức chắc chắn:** nạp giáp, bát cung/thế ứng, lục thân, lục thú, tuần không, phục
  thần — cao (cổ tịch + nhiều nguồn Việt + khớp vector web từng hào). Vượng suy,
  dụng thần, nhãn động biến — trung-cao (khung chung thống nhất, chi tiết phán đoán
  khác trường phái). Quái thân theo web, cột trường sinh của web, thần sát — thấp/
  chưa rõ, đã hoãn khỏi đợt 1.

## 11. Quyết cần chủ nhân chốt khi duyệt thiết kế

1. **Phạm vi đợt 1:** chỉ phủ bảng Lục Hào lên quẻ Mai Hoa hiện tại (đề xuất), hay làm
   luôn chế độ gieo 3 xu Lục Hào riêng ngay đợt đầu (thêm ~2 buổi, đổi model lịch sử)?
2. **Đổi ngày 23:00** cho nhật thần Lục Hào cố định theo sách/Kỳ Môn (đề xuất), hay
   theo setting "Tý mở ngày mới" chung với Mai Hoa?
3. **Dụng thần:** cho chọn loại việc ngay trong bảng kết quả (đề xuất đợt 1), hay bắt
   chọn trước khi gieo như một số công cụ web?
4. **Thế–Ứng quẻ biến** hiển thị theo cung quẻ biến như web (đề xuất: hiện, ghi rõ là
   của quẻ biến), hay chỉ hiện Thế–Ứng quẻ chủ?
5. **Lớp phụ:** hoãn quái thân/trường sinh/thần sát khỏi đợt 1 (đề xuất, vì điểm lệch
   web chưa giải thích được), hay vẫn đưa thần sát chọn lọc ngay?
6. **AI:** luận Lục Hào gộp trong luận giải Kinh Dịch hiện tại (đề xuất đợt 1, phân
   đoạn rõ Mai Hoa/Lục Hào), hay nút luận riêng cho Lục Hào?
7. **Tên hiển thị + chú giải:** "Lục Hào (Nạp Giáp)" kèm chú giải thuật ngữ cho người
   mới (đề xuất), hay tên ngắn "Lục Hào" không chú giải?
