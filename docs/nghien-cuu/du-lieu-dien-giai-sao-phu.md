# Thu thập dữ liệu diễn giải sao phụ Tử Vi — Tinh Quẻ

> Lập ngày 09/12/2026. Chỉ nghiên cứu/thu thập thông tin nguồn, **không sửa
> `lib/`/`assets/`, không chép nội dung không rõ quyền vào repo, không đẩy
> GitHub**. Nhãn: **[ĐÃ XÁC MINH]** = đọc trực tiếp repo/trang nguồn/giấy phép
> hoặc kết quả kiểm dataset của làn Tử Vi cùng ngày; **[TỔNG HỢP]** = tổng hợp
> nguồn thứ cấp; **[CHƯA XÁC MINH]** = chưa mở/kiểm được trực tiếp trong lượt này.

## 1. Kết luận ngắn

1. **Không tìm thấy nguồn diễn giải tiếng Việt cho phụ tinh/tạp diệu có quyền
   dùng rõ, bao phủ đủ và lấy được ngay để đưa vào app.** Nguồn gần nhất là
   `nhatnguyet/ziwei-knowledge`, nhưng phần sao phụ không có text diễn giải
   tiếng Việt dùng được (mục 3.1) và toàn bộ dataset diễn giải là CC BY-NC 4.0
   phi thương mại.
2. Nguồn có quyền rõ còn lại là **cổ tịch Hán văn public domain** (Toàn Thư/
   Toàn Tập/Cốt Tủy Phú) và bản số hóa CC BY 4.0 của Nhật Nguyệt — nhưng đó là
   nguyên văn Hán, không phải diễn giải tiếng Việt sẵn dùng; muốn dùng phải
   tự dịch/tóm tắt và duyệt, tức vẫn là phương án tự viết có căn cứ.
3. Sách/web tiếng Việt hiện đại (Tân Biên, trang luận giải) bao phủ tốt nhưng
   **không có giấy phép mở** — chỉ tham khảo ý, không chép đoạn/bảng vào repo.
4. **Khuyến nghị: tự viết diễn giải đợt 2 theo khung ở mục 5**, ưu tiên 14 phụ
   tinh chính + tạp diệu thường gặp trước, sao vòng viết ngắn theo vòng;
   đối chiếu ý với cổ tịch public domain + tài liệu nghiên cứu nội bộ, ghi
   nguồn tham khảo từng sao, chủ nhân duyệt nội dung trước khi vào app.
   Cách này cho nội dung thuộc quyền của dự án, không bị CC BY-NC chặn
   thương mại như dữ liệu đợt 1.

## 2. Nhu cầu dữ liệu của app [ĐÃ XÁC MINH từ code/asset]

Đối chiếu `lib/tuvi/model/ten_tieng_viet.dart`, `lib/tuvi/logic/tuvi_engine.dart`
(`_loaiSao`, `keyKhongDung`) và `assets/data/tuvi/dien_giai.json` ngày 09/12/2026:

| Nhóm | Số sao app hiển thị | Trạng thái diễn giải |
|---|---|---|
| Chính tinh | 14 | Đã có 2.016 mục sao×chi×cung (CC BY-NC) |
| Phụ tinh chính (lục cát, lục sát, Lộc Tồn, Thiên Mã) | 14 | Chưa có |
| Tạp diệu từ catalog engine | 29 | Chưa có |
| Sao app tự an (nhatnguyet xếp phụ tinh) | 12 | Chưa có; 11 sao đã có cách an sao trong asset |
| Sao vòng (Tràng Sinh/Bác Sỹ/Thái Tuế, mỗi vòng 12) | 36 | Chưa có |
| Tuần/Triệt | 2 dấu cung | Chưa có mục riêng |
| **Tổng cần viết đợt 2** | **93 mục theo sao** (55 phụ/tạp + 36 vòng + Tuần/Triệt) | — |

Danh sách 55 sao phụ/tạp cần diễn giải:

