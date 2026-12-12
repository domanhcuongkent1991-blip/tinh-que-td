# Đối chiếu engine Kỳ Môn với engine MIT

- Ngày đối chiếu: 11/12/2026 (làn C).
- Engine app: `lib/kymon/logic/kymon_engine.dart` + `kymon_bang_cuc.dart` + `kymon_truc_su.dart` + `kymon_tiet_khi.dart` (pháp **Chuyển Bàn – Sách Bổ**, Thời gia).
- Tài liệu chuẩn nội bộ: `docs/nghien-cuu/ky-mon-don-giap.md`, `docs/nghien-cuu/thiet-ke-module-ky-mon-don-giap.md`, spec 05/12/2026, fixture vàng `test/fixtures/kymon/ban_trang_12.json` (12 vector + B7 = 13 bàn).
- **Không sửa `lib/`, không build, không push.** Chỉ đề xuất sửa (xem §6).

## 1. Engine MIT tham chiếu — tìm được cả hai, không phải “không tìm thấy”

| Engine | Repo / phiên bản | Giấy phép | Cách đối chiếu |
|---|---|---|---|
| **qimen-rs** (SpenserCai) | `github.com/SpenserCai/qimen-rs`, commit `c4e7fb1`, v0.2.1 | MIT (đã kiểm `LICENSE`) | Đọc code `crates/qimen-core/src/engine.rs` + `crates/qimen-calendar/src/calculation.rs` (không build Rust — làn này cấm build; không chạy số engine này) |
| **qimen-dunjia-engine** (QiMenSeek) | `github.com/wyl743405571-cpu/qimen-dunjia-engine`, commit `bf5e9e8`, v1.1.0 | MIT (đã kiểm `LICENSE`) | Đọc code `src/index.js` **+ chạy số học thật** bằng Node (không cần build): `paipan(..., 'chaibu')` cho cả 13 vector, so từng ô với fixture vàng |
| Nguồn độc lập thứ ba | SPYLL, `spyll.id/en/qimen/akurasi` | — | Dẫn chứng chéo: engine của họ khớp **10.000/10.000** mẫu với qimen-rs (1900–2100), và họ ghi rõ các điểm cổ thư tự vênh (Dịch Mã, thần vị 5/6, Phục Ngâm giờ Giáp…) |

Khẩu kính chung của cả 3 bên (app + 2 engine MIT): **Thời gia · Chuyển Bàn (拆補) · chuyển bàn (转盘)** — cùng một pháp, nên đối chiếu là so quy tắc, không phải so phái.

## 2. Kết quả chạy số học với QiMenSeek (bằng chứng mạnh nhất)

- Script so sánh: `/tmp/so-sanh-mit.js` (lưu ngoài repo; chạy bằng `node`, đọc fixture vàng của app + gọi `paipan` của QiMenSeek với cùng giờ dân sự).
- Kết quả: **13/13 bàn khớp 100%** ở mọi lớp so được — bát tự 4 trụ, tiết khí, âm/dương độn, nguyên, cục, địa bàn 9 can, thiên bàn 9 can, 8 sao thiên, 8 cửa thiên, 8 thần, trực phù/trực sử (cung + nhãn), không vong theo tuần giờ, can giữa, Thiên Cầm theo Thiên Nhuế.
- Ngoại lệ duy nhất trong chạy số: **Dịch Mã** (xem §4) — khác 10/13 bàn, trùng 3 bàn (B1, B5, V5 — là những bàn mà mã ngày và mã giờ trùng cung).
- Ghi chú B4: fixture để `canThienBan = null` ở cung 6 vì **ảnh không in** (test engine đã ghi rõ “bỏ qua”); QiMenSeek tính là Canh. Đây không phải chênh lệch — chỉ là ô trống trong ảnh gốc.
- Lưu ý múi giờ: 2 engine MIT mặc định UTC+8, app dùng UTC+7. Lần chạy này đưa **cùng một giờ dân sự** vào cả hai bên nên đây là đối chiếu thuần quy tắc, không phải kiểm múi giờ. Việc giờ giao tiết theo UTC+7 đã được kiểm riêng bằng `ephemeris_lite` (test `kymon_tiet_khi_test.dart`).

