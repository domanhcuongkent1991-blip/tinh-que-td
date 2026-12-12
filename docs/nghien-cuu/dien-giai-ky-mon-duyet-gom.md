# Diễn giải Kỳ Môn tự viết — duyệt gom cuối (đợt 1)

- Ngày gom: 11/12/2026 (làn C — đối chiếu engine MIT + gom diễn giải).
- Nguồn duy nhất: `assets/data/kymon/dien_giai.json` (nhãn `tham khảo`, mọi mục `nguon == 'tu-viet'`) + phụ lục `assets/data/kymon/cach_cuc.json`. Nội dung dưới đây trích nguyên văn từ 2 file đó, không sửa chữ.
- Tổng: **40 mục** = 8 thần + 8 cửa + 9 tinh + 10 can (kể cả Giáp ẩn) + 5 thuật ngữ. Mỗi mục gồm 1 câu tóm tắt + 2 đoạn.
- **Trạng thái duyệt: CHƯA DUYỆT — chờ chủ nhân duyệt gom cuối.** File này chỉ để trình duyệt, không phải bản đã duyệt. Expert review là việc đợt 2, làm sau khi chủ nhân duyệt gom này.

## Phân biệt rõ: diễn giải tự viết vs dữ liệu nguồn

| Loại | Nội dung | Nguồn | Trạng thái |
|---|---|---|---|
| **Diễn giải tự viết (40 mục dưới đây)** | Tóm tắt + 2 đoạn cho từng thần/cửa/tinh/can/thuật ngữ | Đội tự biên soạn, `nguon == 'tu-viet'`, nhãn `tham khảo` | **Chờ chủ nhân duyệt gom** (file này) |
| **Dữ liệu nguồn (không phải diễn giải)** | Bảng cục 72 ô, quy tắc lập bàn 8 bước, thứ tự thần/cửa/tinh, bảng tên tiếng Việt | Bài ca cổ *Âm dương độn nhị chí hoàn hương đồ*; README `arc119226/qimen_dunjia` (MIT); bàn mẫu B7 tuvivietnam.vn | Đã đối chiếu, xem `docs/nghien-cuu/doi-chieu-engine-mit.md` |
| **Cách cục đợt 1 (phụ lục, 2 mục)** | Phục Ngâm, Phản Ngâm: điều kiện phát hiện + tóm tắt + 2 đoạn | Tự viết (`nguon == 'tu-viet'`); **điều kiện phát hiện** theo spec §7.2/ky-mon §15.4 — lưu ý: định nghĩa Phản Ngâm đã đổi 12/12/2026 sang định nghĩa chuẩn sao/môn đến cung đối diện cung gốc (3 mức) theo tra cứu `phan-ngam-tra-cuu.md`, khớp hướng engine MIT QiMenSeek | Chờ duyệt cùng đợt gom này |
| **Không có trong đợt 1** | Thập can khắc ứng (~90 cặp), dụng thần theo việc, cách cục ngoài Phục/Phản Ngâm, diễn giải AI | — | Đợt 2/đợt 5 |

## Tình trạng trong app (kiểm ngày 11/12/2026, code hiện tại)

| Nhóm | Số mục | Trong asset + repository + test đếm | Hiển thị trên UI |
|---|---|---|---|
| Bát thần (8) | 8 | Có (`KyMonDienGiaiRepository`, test `kymon_dien_giai_data_test.dart` đếm đủ 40) | **Chưa.** `KyMonDienGiai.docCho()` (thần → cửa → tinh → can) chỉ có test, chưa được gọi từ trang nào. `CungChiTietSheet` ghi rõ diễn giải từng thành phần “sẽ có sau khi dữ liệu/làn diễn giải được duyệt”. |
| Bát môn (8) | 8 | Có | **Chưa hiển thị đầy đủ.** Chỉ `tomTat` của cửa được dùng trong `KyMonGoiY.docNhanh()` — nhưng `docNhanh()` hiện cũng chưa được gọi từ trang nào (chỉ có test). |
| Cửu tinh (9) | 9 | Có | **Chưa** (như nhóm thần). |
| Thiên can (10) | 10 | Có | **Chưa** (như nhóm thần). Riêng mục Giáp ghi rõ Giáp ẩn, không xuất hiện trực tiếp trên bàn. |
| Thuật ngữ (5) | 5 | Có | **Chưa.** Không có UI nào gọi `dienGiaiThuatNgu()`. |
| **Tổng 40 mục** | **40** | **40/40 có mặt** | **0/40 hiển thị đầy đủ trên UI; 8/40 (tomTat cửa) có đường dùng dở qua `docNhanh()` chưa nối UI** |
| Cách cục (phụ lục, 2 mục) | 2 | Có (`cach_cuc.json`) | **Đã hiển thị trên `BanPage`** (tóm tắt + đoạn diễn giải khi bấm vào cách cục phát hiện được). |

