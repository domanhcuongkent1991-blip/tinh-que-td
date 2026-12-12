# Hồ sơ giới thiệu trên kho ứng dụng — Tinh Quẻ (bản thảo)

> **Ghi chú nội bộ — không đăng phần này.** Bản thảo soạn 12/12/2026 theo
> `docs/nghien-cuu/chuan-bi-phat-hanh.md` mục 5.4 và 5.6. Giọng mô tả:
> tra cứu/tham khảo/giải trí, không hứa hẹn kết quả bói toán, khớp màn miễn
> trừ trong app. Trước khi nộp cần: kiểm trùng tên "Tinh Quẻ" trên kho,
> biểu tượng 512×512 + ảnh bìa 1024×500 (mục biểu tượng của tài liệu chuẩn bị
> phát hành), ảnh chụp màn hình thật (danh sách cuối file), email liên hệ công
> khai của nhà phát triển: [EMAIL LIÊN HỆ — chủ nhân điền].

---

## Tên ứng dụng

**Tinh Quẻ**

## Mô tả ngắn (≤ 80 ký tự)

> Tra cứu Kinh Dịch, Tarot, Tử Vi, Kỳ Môn — miễn phí, dữ liệu trên máy.

(69 ký tự — đếm cả dấu cách và dấu câu; phương án dự phòng đúng 80 ký tự.)

Phương án dự phòng nếu muốn nhấn mạnh tra cứu cổ thư:

> Kinh Dịch, Tarot, Tử Vi, Kỳ Môn trong một app tra cứu miễn phí, không quảng cáo.

## Mô tả đầy đủ

Tinh Quẻ là ứng dụng tra cứu bốn hệ thống cổ truyền — Kinh Dịch, Tarot, Tử
Vi và Kỳ Môn Độn Giáp — trong một nơi, với dữ liệu nằm sẵn trên máy: mở app
là tra được, không cần mạng, không cần tài khoản.

**Kinh Dịch**
Gieo quẻ theo Mai Hoa Dịch Số (theo giờ, hoặc bốc hai số tùy hứng), xem quẻ
gốc và quẻ biến, hào động, Thể–Dụng và ngũ hành. Kèm tra cứu 64 quẻ theo bản
dịch giải của Ngô Tất Tố: lời quẻ, lời hào, tượng hào, thoán truyện, văn
ngôn — đọc để đối chiếu nguyên văn cổ thư, không chỉ xem kết luận rút gọn.

**Tarot**
Rút bài theo nhiều trải bài: một lá, ba lá, Celtic Cross 10 lá và rút tự do.
Ba bộ bài để chọn: Waite–Smith 1910 (ảnh bản in gốc đầu thế kỷ 20), Sơ Khai
và Hàng Trống Thăng Long (ảnh do AI tạo theo phong cách Việt). Mỗi lá kèm
nghĩa xuôi/ngược tiếng Việt.

**Tử Vi**
Lập lá số Tử Vi Đẩu Số theo ngày giờ sinh: 12 cung, chính tinh, phụ tinh, tứ
hóa, độ sáng, tiểu hạn, tháng tiểu vận. Chạm vào từng sao để đọc diễn giải;
phóng to/thu nhỏ lá số và lưu ảnh lá số trong ứng dụng.

**Kỳ Môn Độn Giáp**
Lập bàn Kỳ Môn thời gia theo pháp Chuyển Bàn – Sách Bổ: chín cung với sao,
cửa, thần, can; nhận diện cách cục Phục Ngâm, Phản Ngâm và Thập Can Khắc
Ứng; gợi ý hướng và khung giờ tham khảo.

**Luận giải sâu bằng AI (tùy chọn)**
Nếu bạn có khóa API của một dịch vụ AI tương thích OpenAI, bạn có thể tự
điền vào Cài đặt để nhờ AI viết phần luận giải cho quẻ/bài/bàn đang xem.
Ứng dụng không kèm sẵn dịch vụ AI, không bán gói luận giải: câu hỏi và nội
dung quẻ chỉ được gửi tới địa chỉ API do chính bạn cấu hình, khi bạn bấm nút
luận giải. Không cấu hình thì app vẫn dùng đầy đủ phần tra cứu ngoại tuyến.