## 3. Bảng đối chiếu từng quy tắc (đọc code cả 2 engine MIT)

| # | Quy tắc | App | qimen-rs | QiMenSeek | Kết luận |
|---|---|---|---|---|---|
| 1 | Âm/dương độn theo tiết khí đang chạy (mốc giờ giao tiết) | `amDan = tiet.index >= 12` | `term_index < 12 → Yang` (Đông Chí = 0) | `YANGJQ` 12 tiết đầu | **Khớp** |
| 2 | Định nguyên theo phù đầu (chi phù đầu Tý/Ngọ/Mão/Dậu → thượng; Dần/Thân/Tỵ/Hợi → trung; Thìn/Tuất/Sửu/Mùi → hạ) | `KyMonBangCuc.nguyen()` | `day.index / 5 % 3` | `fuTouYuan = floor(gXun/5) % 3` | **Khớp — đã chứng minh tương đương toán học** cho cả 12 tuần (k = 0…11: chi phù đầu và `k % 3` cho cùng kết quả). Ba cách viết khác nhau, cùng một quy tắc |
| 3 | Bảng cục 72 ô (24 tiết × 3 nguyên) | Sinh bằng quy tắc ±3/±6 từ thượng nguyên | Bảng hằng `JU[24][3]` | Bảng hằng `JQJU` theo tên tiết | **Khớp 24/24 hàng** (đã đối chiếu từng hàng bằng tay + chạy số 13 vector) |
| 4 | Địa bàn: Mậu ở cung = số cục; thứ tự Mậu Kỷ Canh Tân Nhâm Quý Đinh Bính Ất; dương tăng / âm giảm theo **số cung 1→9** | `diaBanCan[_dichCungSo(cuc, i, amDan)]` | `earth[(ju-1 ± step) % 9]` | `diPan`: `((juN-1 ± i) % 9 + 9) % 9 + 1` | **Khớp** |
| 5 | Can giờ Ngũ Thử Độn từ can ngày; giờ Giáp dùng nghi tuần thủ (Giáp ẩn) | `truGio`, `cungGio = cungTrucPhu` khi can Giáp | `hour_stem = hidden_stem` khi Giáp | `shiGanGong = xunGong` khi Giáp (fix v6.36) | **Khớp** |
| 6 | Trực phù xoay theo can giờ (cung F); Thiên Cầm theo Thiên Nhuế (không cố định Khôn 2) | `cungGioKy`, `cungThienCam = indexOf(thienNhue)` | `star_target = host(target)`; Thiên Cầm đẩy vào cung Thiên Nhuế + can giữa | `jXing`: Thiên Cầm theo Thiên Nhuế, ghi `'天芮,天禽'` | **Khớp** |
| 7 | Trực sử: Z = P đi g' bước qua **cung số** 1→…→9→1 (dương thuận/âm nghịch), g' = vị trí giờ trong tuần | `KyMonTrucSu.viTri(cungGoc: P, buoc: g')` | `door_raw = (original-1 ± hour%10) % 9 + 1`, kèm comment: “Numeric flight MUST begin at the original palace, including center five” | `bMen`: `gongSeq [1..9]`, `step = gXun(hgz) % 10` | **Khớp.** Cả 2 MIT đều đếm qua cung số (không đếm vòng Lộ thư) — đúng điểm thiết kế cảnh báo “sai ~80% bàn” nếu đếm nhầm |
| 8 | Sao thiên bàn xoay **thuận** vòng Lộ thư s1 bước ở **cả hai độn** | `s1 = (idx Fky − idx Pky) mod 8` | `star_shift = ring_index(star_target) − ring_index(host(original))`, xoay thuận | `tiPan`/`jXing`: xoay cứng (rigid rotation), chiều đã nằm trong vị trí F/P | **Khớp** |
| 9 | Cửa thiên bàn xoay **thuận** vòng Lộ thư s2 bước ở **cả hai độn** | `s2 = (idx Zky − idx Pky) mod 8` | `door_shift` tương tự sao | `bMen`: cửa xoay theo Z đã gửi, cùng chiều cả hai độn | **Khớp** |
| 10 | Thần bàn: cùng dãy Trực Phù→…→Cửu Thiên, dương thuận / âm nghịch từ cung F đã gửi | `huongThan = amDan ? -1 : 1` từ `cungGioKy` | `rotate(star_target, sign * step)` | `bShen`: dương `+i`, âm `−i` từ F đã gửi | **Khớp.** Lưu ý: dãy âm đảo ngược của mykfortune/Thống Tông đã bị B7 bác (thiết kế §2) — cả 2 MIT đều dùng dãy không đảo như app |
| 11 | Không vong theo tuần giờ (2 chi thiếu); phiếu đầu bàn liệt kê đủ 4 cặp năm/tháng/ngày/giờ | `khongVong()` từng trụ; dấu cung theo tuần giờ | `void_branches()` từng trụ (`pillar_voids` đủ 4); dấu cung theo tuần giờ | `XKONG` theo tuần giờ; `kongGongs` dedup khi 2 chi cùng cung | **Khớp** (cả cách dedup khi Tuất+Hợi / Thìn+Tỵ cùng rơi một cung) |
| 12 | Gửi cung 5 → cung 2 (can giữa, P/F/Z); nhãn trực phù lấy cung **NGUYÊN**, nhãn trực sử lấy cung **ĐÃ GỬI** | `gui(5)=2`; `nhanTrucPhu`/`nhanTrucSu` phân biệt | `host(5)=2`; expose cả `original_palace`, `star_palace`, `door_palace`, `door_raw_palace` — đủ dữ liệu để thể hiện đúng 2 nhãn | `zhiShiRawGong` + `zhiShiGong` riêng biệt | **Khớp** (về dữ liệu; cách ghi nhãn là quy ước hiển thị của app, MIT không đặt tên nhãn) |
| 13 | Đổi ngày 23:00 (Dạ Tý thuộc ngày mới) | `dt.hour >= 23` → ngày +1 | **Mặc định `DayBoundary::ZiStart` (23:00)**; có tùy chọn `midnight` | Comment ghi rõ “子时换日（次日派 / 子初 23:00）”, fix v6.24 | **Khớp** (mặc định; qimen-rs cho đổi sang 00:00 bằng tùy chọn — app không có tùy chọn này, đúng quyết đã chốt) |
| 14 | Trụ năm theo Lập Xuân; trụ tháng theo tiết (Ngũ Hổ Độn); trụ ngày JDN; trụ giờ Ngũ Thử Độn | `truNam`/`truThang`/`truNgay`/`truGio` | Năm theo Lập Xuân (`pillar_year` trừ khi tiết < Lập Xuân); tháng Ngũ Hổ; ngày JDN mốc 2000-01-07 Giáp Tý; giờ Ngũ Thử | Chạy số 13/13 bát tự khớp (năm/tháng/ngày/giờ) | **Khớp** (qimen-rs đọc code; QiMenSeek chạy số) |
| 15 | Tiết khí lấy theo **thời điểm giao** (không theo ngày) | `ephemeris_lite`, `getPreviousSolarTerm` theo JD | `tyme4rs` theo thời điểm | `jqAtExact` theo thời điểm (fix v6.25: trước đó lấy theo ngày nên sai bàn giao tiết) | **Khớp về nguyên tắc.** Nguồn tính khác nhau (3 thư viện lịch khác nhau) — 13 vector đều khớp tiết; **ranh giới tiết (±2h) vẫn là ca chưa kiểm chứng** (xem §5) |