> Kết luận tình trạng: 40 mục đã viết xong và đã vào app ở tầng dữ liệu, nhưng **chưa tới tay người dùng** — việc nối vào màn chi tiết cung chỉ làm sau khi chủ nhân duyệt gom này (theo đúng comment trong `CungChiTietSheet` và quyết phỏng vấn câu 10: duyệt gom cuối, expert review đợt 2).

## 1. Bát thần — 8 mục

### Bạch Hổ

- **Key:** `bachHo` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Bạch Hổ chủ uy sát, tranh đấu; truyền thống cho là hung, gợi va chạm, cãi vã hoặc việc phải đối đầu.
- **Đoạn 1:** Cung có Bạch Hổ thường được đọc là nơi dễ sinh va chạm: lời nói thẳng có thể thành lời nặng, việc đang yên có thể nảy sinh tranh chấp.
- **Đoạn 2:** Gợi ý tham khảo: việc cần tranh luận thì chuẩn bị lý lẽ và chứng cứ trước, giữ bình tĩnh; việc chưa gấp thì cân nhắc lùi lại một nhịp.

### Cửu Địa

- **Key:** `cuuDia` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Cửu Địa chủ ẩn nhẫn, bền bỉ; truyền thống cho là cát, gợi việc nên giữ thế thủ, làm chậm mà chắc.
- **Đoạn 1:** Cung có Cửu Địa thường được đọc là nơi hợp với chờ đợi và tích lũy: việc đang làm dở thì nên làm cho xong phần nền tảng trước khi mở rộng.
- **Đoạn 2:** Truyền thống cho rằng Cửu Địa không hợp việc đánh nhanh, phô trương; kiên nhẫn giữ nhịp thường cho kết quả bền hơn.

### Cửu Thiên

- **Key:** `cuuThien` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Cửu Thiên chủ dương động, vang xa; truyền thống cho là cát, gợi việc nên mở rộng, đi xa và truyền tin rộng rãi.
- **Đoạn 1:** Cung có Cửu Thiên thường được đọc là nơi hợp với hành động mạnh và đi xa: việc cần lan tỏa, quảng bá hay di chuyển thì có thể cân nhắc tiến tới.
- **Đoạn 2:** Gợi ý tham khảo: chuẩn bị kỹ rồi mới mở rộng; càng đi xa càng cần giữ liên lạc và có phương án dự phòng.

### Đằng Xà

- **Key:** `dangXa` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Đằng Xà chủ biến hóa, hư ảo; truyền thống cho là hung, gợi sự nghi ngờ, tin đồn hoặc việc không như vẻ ngoài.
- **Đoạn 1:** Cung có Đằng Xà thường được đọc là nơi thông tin chưa rõ ràng: lời nói, giấy tờ hay lời hứa nên kiểm lại một lần trước khi tin.
- **Đoạn 2:** Gợi ý tham khảo: việc quan trọng thì hỏi lại cho rõ, giữ lại chứng cứ trao đổi; tránh quyết nhanh khi chỉ nghe một phía.

### Huyền Vũ

- **Key:** `huyenVu` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Huyền Vũ chủ ám muội, che giấu; truyền thống cho là hung, gợi việc khuất tất, mất mát đồ đạc hoặc có điều chưa lộ ra.
- **Đoạn 1:** Cung có Huyền Vũ thường được đọc là nơi có điều chưa sáng tỏ: đồ đạc, tiền nong hay thông tin nên cất giữ và ghi chép cẩn thận.
- **Đoạn 2:** Gợi ý tham khảo: kiểm lại đồ đạc, khóa cửa, sao lưu giấy tờ quan trọng; việc liên quan đến người lạ thì hỏi kỹ trước khi giao phó.

### Lục Hợp