- **14 phụ tinh chính:** Tả Phù, Hữu Bật, Văn Xương, Văn Khúc, Thiên Khôi,
  Thiên Việt, Lộc Tồn, Thiên Mã, Kình Dương, Đà La, Hỏa Tinh, Linh Tinh,
  Địa Không, Địa Kiếp.
- **29 tạp diệu:** Hồng Loan, Thiên Hỷ, Thiên Diêu, Thiên Hình, Đào Hoa,
  Tam Thai, Bát Tọa, Ân Quang, Thiên Quý, Thai Phụ, Phong Cáo, Thiên Tài,
  Thiên Thọ, Long Trì, Phượng Các, Cô Thần, Quả Tú, Thiên Không,
  Thiên Thương, Thiên Sứ, Thiên Khốc, Thiên Hư, Thiên Quan, Thiên Phúc,
  Phá Toái, Thiên Trù, Giải Thần, Thiên Đức, Nguyệt Đức.
- **12 sao tự an:** Lưu Hà, Quốc Ấn, Đường Phù, Thiên Giải, Địa Giải,
  Thiên Y, Thiên La, Lưu Niên Văn Tinh, Đẩu Quân, Hoa Cái, Kiếp Sát, Địa Võng.
- **36 sao vòng:** Tràng Sinh, Mộc Dục, Quan Đới, Lâm Quan, Đế Vượng, Suy,
  Bệnh, Tử, Mộ, Tuyệt, Thai, Dưỡng; Bác Sỹ, Lực Sĩ, Thanh Long, Tiểu Hao,
  Tướng Quân, Tấu Thư, Phi Liêm, Hỷ Thần, Bệnh Phù, Đại Hao, Phục Binh,
  Quan Phủ; Thái Tuế, Thiếu Dương, Tang Môn, Thiếu Âm, Quan Phù, Tử Phù,
  Tuế Phá, Long Đức, Bạch Hổ, Phúc Đức, Điếu Khách, Trực Phù.

Nếu viết theo sao×cung cho 55 sao phụ/tạp sẽ là 660 mục — quy mô này chỉ hợp
khi có dataset sẵn; tự viết nên đi theo sao + gợi ý theo nhóm cung (mục 5).

## 3. Bảng nguồn đã rà soát

### 3.1. Nguồn dữ liệu có cấu trúc