## 4. CHÊNH 1 — Dịch Mã: theo chi ngày (app) vs theo chi giờ (cả 2 engine MIT)

- **App** (`kymon_engine.dart`, `cungDichMaTheoChiNgay[truNgay.chi]`): Dịch Mã theo **chi ngày**. Căn cứ nội bộ: `ky-mon-don-giap.md` §12 bước 8, §14, §19; bảng thuật ngữ §16 ghi “Theo chi ngày”; fixture B7 ghi “cung 4 dịch mã theo chi ngày Mùi→Tỵ”.
- **qimen-rs**: `horse(hour.branch)` — theo **chi giờ**, ghi rõ `horse_basis: AnnotationBasis::Hour`, model ghi “Hour-branch travelling horse”. Không có day horse.
- **QiMenSeek**: `getMa(hgz[1])` — theo **chi giờ**, comment ghi rõ: “时家奇门马星按时支起，不用日支（v6.24 修正）” — tức họ từng dùng chi ngày và đã **sửa thành chi giờ** ở v6.24.
- **Cổ thư tự vênh** (SPYLL, mục `horseStarBasis`): “Default Travelling Horse uses the hour branch; day-branch horse is also recorded. Miji Daquan Vol. 1 tables key Horse to day branch while other sections use hour branch.” — tức **không có đáp án duy nhất trong sách cổ**; đây là điểm tranh cãi có ghi nhận, không phải lỗi sai rõ ràng của một bên.
- **Hậu quả đo được:** chạy số 13 vector — mã ngày và mã giờ khác cung ở **10/13 bàn** (B2, B3, B4, B6, V1, V2, V3, K1, K3, B7), trùng cung ở 3/13 (B1, B5, V5). Dấu ➤ dịch mã trên bàn app sẽ lệch khỏi cả 2 engine MIT trong đa số bàn.
- **Điểm mấu chốt:** app **khớp B7** (chuẩn hiển thị đã chốt — bàn B7 của tuvivietnam.vn ghi dịch mã theo chi ngày), nhưng **chênh cả 2 engine MIT**. Không bên nào “sai tuyệt đối”; đây là quyết định về chuẩn đối chiếu.
- **Mức độ: Trung bình–Cao** (dấu hiệu hiển thị trên mọi bàn; sai lệch thấy được khi đối chiếu app khác, nhưng không làm sai cục/sao/cửa/thần).
- **Đề xuất (chỉ đề xuất, không sửa):** chủ nhân quyết 1 trong 3 phương án — (a) giữ theo chi ngày (theo B7, chấp nhận chênh MIT); (b) đổi sang chi giờ (theo cả 2 MIT, chấp nhận chênh B7); (c) ghi cả hai mã trên bàn (mã ngày + mã giờ, phân biệt nhãn) — phương án (c) giữ được cả hai chuẩn nhưng cần duyệt hiển thị. Không tự đổi trước khi chủ nhân quyết.