- **Key:** `lucHop` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Lục Hợp chủ hòa hợp; truyền thống cho là cát, gợi nhân duyên, hợp tác và việc có thể dàn xếp êm đẹp.
- **Đoạn 1:** Cung có Lục Hợp thường được đọc là nơi dễ gặp người hợp tác hoặc dễ hòa giải: việc cần hai bên cùng gật đầu thì nên mở lời lúc này.
- **Đoạn 2:** Gợi ý tham khảo: giữ thái độ ôn hòa, nói rõ điều kiện hai bên cùng có lợi; tránh ép đối phương phải chọn ngay.

### Thái Âm

- **Key:** `thaiAm` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Thái Âm chủ âm trợ, mưu kín; truyền thống cho là cát, gợi sự giúp đỡ lặng lẽ và việc nên làm âm thầm, chắc chắn.
- **Đoạn 1:** Cung có Thái Âm thường được đọc là nơi có người âm thầm giúp hoặc có lợi thế không phô trương: việc chuẩn bị kỹ, làm lặng lẽ thường thuận hơn khoe sớm.
- **Đoạn 2:** Truyền thống cho rằng Thái Âm hợp việc cần giữ kín, thu xếp phía sau; chuyện cần công khai, phô trương thì chưa phải lúc.

### Trực Phù

- **Key:** `trucPhu` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Trực Phù là thần đứng đầu bát thần; truyền thống cho là cát, chủ sự dẫn dắt, che chở và quý nhân giúp đỡ.
- **Đoạn 1:** Cung có Trực Phù thường được đọc là nơi có người dẫn đường hoặc có thế chủ động: việc bàn bạc, xin phép, nhờ cậy dễ có người đứng ra lo liệu.
- **Đoạn 2:** Truyền thống cho rằng gặp Trực Phù thì nên làm việc ngay thẳng, công khai; tránh ỷ lại hoàn toàn vào người khác, vì thần chỉ gợi hướng thuận chứ không thay phần việc của người hỏi.

## 2. Bát môn — 8 mục

### Cảnh Môn

- **Key:** `canh` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Cảnh Môn chủ sáng sủa, rực rỡ; truyền thống cho là trung bình, gợi việc hợp phô bày, trình diễn và cần sự chú ý.
- **Đoạn 1:** Cung có Cảnh Môn thường được đọc là nơi hợp việc lộ diện: thi cử, trình bày, ra mắt hay quảng bá đều có thể cân nhắc.
- **Đoạn 2:** Truyền thống cho rằng Cảnh Môn sáng nhưng dễ lộ điểm yếu, nên chuẩn bị nội dung thật kỹ trước khi xuất hiện.

### Đỗ Môn

- **Key:** `do` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Đỗ Môn chủ bế tắc, ngăn trở; truyền thống cho là trung bình, gợi việc nên giữ kín, chờ thời hoặc đi đường vòng.
- **Đoạn 1:** Cung có Đỗ Môn thường được đọc là nơi việc chưa thông: cửa chưa mở, tin chưa tới, nên giữ kín kế hoạch và chờ thêm tín hiệu.
- **Đoạn 2:** Gợi ý tham khảo: việc cần thông tin thì hỏi thêm từ nhiều nguồn; việc chưa gấp thì chưa nên ép mở.

### Hưu Môn

- **Key:** `huu` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Hưu Môn là một trong tam cát môn; truyền thống cho là cát, chủ nghỉ ngơi, dưỡng sức và việc êm đẹp, ít trở ngại.
- **Đoạn 1:** Cung có Hưu Môn thường được đọc là nơi việc chạy êm: xin phép, hòa giải, thu xếp chuyện trong nhà hay dưỡng sức đều hợp.
- **Đoạn 2:** Truyền thống cho rằng Hưu Môn hợp việc giữ nhịp đều, không hợp việc tranh giành quyết liệt.

### Khai Môn

- **Key:** `khai` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Khai Môn là một trong tam cát môn; truyền thống cho là cát, chủ mở mang, khai thông và việc nên làm công khai, đường hoàng.
- **Đoạn 1:** Cung có Khai Môn thường được đọc là nơi hợp mở đầu và mở rộng: xin phép, khai trương, khởi công hay bắt đầu việc lớn đều được gợi ý thuận.
- **Đoạn 2:** Truyền thống cho rằng Khai Môn hợp việc làm minh bạch, có giấy tờ rõ ràng; tránh làm chui, làm tắt.

### Kinh Môn