| Nguồn | Nội dung/bao phủ | Giấy phép/quyền | Chất lượng | Cách lấy hợp pháp | Kết luận |
|---|---|---|---|---|---|
| `nhatnguyet/ziwei-knowledge` (Hugging Face) | 2.790 đơn vị tri thức; config `major-star-in-palace` 2.016 mục (app đã dùng); config sao phụ 662 mục; config `star` 71 sao **[ĐÃ XÁC MINH: README repo + kiểm dataset của làn Tử Vi 09/12/2026]** | CC BY-NC 4.0 từ 20/11/2026 cho dataset diễn giải/knowledge; thương mại phải xin phép; ghi công "Data: Nhat Nguyet (nhatnguyet.org)" **[ĐÃ XÁC MINH]** | Lối Việt, ba thứ tiếng, kèm cổ tịch; nhưng **0/662 mục sao phụ có text diễn giải tiếng Việt**, chỉ 107 mục có cổ tịch Hán; config `star` có 11 mục cách an sao (app đã nhập) **[ĐÃ XÁC MINH bởi làn Tử Vi]** | `load_dataset("nhatnguyet/ziwei-knowledge", <config>)` hoặc tải file dataset; giữ ghi công; không dùng thương mại khi chưa xin phép | **Không giải quyết được diễn giải sao phụ**; chỉ dùng tiếp phần cách an sao/cổ tịch như hiện tại. Lượt này mở trang dataset bị giới hạn truy cập (429) nên không kiểm lại trực tiếp |
| `nhatnguyet/ziwei-readings` (Hugging Face) | 1.761.936 lá số luận sẵn ba thứ tiếng, 13 phần/lá, kèm đoạn cổ tịch **[ĐÃ XÁC MINH: README]** | CC BY-NC 4.0 như trên | Luận theo lá/cung, không tách sẵn mục sao phụ×cung; trích xuất ngược thành bảng sao phụ là việc lớn và vẫn phi thương mại | Tải theo năm/`store/readings` như hướng dẫn của nguồn | **Không dùng** cho đợt 2; tham khảo cách diễn đạt khi tự viết cũng phải tránh chép câu |
| `nhatnguyet/sach-co` (Hugging Face) | 373 văn bản cổ public domain, gồm 6 văn bản Tử Vi **[ĐÃ XÁC MINH: README]** | Nguyên văn public domain; số hóa/làm sạch CC BY 4.0 **[ĐÃ XÁC MINH]** | Nguyên văn Hán (một phần OCR có cờ), có trường `pd_basis`; không có diễn giải tiếng Việt | Tải dataset, ghi công phần số hóa CC BY | **Dùng làm căn cứ cổ tịch** khi tự viết/dịch tóm tắt |
| Renhuai123/ziwei-doushu dataset v4.0 (GitHub) | 674.976 lá × 13 chủ đề luận giải tiếng Trung; cổ tịch Toàn Thư/Toàn Tập/Cốt Tủy Phú; kho kiến thức sao×cung chủ yếu chính tinh **[TỔNG HỢP từ repo-github.md + tìm kiếm 09/12/2026]** | Mã MIT; dataset CC BY 4.0; trích Nghê Hải Hạ CC BY-NC-SA 4.0, không nằm trong giấy phép dataset **[ĐÃ XÁC MINH ở mức README]** | Tiếng Trung, phái Thiên Kỷ khác lối Nam Phái Việt của app; luận theo lá, không có bảng sao phụ tiếng Việt; rủi ro lẫn đoạn trích phi thương mại | Tải release, kiểm `DATASET-LICENSE`, loại đoạn trích Nghê Hải Hạ | **Tham khảo** đối chiếu ý/cổ tịch; không lấy làm dữ liệu diễn giải sao phụ |
| iztro / dart_iztro; sovana-kernel | Engine an sao, tên sao đa ngôn ngữ; không có kho diễn giải sao phụ tiếng Việt **[TỔNG HỢP]** | MIT (iztro); AGPL-3.0 (sovana) | Tốt cho thuật toán/tên gọi, không phải nội dung luận | Đọc tài liệu/repo | **Tham khảo** thuật ngữ, không phải nguồn diễn giải |

### 3.2. Sách và web tiếng Việt (tham khảo, không chép)

| Nguồn | Bao phủ | Quyền | Nhận xét |
|---|---|---|---|
| *Tử Vi Đẩu Số Tân Biên* — Vân Đằng Thái Thứ Lang (bản in 1957, có bản số hóa trên archive.org) | Đặc tính các sao, luận 12 cung, vận hạn; đúng lối Nam Phái app đang theo **[ĐÃ XÁC MINH mục lục qua bản số hóa]** | Không có giấy phép mở; tác giả/năm mất chưa xác minh được trong lượt này nên **không coi là public domain** | Nguồn tham khảo ý quan trọng nhất cho tự viết; không chép đoạn, không đưa bản số hóa vào repo |
| Trang luận giải tiếng Việt (lyhocdongphuong.com, tuvivietnam.vn, các blog sao/cung) | Lục cát/lục sát, từng sao tại cung, tạp diệu phổ biến **[TỔNG HỢP]** | Mặc định còn bản quyền, không giấy phép mở | Chỉ đọc đối chiếu ý phổ thông; chất lượng không đều, nhiều trang sao chép lẫn nhau, ngôn ngữ định mệnh tuyệt đối cần lọc |
| Bản dịch Toàn Thư tiếng Việt trên web (tuvionline.app, tuvi.kinhlac.online) | Nguyên văn Hán + phiên âm + dịch nghĩa từng sao, gồm phụ tinh như Hỏa Tinh **[ĐÃ XÁC MINH qua kết quả tìm kiếm]** | Nguyên văn public domain; **bản dịch hiện đại thuộc người dịch**, không thấy giấy phép mở | Dùng nguyên văn Hán làm căn cứ; bản dịch chỉ đọc hiểu, tự dịch lại bằng lời của mình |