**Riêng tư và chi phí**
Miễn phí hoàn toàn, phi thương mại: không quảng cáo, không mua trong ứng
dụng, không thu phí tính năng. Lịch sử tra cứu và cài đặt nằm trên điện
thoại của bạn, không gửi về máy chủ nào của dự án; ứng dụng chỉ xin quyền
Internet cho tính năng AI tùy chọn ở trên. Bạn xóa được từng mục lịch sử,
toàn bộ lịch sử, hoặc gỡ ứng dụng để xóa mọi dữ liệu.

**Nguồn dữ liệu và ghi công**
Dữ liệu Kinh Dịch và âm lịch từ Nhat Nguyệt (CC BY 4.0); bản dịch giải Kinh
Dịch của Ngô Tất Tố (tác phẩm thuộc phạm vi công cộng); diễn giải chính tinh
Tử Vi từ bộ dữ liệu ziwei-knowledge của Nhat Nguyệt (CC BY-NC 4.0 — vì vậy
ứng dụng phát hành miễn phí, phi thương mại); ảnh Tarot Waite–Smith 1910 của
Pamela Colman Smith (phạm vi công cộng); hai bộ bài Việt Sơ Khai và Hàng
Trống Thăng Long dùng ảnh do AI tạo. Danh sách đầy đủ 14 nguồn kèm giấy phép
nằm trong ứng dụng: Cài đặt → Nguồn dữ liệu; giấy phép thư viện mã nguồn mở
ở Cài đặt → Giấy phép mã nguồn mở.

**Lưu ý quan trọng**
Nội dung trong ứng dụng dựa trên các hệ thống triết học và văn hóa cổ
truyền, chỉ mang tính tra cứu, tham khảo tinh thần và giải trí. Ứng dụng
không hứa hẹn hay đảm bảo bất kỳ kết quả nào, và không thay thế lời khuyên y
tế, tài chính hay pháp lý. Phần luận giải do AI tạo ra có thể sai lệch — hãy
tự đối chiếu với sách gốc. Bạn tự chịu trách nhiệm về các quyết định dựa
trên nội dung tham khảo này.

---

## Thông tin hồ sơ khác (đề xuất)

- **Thể loại:** Lối sống (Lifestyle) — hoặc Giải trí (Entertainment) nếu kho
  yêu cầu xếp nhóm nội dung tâm linh/tham khảo vào đó; khai đúng theo bảng
  câu hỏi phân loại nội dung của kho, giữ giọng tham khảo/giải trí.
- **Giá:** Miễn phí; không quảng cáo; không mua trong ứng dụng.
- **Email liên hệ công khai:** [EMAIL LIÊN HỆ — chủ nhân điền]
- **Chính sách riêng tư:** đường link công khai tới bản đăng của
  `chinh-sach-rieng-tu.md` (điền sau khi đăng).
- **Từ khóa gợi ý** (nếu kho có mục riêng): kinh dịch, gieo quẻ, mai hoa
  dịch số, ngô tất tố, tarot, tử vi, lá số tử vi, kỳ môn độn giáp, âm lịch.
  Không dùng từ khóa hứa hẹn kết quả (vd "bói chính xác", "đoán tương lai
  đúng 100%").

## Danh sách ảnh chụp màn hình cần chụp (sau, trên điện thoại thật)

Chụp trên điện thoại thật với bản phát hành ứng viên (sau khi biểu tượng và
giao diện chốt), dữ liệu mẫu sạch, kèm khung chú thích tiếng Việt ngắn nếu
làm được. Tối thiểu 2 ảnh theo yêu cầu kho, nên chụp đủ 8 ảnh sau:

1. Màn hình chính / chọn module — chú thích: "Bốn hệ tra cứu trong một app".
2. Kinh Dịch: kết quả gieo quẻ (quẻ gốc + quẻ biến, hào động).
3. Kinh Dịch: trang tra cứu Ngô Tất Tố của một quẻ (lời quẻ/lời hào).
4. Tarot: trải bài đã rút (vd Celtic Cross hoặc ba lá) với bộ Waite–Smith 1910.
5. Tarot: chi tiết một lá bài kèm nghĩa, hoặc màn chọn 3 bộ bài.
6. Tử Vi: lá số đầy đủ 12 cung.
7. Kỳ Môn: bàn Kỳ Môn chín cung kèm cách cục.
8. Màn Lịch sử hoặc Cài đặt → Nguồn dữ liệu — thể hiện dữ liệu trên máy và
   ghi công nguồn.

Kèm theo hồ sơ (không phải ảnh chụp màn hình): biểu tượng 512×512, ảnh bìa
1024×500 — làm cùng chuyến biểu tượng app.