- **Key:** `kinh` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Kinh Môn chủ kinh động, lo lắng; truyền thống cho là hung, gợi tin bất ngờ, tranh cãi hoặc việc gây hoang mang.
- **Đoạn 1:** Cung có Kinh Môn thường được đọc là nơi dễ có tin bất ngờ: nghe tin gì cũng nên kiểm chứng trước khi phản ứng.
- **Đoạn 2:** Gợi ý tham khảo: việc liên quan đến lời nói thì ghi lại cho rõ; tránh quyết định lớn ngay lúc đang lo lắng.

### Sinh Môn

- **Key:** `sinh` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Sinh Môn là một trong tam cát môn; truyền thống cho là cát, chủ sinh sôi, khởi đầu và việc làm ăn, xây dựng.
- **Đoạn 1:** Cung có Sinh Môn thường được đọc là nơi hợp bắt đầu việc mới: mở hàng, ký kết, gieo trồng, xây dựng hay đầu tư công sức đều được gợi ý thuận.
- **Đoạn 2:** Gợi ý tham khảo: bắt đầu từ bước nhỏ, chắc chắn; tránh dồn hết nguồn lực vào một lần duy nhất.

### Thương Môn

- **Key:** `thuong` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Thương Môn chủ tổn thương, hao tổn; truyền thống cho là hung, gợi va chạm, mất mát hoặc việc gây hại cho nhau.
- **Đoạn 1:** Cung có Thương Môn thường được đọc là nơi dễ sinh hao tổn: việc dùng sức, dùng lời nặng hay can thiệp thô bạo đều nên tránh.
- **Đoạn 2:** Gợi ý tham khảo: việc có thể gây tranh chấp thì tìm cách mềm mỏng hơn; kiểm tra kỹ trước khi ký kết hay giao nhận.

### Tử Môn

- **Key:** `tu` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Tử Môn chủ bế tắc, đình trệ; truyền thống cho là hung, gợi việc khó thành, nên tránh khởi sự lớn ở hướng này.
- **Đoạn 1:** Cung có Tử Môn thường được đọc là nơi việc dễ dậm chân tại chỗ: hồ sơ, thủ tục hay việc cần người khác gật đầu đều có thể chậm.
- **Đoạn 2:** Gợi ý tham khảo: việc gấp thì cân nhắc đổi hướng hoặc đổi thời điểm; việc chưa gấp thì chờ tín hiệu mới rồi tính tiếp.

## 3. Cửu tinh — 9 mục

### Thiên Anh

- **Key:** `thienAnh` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Thiên Anh chủ sáng sủa, nổi bật; truyền thống cho là trung bình, gợi việc hợp lộ diện nhưng dễ bị soi xét.
- **Đoạn 1:** Cung có Thiên Anh thường được đọc là nơi hợp việc cần sự chú ý: trình bày, thi cử, ra mắt đều có thể cân nhắc.
- **Đoạn 2:** Gợi ý tham khảo: càng nổi bật càng cần chuẩn bị kỹ, vì điểm yếu cũng dễ bị nhìn thấy hơn.

### Thiên Bồng

- **Key:** `thienBong` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Thiên Bồng chủ biến động, tham vọng; truyền thống cho là hung, gợi việc lớn, mạo hiểm hoặc dễ sinh tranh giành.
- **Đoạn 1:** Cung có Thiên Bồng thường được đọc là nơi có động lực mạnh: người hỏi có thể đang muốn làm việc lớn, nhưng cũng dễ nôn nóng.
- **Đoạn 2:** Gợi ý tham khảo: việc lớn thì chia nhỏ từng bước, tính trước đường lui; tránh dốc toàn lực vì một phút bốc đồng.

### Thiên Cầm

- **Key:** `thienCam` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Thiên Cầm chủ trung hòa, giữ nhịp; truyền thống cho là trung bình, gợi việc nên giữ cân bằng, không thiên lệch.
- **Đoạn 1:** Thiên Cầm không có cung riêng mà theo Thiên Nhuế; cung nhận gửi thường được đọc là nơi nên giữ thế cân bằng, vừa tiến vừa giữ.
- **Đoạn 2:** Gợi ý tham khảo: việc đang giằng co giữa hai hướng thì ưu tiên phương án giữ được cả hai, tránh chọn cực đoan.

### Thiên Nhậm