### 3.3. Cổ tịch public domain

- *Tử Vi Đẩu Số Toàn Thư*, *Toàn Tập*, *Cốt Tủy Phú* và các phú luận sao:
  nguyên văn Hán thuộc public domain; bản Wikisource/sach-co dùng được kèm
  ghi nguồn số hóa. **[TỔNG HỢP + ĐÃ XÁC MINH giấy phép số hóa]**
- Giới hạn: cổ tịch luận sao phụ ngắn, nhiều câu phú khó hiểu, một số sao
  tạp diệu lối Việt (Quốc Ấn, Đường Phù, Lưu Niên Văn Tinh…) ít hoặc không
  có trong cổ tịch Trung; phần này phải dựa kiến thức phổ thông của môn
  **[TỔNG HỢP]** và ghi rõ mức tin cậy khi viết.

## 4. Vì sao không có đường tắt

- Dataset tiếng Việt duy nhất có cấu trúc (Nhật Nguyệt) **không có text
  diễn giải sao phụ** và lại phi thương mại — nhập thêm cũng không hết
  thông báo "Chưa có diễn giải".
- Dataset quyền mở thương mại (Renhuai123 CC BY) là tiếng Trung, phái khác,
  luận theo lá; dịch máy/trích xuất 660 mục sao×cung từ đó tốn công hơn tự
  viết theo sao và rủi ro lẫn nội dung phi thương mại.
- Sách/web tiếng Việt đủ nội dung nhưng không có quyền chép; chép vào app
  là rủi ro bản quyền khi phát hành, kể cả bản cá nhân chia sẻ rộng.

## 5. Phương án tự viết + duyệt (khuyến nghị)

### 5.1. Khung nội dung mỗi sao (theo sao, không theo sao×cung)

Mỗi mục 120–200 chữ, cấu trúc cố định:

1. **Tính chất gốc** (1–2 câu): sao thuộc nhóm nào, tượng trưng điều gì.
2. **Mặt thuận / mặt nghịch** (2–3 câu): khi đi với chính tinh sáng/cát tinh
   và khi gặp sát tinh/hãm địa — viết dạng điều kiện, tránh định mệnh.
3. **Gợi ý theo lĩnh vực cung** (1–2 câu): áp tính chất vào nhóm cung
   (Mệnh/Quan/Tài; Phu/Tử/Nô; Tật/Phúc/Điền…) thay vì 12 mục riêng.
4. **Lưu ý đọc chung** (tùy sao): cặp sao thường đi cùng, điểm tranh cãi
   trường phái nếu có, ghi nhãn [TRANH CÃI].
5. **Nguồn tham khảo** (không hiện trong app hoặc hiện ở Credits): cổ tịch/
   sách/trang đã đối chiếu ý, ngày đối chiếu.

Sao vòng viết ngắn hơn (60–100 chữ/mục) theo từng vòng, nhấn mạnh vòng chỉ
là lớp phụ trợ. Tuần/Triệt viết 1 mục chung + khác biệt hai loại.

### 5.2. Thứ tự ưu tiên và ước lượng công

Ước lượng là **[TỔNG HỢP]** theo nhịp viết + đối chiếu nguồn + duyệt; chưa đo
thực tế, cần hiệu chỉnh sau lô đầu.