## 5. CHÊNH 2 — Định nghĩa Phản Ngâm: khắc cùng cung (app) vs đổi chỗ toàn bàn (QiMenSeek)

- **App** (`kymon_dien_giai_repository.dart`, `KyMonCachCucRepository.phatHien`): Phản Ngâm = can thiên bàn **khắc** can địa bàn trong **cùng một cung** (`loaiPhatHien: 'canThienKhacCanDia'`). Căn cứ nội bộ: spec §7.2/ky-mon §15.4 (“can thiên khắc ngược — biến động”). B7 ghi 4 Phản Ngâm theo định nghĩa này (cung 2, 6, 8, 9).
- **QiMenSeek** (`cFanin`): Phản Ngâm = **toàn bàn đổi chỗ** — can thiên ở cung 1 = can địa cung 9, 9 = 1, 2 = 8, 8 = 2, 3 = 7, 7 = 3, 4 = 6, 6 = 4 (cả 4 cặp trục cùng lúc).
- **qimen-rs**: không tính cách cục — không có ý kiến.
- **Hậu quả đo được (tính lại trên 13 vector):** định nghĩa app phát hiện Phản Ngâm ở **9/13 bàn** (B1, B4, B5, B6, V1, V2, V3, K3, B7); định nghĩa QiMenSeek phát hiện ở **0/13 bàn**. Hai định nghĩa gần như không bao giờ trùng nhau.
- **B7 không phân xử được:** bảng dưới bàn B7 liệt kê 10 cặp can (thập can khắc ứng), không ghi nhãn Phản Ngâm theo cung — nên không có chuẩn độc lập nào xác nhận định nghĩa nào.
- **Mức độ: Trung bình** (chỉ ảnh hưởng mục cách cục hiển thị dưới bàn + diễn giải phụ lục; không ảnh hưởng lớp tính bàn).
- **Đề xuất (chỉ đề xuất, không sửa):** đưa vào **expert review đợt 2** cùng duyệt gom diễn giải — nếu đổi định nghĩa thì phải sửa cả điều kiện phát hiện (`loaiPhatHien`) lẫn diễn giải Phản Ngâm trong `cach_cuc.json` và file duyệt gom. Không tự đổi ở đợt 1.