- **Key:** `thienNham` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Thiên Nhậm chủ nhẫn nại, gánh vác; truyền thống cho là cát, gợi việc nên kiên trì, chịu khó làm từng bước.
- **Đoạn 1:** Cung có Thiên Nhậm thường được đọc là nơi hợp việc bền bỉ: làm ăn, chăm sóc hay tích lũy đều nên giữ nhịp đều, không nóng vội.
- **Đoạn 2:** Truyền thống cho rằng Nhậm chậm mà chắc; việc gấp gáp, muốn ăn ngay thì chưa hợp ở hướng này.

### Thiên Nhuế

- **Key:** `thienNhue` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Thiên Nhuế chủ bệnh tật, lo âu theo truyền thống; thường được đọc là nơi việc chậm, nặng nề, cần kiên nhẫn chăm sóc.
- **Đoạn 1:** Cung có Thiên Nhuế thường được đọc là nơi việc tiến chậm: hồ sơ, sức khỏe hay việc nhà đều nên xử lý từ tốn, từng việc một.
- **Đoạn 2:** Gợi ý tham khảo: việc liên quan đến sức khỏe thì nên đi khám và nghe tư vấn chuyên môn; app không đưa ra kết luận về bệnh tật.

### Thiên Phụ

- **Key:** `thienPhu` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Thiên Phụ chủ văn chương, trợ giúp; truyền thống cho là cát, gợi việc học hành, giấy tờ và có người giúp đỡ.
- **Đoạn 1:** Cung có Thiên Phụ thường được đọc là nơi hợp việc chữ nghĩa: học hành, thi cử, soạn thảo hay xin tư vấn đều được gợi ý thuận.
- **Đoạn 2:** Gợi ý tham khảo: việc cần giấy tờ thì chuẩn bị đầy đủ, hỏi người có kinh nghiệm trước khi nộp.

### Thiên Tâm

- **Key:** `thienTam` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Thiên Tâm chủ sáng suốt, chính trực; truyền thống cho là cát, gợi việc nên làm theo lẽ phải, có tính toán rõ ràng.
- **Đoạn 1:** Cung có Thiên Tâm thường được đọc là nơi hợp việc cần suy xét kỹ: kế hoạch, hợp đồng hay quyết định quan trọng đều nên tính toán rành mạch.
- **Đoạn 2:** Truyền thống cho rằng Thiên Tâm hợp việc dùng lý lẽ và chứng cứ; tránh quyết theo cảm tính nhất thời.

### Thiên Trụ

- **Key:** `thienTru` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Thiên Trụ chủ phá hoại, tranh chấp; truyền thống cho là hung, gợi việc dễ đổ vỡ, cãi vã hoặc phải sửa chữa.
- **Đoạn 1:** Cung có Thiên Trụ thường được đọc là nơi dễ sinh rạn nứt: đồ đạc, thỏa thuận hay quan hệ đều nên kiểm tra và gia cố trước.
- **Đoạn 2:** Gợi ý tham khảo: việc đang có dấu hiệu rạn thì sửa sớm khi còn nhỏ; tránh để mâu thuẫn kéo dài rồi mới xử lý.

### Thiên Xung

- **Key:** `thienXung` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Thiên Xung chủ xung động, nhanh nhẹn; truyền thống cho là cát, gợi việc nên làm nhanh, dứt khoát.
- **Đoạn 1:** Cung có Thiên Xung thường được đọc là nơi hợp hành động nhanh: việc cần quyết gấp, đi lại, giao nhận đều có thể cân nhắc tiến tới.
- **Đoạn 2:** Truyền thống cho rằng Xung nhanh nhưng dễ vội, nên quyết nhanh mà vẫn giữ lại một bước kiểm tra cuối.

## 4. Thiên can — 10 mục (kể cả Giáp ẩn)

### Ất (hành Mộc)

- **Key:** `at` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Ất là Nhật kỳ, thuộc Mộc; truyền thống cho là cát, chủ mềm dẻo, khéo léo và có duyên ngầm.
- **Đoạn 1:** Can Ất trên bàn thường được đọc là yếu tố mềm mỏng, linh hoạt: việc cần thương lượng, hòa giải hay nhờ vả khéo léo thì có thể gặp thuận.
- **Đoạn 2:** Gợi ý tham khảo: Ất hợp việc đi đường vòng, nói khéo; tránh đối đầu trực diện khi Ất là can chính của việc.

### Bính (hành Hỏa)