| Lô | Nội dung | Số mục | Ước lượng |
|---|---|---|---|
| Lô 1 | 14 phụ tinh chính | 14 | 1 buổi viết + duyệt |
| Lô 2 | Tạp diệu thường gặp: Hồng Loan, Thiên Hỷ, Đào Hoa, Thiên Hình, Thiên Diêu, Cô Thần, Quả Tú, Thiên Không, Thiên Khốc, Thiên Hư, Long Trì, Phượng Các, Tam Thai, Bát Tọa, Ân Quang, Thiên Quý | 16 | 1 buổi |
| Lô 3 | Tạp diệu còn lại + 12 sao tự an | 25 | 1–2 buổi (nhiều sao ít tài liệu) |
| Lô 4 | 36 sao vòng + Tuần/Triệt | 37 mục ngắn | 1 buổi |
| Tổng |  | 92–93 mục | **4–5 buổi** gồm duyệt, chưa gồm tích hợp code/test |

So sánh: viết sao×cung 660 mục ước lượng gấp 5–7 lần và phần lớn lặp ý;
không khuyến nghị ở đợt 2. Nếu sau này cần sâu hơn, bổ sung theo cung cho
riêng 14 phụ tinh chính (168 mục) từ khung theo sao đã duyệt.

### 5.3. Quy trình duyệt và ghi nguồn

1. Người viết soạn theo khung 5.1, mỗi sao ghi nguồn đối chiếu ý (cổ tịch
   public domain ưu tiên; sách/web chỉ ghi tên nguồn tham khảo, không chép câu).
2. Kiểm tra chéo: không sao chép câu chữ nguồn hiện đại; thuật ngữ khớp
   tên sao app; không khẳng định y tế/tài chính/pháp lý; ngôn ngữ điều kiện.
3. Chủ nhân duyệt từng lô (đọc mẫu + điểm tranh cãi) trước khi đưa vào asset.
4. Asset ghi nguồn "Diễn giải sao phụ: Tinh Quẻ tự biên soạn, tham khảo
   cổ tịch Tử Vi Đẩu Số" — tách khỏi phần CC BY-NC của chính tinh để sau này
   thay dữ liệu chính tinh không kéo theo sao phụ.
5. Test dữ liệu: đủ 92 mục (Tuần/Triệt viết chung 1 mục), không mục rỗng, khóa khớp tên sao app hiển thị,
   sao vòng/Tuần/Triệt tra được từ chi tiết cung.

## 6. Nguồn đã đọc trong lượt này

- Trong repo: `docs/nghien-cuu/tu-vi.md`, `repo-github.md`, `tong-hop.md`;
  `lib/tuvi/model/ten_tieng_viet.dart`, `lib/tuvi/logic/tuvi_engine.dart`;
  `assets/data/tuvi/dien_giai.json` (đếm khóa/mục).
- Web 09/12/2026: README GitHub Nhat-Nguyet (dataset, giấy phép, cách tải);
  trang Nhật Nguyệt về giấy phép CC BY-NC; kết quả tìm kiếm Renhuai123/
  ziwei-doushu, Tân Biên trên archive.org, bản dịch Toàn Thư, trang luận
  lục cát/lục sát. Trang dataset Hugging Face bị giới hạn truy cập (429)
  trong lượt này — số liệu config sao phụ dựa trên kiểm trực tiếp của làn
  Tử Vi cùng ngày, đã ghi rõ ở mục 3.1.
- Không tải dataset, không chép nội dung diễn giải nào vào repo trong lượt này.

## 7. Sách tra cứu Tử Vi (bổ sung 09/12/2026)

Tra cứu theo yêu cầu chủ nhân: *Tử Vi Đẩu Số Tân Biên*, *Tử Vi Hàm Số* và
sách liên quan. Chỉ ghi thông tin thư mục/mục lục/quyền, **không chép nội
dung sách còn quyền vào repo**. Nguyên tắc quyền chung **[ĐÃ XÁC MINH]**:
Luật Sở hữu trí tuệ Việt Nam, quyền tài sản bảo hộ suốt đời tác giả + 50 năm
sau năm tác giả chết (Điều 27); sách cũ in trước 1975 **không tự thành
public domain** nếu chưa rõ năm mất của tác giả. Bản số hóa trôi nổi trên
mạng (archive.org, Scribd, blog tải sách) không đồng nghĩa có giấy phép.