## 6. Các điểm nhỏ khác (ghi chú, không phải chênh)

- **Phục Ngâm giờ Giáp:** app và QiMenSeek đều tính Phục Ngâm khi thiên = địa cùng cung — nên vào 6 giờ Giáp (thiên bàn = địa bàn toàn cục) cả hai đều báo Phục Ngâm. SPYLL ghi Yuding *phản đối* cách tính này (“rejects counting the six Jia hours as Fu Yin”). Mức Thấp — ghi chú cho expert review, không sửa đợt 1.
- **Ám can, vượng/suy theo mùa, môn bách, kích hình, nhập mộ:** qimen-rs làm ở tầng extension tùy chọn; app đợt 1 không làm (đã chốt trong thiết kế §0/§5.4). Không phải chênh — hai bên cùng chưa có ở lõi.
- **Thần vị 5/6:** app dùng Bạch Hổ → Huyền Vũ (theo B7). SPYLL ghi Thống Tông dùng Câu Trần/Chu Tước, Yuding dùng Chu Tước/Bạch Hổ — điểm tranh cãi có ghi nhận; cả 2 engine MIT đối chiếu đều dùng Bạch Hổ → Huyền Vũ như app. Khớp.
- **Số cục Tiểu thử / Xử thử:** 2 ô từng chép khác nhau giữa các bản sách cổ — app ghim riêng bằng test; bảng MIT khớp 24/24 hàng với bảng app (đã đối chiếu §3 dòng 3).

## 7. Việc còn mở (không thuộc làn này)

1. **4 ca chưa kiểm chứng** trong `UNVERIFIED_CASES` (`kymon_truc_su.dart`) vẫn giữ nguyên: dương cục Z = 5; âm cục F = 5 (mới có 1 vector V3); giờ can Giáp ban ngày (mới kiểm qua K1 23:30); ranh giới tiết khí ±2h. MIT cho đáp án xác định ở các nhánh này, nhưng chuẩn vàng của app là bàn từ trang tuvivietnam.vn — cần vector từ trang mới lấp được, MIT không thay thế được.
2. **Quét đối chiếu toàn diện trước phát hành** (thiết kế §8: mọi giờ 2025–2035 đối chiếu 1 engine MIT độc lập cùng khẩu kính, khớp 100% ở lớp tính bàn; 0,5 buổi): làn này mới chạy 13 vector + đọc code; quét toàn diện là việc riêng, chưa làm.
3. **qimen-rs chưa chạy số** (không build Rust theo yêu cầu làn này). Đối chiếu với qimen-rs hiện chỉ ở mức đọc code + dẫn chứng SPYLL 10.000/10.000. Nếu cần chạy số qimen-rs thì dùng bản phát hành sẵn (`cargo install qimen-cli` / tải binary từ Releases) thay vì build từ source — vẫn là việc riêng, cần quyết.
4. **Dịch Mã (§4) và Phản Ngâm (§5):** chờ chủ nhân / expert review đợt 2 quyết. Không tự sửa engine.

## 8. Kết luận chính

- **Lớp tính bàn khớp gần như tuyệt đối với cả 2 engine MIT:** 13/13 vector vàng khớp 100% với QiMenSeek ở mọi lớp (bát tự, tiết, độn, nguyên, cục, địa bàn, thiên bàn sao+can, cửa, thần, trực phù/sử, không vong, Thiên Cầm); đọc code qimen-rs cho cùng kết luận ở từng quy tắc.
- **2 chênh lệch thật, đều là khác biệt về định nghĩa/quy ước chứ không phải lỗi tính toán:** (1) Dịch Mã theo chi ngày (app, khớp B7) vs chi giờ (cả 2 MIT) — lệch dấu trên 10/13 bàn; (2) Phản Ngâm theo khắc cùng cung (app) vs đổi chỗ toàn bàn (QiMenSeek) — 9/13 bàn so với 0/13 bàn.
- **Không phát hiện lỗi tính toán nào trong engine app** so với 2 engine MIT ở phạm vi đã đối chiếu.