- **Key:** `binh` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Bính là Nguyệt kỳ, thuộc Hỏa; truyền thống cho là cát, chủ sáng sủa, nhanh nhẹn và có khí thế.
- **Đoạn 1:** Can Bính trên bàn thường được đọc là yếu tố rực rỡ, chủ động: việc cần ra mặt, trình bày hay thúc đẩy tiến độ thì có thể cân nhắc.
- **Đoạn 2:** Truyền thống cho rằng Bính sáng nhưng dễ nóng vội; việc lớn thì nên giữ lại một bước kiểm tra trước khi quyết.

### Canh (hành Kim)

- **Key:** `canh` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Canh thuộc Kim, là một trong lục nghi; truyền thống cho là hung, chủ cứng rắn, tranh đấu và dễ sinh va chạm.
- **Đoạn 1:** Can Canh trên bàn thường được đọc là yếu tố cứng rắn: việc cần quyết đoán, cắt bỏ hay đối đầu đều có thể liên quan đến Canh.
- **Đoạn 2:** Gợi ý tham khảo: gặp Canh thì nên chuẩn bị lý lẽ và chứng cứ trước; tránh lời nói nặng làm mâu thuẫn lớn thêm.

### Đinh (hành Hỏa)

- **Key:** `dinh` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Đinh là Tinh kỳ, thuộc Hỏa; truyền thống cho là cát, chủ tinh tế, tỉ mỉ và có duyên ngầm.
- **Đoạn 1:** Can Đinh trên bàn thường được đọc là yếu tố tinh tế: việc cần chăm chút chi tiết, giữ chữ tín hay làm khéo đều được gợi ý thuận.
- **Đoạn 2:** Gợi ý tham khảo: Đinh hợp việc làm kỹ, làm đẹp phần chi tiết; tránh làm ẩu cho xong.

### Giáp (hành Mộc)

- **Key:** `giap` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Giáp là can đứng đầu, thuộc Mộc; Giáp không xuất hiện trực tiếp trên bàn mà ẩn dưới sáu can Mậu, Kỷ, Canh, Tân, Nhâm, Quý.
- **Đoạn 1:** Khi đọc bàn, Giáp được tìm qua can ẩn của tuần thủ: Giáp Tý ẩn dưới Mậu, Giáp Tuất ẩn dưới Kỷ, Giáp Thân ẩn dưới Canh, Giáp Ngọ ẩn dưới Tân, Giáp Thìn ẩn dưới Nhâm, Giáp Dần ẩn dưới Quý.
- **Đoạn 2:** Truyền thống cho rằng Giáp chủ khởi đầu và vai trò dẫn đầu; việc hỏi về người đứng đầu hay việc mở đầu thường xem can ẩn này.

### Kỷ (hành Thổ)

- **Key:** `ky` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Kỷ thuộc Thổ, là một trong lục nghi; truyền thống cho là trung bình, chủ bao dung, giữ gìn và thu xếp nội bộ.
- **Đoạn 1:** Can Kỷ trên bàn thường được đọc là yếu tố giữ nhà: việc trong nhà, việc cần thu xếp êm thấm hay cần người lo liệu phía sau thì có thể xem Kỷ.
- **Đoạn 2:** Gợi ý tham khảo: Kỷ hợp việc làm chậm, chắc, lo phần nền tảng; tránh phô trương khi Kỷ là can chính.

### Mậu (hành Thổ)

- **Key:** `mau` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Mậu thuộc Thổ, là một trong lục nghi; truyền thống cho là trung bình, chủ vững chãi, giữ đất và có uy.
- **Đoạn 1:** Can Mậu trên bàn thường được đọc là yếu tố ổn định: việc cần chỗ dựa, cần giữ vững vị trí hay cần người đứng mũi chịu sào thì có thể xem Mậu.
- **Đoạn 2:** Mậu cũng là can ẩn của Giáp Tý; khi Mậu là can ẩn tuần thủ thì nó giữ vai trò dẫn dắt cả bàn.

### Nhâm (hành Thủy)

- **Key:** `nham` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Nhâm thuộc Thủy, là một trong lục nghi; truyền thống cho là trung bình, chủ lưu động, biến hóa và có mưu trí.
- **Đoạn 1:** Can Nhâm trên bàn thường được đọc là yếu tố lưu động: việc đi lại, thay đổi kế hoạch hay cần ứng biến đều có thể xem Nhâm.
- **Đoạn 2:** Gợi ý tham khảo: Nhâm hợp việc linh hoạt đổi hướng; tránh cứng nhắc giữ một kế hoạch khi tình hình đã đổi.