| Sách | Tác giả / năm | Bao phủ sao phụ/tạp diệu | Bản số hóa | Quyền | Dùng thế nào |
|---|---|---|---|---|---|
| *Tử Vi Chỉ Nam* | Song An Đỗ Văn Lưu, viết 1934, tái bản lần 3 NXB Đại Nam 1957, 236 tr. **[TỔNG HỢP]** | Lập lá + luận cung/sao, sách Quốc ngữ sớm nhất trong danh sách | Có bản quét/PDF trên blog sách cũ **[CHƯA XÁC MINH chất lượng]** | Năm mất tác giả chưa xác minh, không coi public domain | Tham khảo ý lịch sử thuật ngữ; không chép |
| *Tử Vi Đẩu Số* + *Tử Vi Bổ Túc* | Nguyễn Mạnh Bảo (kiến trúc sư, sinh 1914), Sài Gòn 1951–1952 và 1958 **[TỔNG HỢP]** | Quyển hạ "600 cách đoán số", Bổ Túc nhiều câu phú về bàng tinh (Hồng Loan, Đào Hoa…) | Có bản DOC/PDF blog sách cũ | Năm mất chưa xác minh chắc (nguồn lẫn với người trùng tên), còn quyền theo giả định an toàn | Tham khảo ý, đặc biệt phú bàng tinh; không chép câu phú/diễn giải |
| *Tử Vi Đẩu Số Tân Biên* | Vân Đằng Thái Thứ Lang, Sài Gòn 1956 (bản Tín Đức Thư Xã 1957), ~277–300 tr. **[ĐÃ XÁC MINH mục lục bản số hóa]** | Phần II mục "Đặc tính các sao" tr.33–51, luận 12 cung, ý nghĩa hình tượng sao, sao lưu động; đúng lối Nam Phái | archive.org `TuViDdauSoTanBien-VDThaiThuLang-DV`, Scribd, thuvienso PDF **[ĐÃ XÁC MINH có mặt]** | Tác giả mất khoảng thời kỳ Đệ nhị Cộng hòa theo nguồn thứ cấp, chưa có năm mất chắc → chưa khẳng định hết hạn 50 năm | **Nguồn tham khảo ý chính** khi tự viết; đối chiếu đặc tính sao rồi viết lại bằng lời mình, ghi tên sách ở nguồn tham khảo |
| *Tử Vi Hàm Số* | Nguyễn Phát Lộc, Khoa Học Nhân Văn 1970–1972, ~403–496 tr.; tái bản NXB Hồng Đức 2019–2026 **[ĐÃ XÁC MINH trang bán sách]** | Quyển II luận từng sao: mục lục liệt kê gần đủ phụ tinh/tạp diệu app cần (Ân Quang, Thiên Quý, Thai Phụ, Phong Cáo, Quốc Ấn, Đường Phù, Lưu Hà, Thiên La, Địa Võng, Tuần, Triệt, vòng Tràng Sinh/Bác Sỹ/Thái Tuế…) **[ĐÃ XÁC MINH mục lục qua bản web]** | Bản web tuvi.xemtuong.net đăng nội dung; sách giấy tái bản bán rộng | Đang tái bản thương mại → quyền còn hiệu lực rõ ràng | **Bao phủ tốt nhất cho danh sách 55 sao**, nhưng chỉ đọc đối chiếu ý/mua sách giấy; tuyệt đối không chép đoạn/bảng, không tải bản lậu vào repo |
| *Tử Vi Áo Bí Biện Chứng Học* | Hà Lạc Dã Phu Việt Viêm Tử, Sài Gòn 1972, 729 tr. **[TỔNG HỢP]** | Ch.4 tính lý/tượng hình chư tinh cư Mệnh, ch.6 tính lý chư tinh hung cát tại 12 cung, ch.10 Tử Vi phú | PDF trên blog sách cũ | Chưa rõ năm mất, giả định còn quyền | Tham khảo ý sao tại cung + phú; không chép |
| *Tử Vi Đẩu Số Toàn Thư* (bản dịch) | Nguyên tác Hán truyền Trần Đoàn/La Hồng Tiên biên soạn (Minh); Vũ Tài Lục dịch/bình chú, Ngân Hà Thư Xã 1973 **[ĐÃ XÁC MINH mục lục bản số hóa]** | Chương riêng từng sao gồm Văn Xương/Khúc, Tả/Hữu, Khôi/Việt, Lộc Tồn, Thiên Mã, Kình/Đà, Hỏa/Linh, Thiên Không/Địa Kiếp, vòng Thái Tuế, Long Trì/Phượng Các, Tam Thai/Bát Tọa, Hồng Loan/Thiên Hỷ, Thiên Đức/Nguyệt Đức, Đẩu Quân, vòng Tràng Sinh; sách cũng ghi sao lối Việt thêm ngoài Toàn Thư (Đào Hoa, Thiên Tài/Thọ, Phá Toái, Kiếp Sát, Thiên Y, Thiên Trù, Giải Thần, Ân Quang, Thiên Quý, Cô Thần, Quả Tú, Lưu Hà, Thiên Quan/Phúc…) | PDF medialib.qlgd.edu.vn, heyzine | Nguyên văn Hán public domain; **bản dịch/bình chú Vũ Tài Lục còn quyền** | Dùng nguyên văn Hán (sach-co/Wikisource) làm căn cứ dịch tóm tắt; bản dịch chỉ đọc hiểu |
| *Tử Vi Nghiệm Lý* / *Toàn Thư* | Thiên Lương (Lê Quang Khải, sinh 1910, mất khoảng 1984 theo lời giới thiệu bản 1985), tự ấn hành 1974, 240 tr.; bản Toàn Thư hải ngoại 1985, tái bản 2013 **[TỔNG HỢP]** | Luận nghiệm lý: đào hồng, hình riêu không kiếp, vòng Tràng Sinh, Thái Tuế, Tuần/Triệt, Thiên Khốc/Hư, Lưu Hà/Kiếp Sát | FlipHTML5 bản Toàn Thư, blog sách cũ | Còn quyền tới khoảng 2034 nếu năm mất 1984 đúng | Tham khảo ý phái nghiệm lý, ghi nhãn tranh cãi khi khác Tân Biên/Hàm Số; không chép |
| Cổ tịch Hán: *Toàn Thư*, *Toàn Tập*, *Cốt Tủy Phú* | Minh–Thanh, nguyên văn Hán | Phú luận sao, gồm phụ tinh chính; tạp diệu lối Việt ít/không có | nhatnguyet/sach-co CC BY 4.0 phần số hóa, Wikisource | Public domain nguyên văn | **Căn cứ duy nhất được dịch/tóm tắt trực tiếp** kèm ghi nguồn số hóa |

### Khuyến nghị dùng sách khi tự viết đợt 2

1. **Thứ tự đối chiếu ý mỗi sao:** cổ tịch Hán public domain (căn cứ) →
   Tân Biên mục Đặc tính các sao (lối Nam Phái, gần app nhất) → Hàm Số
   quyển II (bao phủ đủ nhất, kiểm sao tạp diệu ít tài liệu) → Áo Bí/
   Nghiệm Lý/Bổ Túc khi cần ý sao tại cung hoặc điểm tranh cãi.
2. **Không chép nguyên văn/dịch sát** sách còn quyền; viết lại theo khung
   mục 5.1, mỗi sao ghi "tham khảo: [tên sách]" trong hồ sơ nguồn, không
   đưa bản số hóa/PDF sách vào repo.
3. Muốn dùng sâu Hàm Số/Tân Biên thì mua sách giấy tái bản/bản cũ hợp pháp
   để tra cứu nội bộ; việc sở hữu sách không cho quyền chép vào app.
4. Điểm sách vênh nhau (đặc tính sao, cách luận) ghi nhãn [TRANH CÃI],
   app chọn một lối và ghi ledger như quy ước hiện tại.