### Quý (hành Thủy)

- **Key:** `quy` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Quý thuộc Thủy, là một trong lục nghi; truyền thống cho là trung bình, chủ âm thầm, kín đáo và có chiều sâu.
- **Đoạn 1:** Can Quý trên bàn thường được đọc là yếu tố kín đáo: việc cần giữ bí mật, làm âm thầm hay chờ thời đều có thể xem Quý.
- **Đoạn 2:** Quý cũng là can giữa của nhiều bàn; khi Quý là can giữa thì việc hỏi thường liên quan đến cốt lõi của vấn đề, nên xem kỹ cung nhận gửi.

### Tân (hành Kim)

- **Key:** `tan` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Tân thuộc Kim, là một trong lục nghi; truyền thống cho là trung bình, chủ tinh xảo, trau chuốt và có phần cầu toàn.
- **Đoạn 1:** Can Tân trên bàn thường được đọc là yếu tố tỉ mỉ: việc cần làm đẹp, hoàn thiện chi tiết hay sửa chữa đồ đạc đều có thể xem Tân.
- **Đoạn 2:** Truyền thống cho rằng Tân dễ sinh soi xét, cầu toàn; việc cần xong nhanh thì nên chấp nhận mức đủ tốt thay vì chờ hoàn hảo.

## 5. Thuật ngữ — 5 mục

### Cục

- **Key:** `cuc` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Cục là số 1–9 của bàn, tra theo tiết khí và nguyên; cục quyết định vị trí bắt đầu của địa bàn.
- **Đoạn 1:** Cách tra: xác định tiết khí đang chạy, tìm phù đầu để biết thượng, trung hay hạ nguyên, rồi tra bảng 24 tiết nhân 3 nguyên.
- **Đoạn 2:** Từ Đông chí đến trước Hạ chí là dương độn, từ Hạ chí đến trước Đông chí là âm độn; mốc là thời điểm giao tiết thật, không phải 0 giờ ngày giao tiết.

### Không vong

- **Key:** `khongVong` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Không vong là hai chi còn thiếu trong tuần của một trụ; cung chứa chi đó được coi là rỗng, lực yếu theo truyền thống.
- **Đoạn 1:** Cách tìm: mỗi trụ can chi thuộc một tuần 10 ngày; hai chi không có mặt trong tuần đó là không vong của trụ ấy.
- **Đoạn 2:** Trên bàn, cung không vong được đánh dấu theo tuần của giờ; truyền thống cho rằng sao, cửa hay can rơi vào cung này thì hiệu lực giảm, việc khó thành — chỉ mang tính tham khảo.

### Nguyên

- **Key:** `nguyen` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Nguyên chia mỗi tiết khí thành ba đoạn: thượng, trung, hạ; do ngày phù đầu quyết định.
- **Đoạn 1:** Phù đầu là ngày Giáp hoặc Kỷ gần nhất lùi về trước; chi của phù đầu thuộc Tý, Ngọ, Mão, Dậu thì thượng nguyên, Dần, Thân, Tỵ, Hợi thì trung nguyên, Thìn, Tuất, Sửu, Mùi thì hạ nguyên.
- **Đoạn 2:** Mỗi nguyên dài khoảng 5 ngày; hết ba nguyên thì sang tiết khí mới.

### Trực Phù (thuật ngữ)

- **Key:** `trucPhu` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Trực Phù là sao trực của bàn, tìm theo tuần thủ của giờ; cung trực phù là nơi có can giờ trên địa bàn.
- **Đoạn 1:** Cách tìm: giờ hỏi thuộc tuần nào thì lấy can ẩn của tuần đó, tìm cung địa bàn chứa can ẩn ấy — sao bản vị của cung đó là trực phù.
- **Đoạn 2:** Nhãn trên bàn ghi 'Trực phù: <tên sao> Lạc Cung <cung NGUYÊN của can giờ>'; cung thần Trực Phù đang đứng có thể khác cung ghi trong nhãn khi can giờ rơi cung 5.

### Trực Sử (thuật ngữ)

- **Key:** `trucSu` · **Nguồn:** `tu-viet`
- **Tóm tắt:** Trực Sử là cửa trực của bàn, tìm theo số thứ tự của giờ trong tuần; cửa trực sử đếm độc lập với sao trực phù.
- **Đoạn 1:** Cách tìm: lấy cửa bản vị của cung trực phù, rồi đi đúng số bước bằng vị trí của giờ trong tuần, qua các số cung; rơi cung 5 thì gửi sang cung 2.
- **Đoạn 2:** Nhãn trên bàn ghi 'Trực sử: <tên cửa> Lạc Cung <cung ĐÃ GỬI>'; ngược với nhãn trực phù lấy cung nguyên — đây là điểm dễ nhầm nhất khi đọc bàn.

## Phụ lục: 2 cách cục đợt 1 (tự viết, đã hiển thị trên app)

Nguồn: `assets/data/kymon/cach_cuc.json` (`_credit`: “Tự viết (Tinh Quẻ) — tham khảo, chưa đối chiếu sách”).
Điều kiện phát hiện đã có test riêng; diễn giải chờ duyệt cùng đợt gom này.

### Phục Ngâm

- **Key:** `phucNgan` · **Nguồn:** `tu-viet` · **Mã phát hiện:** `canThienBangCanDia`
- **Điều kiện:** Can thiên bàn bằng can địa bàn trong cùng một cung.
- **Tóm tắt:** Phục Ngâm là khi can trên và can dưới của một cung trùng nhau; truyền thống cho là trì trệ, việc lặp lại, khó tiến.
- **Đoạn 1:** Cung phục ngâm thường được đọc là nơi việc quay vòng tại chỗ: hồ sơ đi rồi lại về, chuyện tưởng xong lại phải làm lại từ đầu.
- **Đoạn 2:** Gợi ý tham khảo: việc đang phục ngâm thì nên kiểm lại từ đầu xem khâu nào chưa xong, tránh thúc ép cho xong nhanh; truyền thống cho rằng càng ép càng lặp.

### Phản Ngâm

- **Key:** `phanNgan` · **Nguồn:** `tu-viet` · **Mã phát hiện:** `saoMonDoiCungGoc`
- **Điều kiện:** Sao và/hoặc cửa thiên bàn đến cung đối diện cung gốc của mình (cặp đối 1↔9, 8↔2, 3↔7, 4↔6); xét 3 mức: chỉ sao, chỉ môn, cả sao lẫn môn. (Đổi 12/12/2026 theo tra cứu `phan-ngam-tra-cuu.md` — định nghĩa cũ "can thiên khắc can địa cùng cung" không có nguồn ủng hộ, thuộc hệ Thập Can Khắc Ứng.)
- **Tóm tắt:** Phản Ngâm là khi sao và/hoặc cửa đến cung đối diện cung gốc của mình; truyền thống cho là biến động, việc dễ đổi hướng bất ngờ.
- **Đoạn 1:** Bàn phản ngâm thường được đọc là thế đảo ngược: việc dễ đổi hướng, kế hoạch có thể phải lật lại giữa chừng; truyền thống cho rằng phản ngâm lợi bên chủ động (khách) hơn bên giữ thế (chủ).
- **Đoạn 2:** Gợi ý tham khảo: việc đang phản ngâm thì nên chuẩn bị phương án dự phòng và giữ liên lạc với các bên liên quan; biến động có thể mở ra hướng mới chứ không chỉ là trở ngại.

## Ghi chú cho đợt 2 (chỉ ghi chú, không làm)

- Expert review (người rành Kỳ Môn duyệt nội dung): làm sau khi chủ nhân duyệt gom này, không chặn đợt 1.
- 40 mục đã nối vào `CungChiTietSheet` ngày 12/12/2026 (mục của cung + thuật ngữ/Giáp ẩn thu gọn); nội dung vẫn chờ duyệt gom, không sửa chữ khi nối.
- Định nghĩa Phản Ngâm đã đổi 12/12/2026 sang sao/môn đến cung đối diện cung gốc (3 mức) theo `docs/nghien-cuu/phan-ngam-tra-cuu.md`; thiên can khắc can địa trình bày trung tính, bảng tên Thập Can Khắc Ứng (81 tổ hợp) là việc nợ đợt sau — không bịa tên.
- Dịch Mã theo chi ngày (app) khác cả 2 engine MIT (theo chi giờ) — xem báo cáo đối chiếu MIT §4; quyết giữ hay đổi thuộc về chủ nhân, không thuộc phạm vi duyệt diễn giải này.
- Đợt 2 mới làm: thập can khắc ứng (~90 cặp), dụng thần theo việc, cách cục ngoài Phục/Phản Ngâm.
