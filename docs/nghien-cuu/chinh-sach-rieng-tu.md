# Chính sách riêng tư — Tinh Quẻ (bản thảo)

> **Ghi chú nội bộ — không đăng phần này.** Bản thảo soạn 12/12/2026 theo thực
> tế code tại thời điểm soạn (căn cứ: `docs/nghien-cuu/chuan-bi-phat-hanh.md`
> mục 5.3). Trước khi đăng công khai cần: (1) chủ nhân điền email liên hệ và
> ngày hiệu lực; (2) xác nhận chuyến chuyển khóa API sang kho bảo mật của hệ
> điều hành đã hoàn tất — câu ở mục 4 viết theo trạng thái sau chuyến đó, nếu
> bản phát hành vẫn lưu khóa trong bộ nhớ cài đặt thông thường thì phải sửa
> câu đó cho đúng thực tế trước khi đăng; (3) đăng tại đường link công khai
> (vd GitHub Pages/repo) nếu lên Google Play.

---

# Chính sách riêng tư của ứng dụng Tinh Quẻ

**Ngày hiệu lực:** [NGÀY HIỆU LỰC — điền khi đăng]
**Liên hệ:** [EMAIL LIÊN HỆ — chủ nhân điền]

Tinh Quẻ là ứng dụng tra cứu Kinh Dịch, Tarot, Tử Vi và Kỳ Môn Độn Giáp,
phát hành miễn phí, phi thương mại. Chính sách này giải thích ứng dụng xử lý
dữ liệu của bạn như thế nào. Tóm tắt ngắn gọn: **ứng dụng không thu thập dữ
liệu của bạn về máy chủ của dự án** — dự án không có máy chủ nhận dữ liệu
người dùng. Mọi dữ liệu bạn tạo ra nằm trên chính điện thoại của bạn, trừ một
trường hợp duy nhất do bạn chủ động kích hoạt: tính năng luận giải bằng AI
(mục 3).

## 1. Dữ liệu nằm trên máy của bạn

Các dữ liệu sau chỉ lưu trên điện thoại của bạn và không được gửi đi đâu:

- **Lịch sử tra cứu**: các lần gieo quẻ, rút bài Tarot, lập lá số Tử Vi, lập
  bàn Kỳ Môn mà bạn đã xem, gồm thông tin bạn nhập (vd câu hỏi, ngày giờ sinh
  cho lá số) và kết quả tương ứng.
- **Cài đặt ứng dụng**: lựa chọn của bạn trong màn Cài đặt (vd mốc tính năm
  chi, bộ bài Tarot đang dùng) và dấu ghi nhận bạn đã đọc màn miễn trừ trách
  nhiệm ở lần mở đầu tiên.
- **Cấu hình AI do bạn nhập**: địa chỉ API, tên mô hình và khóa API (mục 4).

Ứng dụng không có tài khoản đăng nhập, không yêu cầu họ tên, email hay số
điện thoại để sử dụng. Ứng dụng không chứa quảng cáo và không chứa công cụ
phân tích/theo dõi hành vi.

## 2. Quyền truy cập duy nhất: Internet

Ứng dụng chỉ xin một quyền duy nhất là truy cập Internet. Quyền này chỉ dùng
cho tính năng luận giải bằng AI ở mục 3. Ứng dụng không xin quyền vị trí,
danh bạ, máy ảnh, micro, ảnh/thư viện hay bất kỳ quyền nào khác. Toàn bộ dữ
liệu tra cứu (quẻ, bài, lá số, bàn Kỳ Môn) nằm sẵn trong ứng dụng nên các
chức năng tra cứu hoạt động không cần mạng.

Ứng dụng cũng tắt tính năng sao lưu tự động của Android đối với dữ liệu ứng
dụng (`allowBackup="false"`), nên lịch sử và cài đặt không được hệ điều hành
tự sao lưu lên đám mây.

## 3. Tính năng luận giải bằng AI — trường hợp duy nhất dữ liệu rời khỏi máy

Ứng dụng **không kèm sẵn** dịch vụ AI và không có khóa API dùng chung. Tính
năng luận giải bằng AI chỉ hoạt động khi chính bạn tự điền địa chỉ API, khóa
API và tên mô hình của một dịch vụ AI do bạn chọn trong màn Cài đặt.

Khi — và chỉ khi — bạn bấm nút luận giải bằng AI, ứng dụng gửi tới **địa chỉ
API do bạn đã cấu hình** các nội dung sau:

- câu hỏi bạn nhập (nếu có) và nội dung quẻ/bài/bàn đang xem, để dịch vụ
  AI viết phần luận giải;
- khóa API của bạn, kèm theo yêu cầu để dịch vụ AI xác thực — đúng cách dịch
  vụ đó yêu cầu.

Ứng dụng bắt buộc địa chỉ API phải dùng kết nối mã hóa HTTPS (trừ trường hợp
bạn tự chạy dịch vụ AI trên chính máy của mình qua `localhost` hoặc
`127.0.0.1`), để nội dung và khóa API không bị lộ trên đường truyền.

Điều quan trọng cần biết:

- Dữ liệu được gửi tới dịch vụ **do bạn chọn**, không phải máy chủ của dự án
  Tinh Quẻ. Dự án không nhận, không xem và không lưu các nội dung này.
- Việc dịch vụ AI đó lưu trữ, sử dụng nội dung bạn gửi ra sao tuân theo chính
  sách riêng tư và điều khoản của chính dịch vụ đó. Bạn nên đọc chính sách
  của dịch vụ mình chọn trước khi dùng, và tránh nhập thông tin nhạy cảm
  (vd số giấy tờ, thông tin tài chính, mật khẩu) vào câu hỏi.
- Nếu bạn không cấu hình AI hoặc không bấm nút luận giải, không có dữ liệu
  nào rời khỏi máy.
- Phần luận giải do AI tạo ra có thể sai lệch; nó chỉ mang tính tham khảo.

## 4. Khóa API của bạn

Khóa API bạn nhập chỉ lưu trên điện thoại của bạn, trong kho bảo mật của hệ
điều hành, và chỉ được gửi tới địa chỉ API do bạn cấu hình khi bạn bấm luận
giải (mục 3). Dự án Tinh Quẻ không nhận được khóa này. Bạn có thể xóa khóa
bất cứ lúc nào bằng cách xóa nội dung ô khóa API trong màn Cài đặt, hoặc gỡ
ứng dụng (mục 5). Hãy giữ khóa API như mật khẩu: không chia sẻ khóa cho
người khác, và nếu nghi ngờ khóa bị lộ, hãy thu hồi/đổi khóa tại dịch vụ AI
của bạn.

## 5. Xóa dữ liệu

Vì dữ liệu nằm trên máy của bạn, bạn toàn quyền xóa:

- **Lịch sử**: xóa từng mục hoặc xóa tất cả ngay trong màn Lịch sử của ứng
  dụng.
- **Cài đặt và khóa API**: xóa nội dung đã điền trong màn Cài đặt.
- **Toàn bộ dữ liệu ứng dụng**: gỡ ứng dụng khỏi điện thoại, hoặc vào Cài đặt
  của Android → Ứng dụng → Tinh Quẻ → Lưu trữ → Xóa dữ liệu. Sau khi gỡ,
  lịch sử và cài đặt không khôi phục lại được (ứng dụng không sao lưu lên đám
  mây — xem mục 2).

Dự án không giữ bản sao nào của dữ liệu của bạn nên không có dữ liệu nào để
yêu cầu dự án xóa thêm. Riêng nội dung bạn đã gửi tới dịch vụ AI do bạn chọn
(mục 3) nằm dưới sự kiểm soát của dịch vụ đó; muốn xóa, bạn liên hệ trực
tiếp với dịch vụ đó theo chính sách của họ.

## 6. Trẻ em

Ứng dụng là công cụ tra cứu/tham khảo văn hóa truyền thống dành cho người
dùng phổ thông, không hướng tới trẻ em và không cố ý thu thập dữ liệu của
trẻ em — ứng dụng vốn không thu thập dữ liệu về máy chủ nào (mục 1). Nội
dung tra cứu mang tính tham khảo tinh thần, không thay thế lời khuyên y tế,
tài chính hay pháp lý; phụ huynh nên hướng dẫn trẻ khi trẻ sử dụng ứng dụng,
đặc biệt là tính năng AI gửi câu hỏi ra dịch vụ bên ngoài (mục 3).

## 7. Thay đổi chính sách này

Nếu cách ứng dụng xử lý dữ liệu thay đổi (vd thêm tính năng mới cần gửi dữ
liệu đi nơi khác), chính sách này sẽ được cập nhật tại cùng địa chỉ đăng và
ngày hiệu lực ở đầu trang sẽ thay đổi tương ứng. Thay đổi quan trọng sẽ được
thông báo trong ứng dụng hoặc trong ghi chú bản cập nhật. Việc bạn tiếp tục
sử dụng ứng dụng sau khi chính sách mới có hiệu lực đồng nghĩa bạn chấp nhận
chính sách mới.

## 8. Liên hệ

Mọi câu hỏi về chính sách riêng tư này, vui lòng liên hệ:
[EMAIL LIÊN HỆ — chủ nhân điền]

---

## Phụ lục nội bộ: tóm tắt khai báo an toàn dữ liệu kiểu Google Play

> **Không đăng phần này.** Dùng để điền biểu mẫu An toàn dữ liệu (Data
> safety) khi lên Google Play; đối chiếu lại định nghĩa hiện hành của Play
> tại thời điểm nộp, đặc biệt là cách Play phân loại việc chuyển dữ liệu do
> người dùng chủ động khởi tạo tới dịch vụ do chính họ chọn.

**Câu trả lời tổng quát đề xuất:**

- Ứng dụng có thu thập dữ liệu người dùng không? **Không** — không dữ liệu
  nào được gửi về máy chủ của nhà phát triển (dự án không có máy chủ nhận dữ
  liệu người dùng).
- Ứng dụng có chia sẻ dữ liệu với bên thứ ba không? Chỉ trong trường hợp
  người dùng tự cấu hình dịch vụ AI của họ và bấm luận giải (bảng dưới).
  Cần kiểm tra định nghĩa "chia sẻ" của Play tại thời điểm nộp: việc chuyển
  dữ liệu do người dùng chủ động khởi tạo tới dịch vụ do chính họ chỉ định
  có thể thuộc diện ngoại lệ; nếu Play yêu cầu khai, khai theo bảng dưới.
- Dữ liệu có được mã hóa khi truyền không? **Có** — bắt buộc HTTPS (trừ
  `localhost`/`127.0.0.1` trên chính máy người dùng).
- Người dùng có xóa được dữ liệu không? **Có** — xóa trong ứng dụng hoặc gỡ
  ứng dụng; nhà phát triển không giữ bản sao.

**Bảng chi tiết (chỉ áp dụng khi người dùng tự bật tính năng AI):**

| Loại dữ liệu | Thu thập về máy chủ dự án | Gửi tới bên thứ ba | Điều kiện | Mục đích |
|---|---|---|---|---|
| Câu hỏi người dùng nhập + nội dung quẻ/bài/bàn đang xem | Không | Có — tới dịch vụ AI do chính người dùng cấu hình | Chỉ khi người dùng đã tự điền cấu hình AI và bấm nút luận giải; không bắt buộc để dùng app | Tạo phần luận giải AI theo yêu cầu của người dùng |
| Khóa API người dùng nhập | Không | Có — kèm yêu cầu gửi tới chính dịch vụ AI đó để xác thực | Như trên | Xác thực với dịch vụ AI của người dùng |
| Lịch sử tra cứu, cài đặt, lựa chọn bộ bài | Không | Không | Lưu trên máy | Hiển thị lại lịch sử/cài đặt trên máy |
| Danh tính, vị trí, danh bạ, ảnh, thiết bị/quảng cáo ID, dữ liệu sử dụng/phân tích | Không | Không | — | Ứng dụng không truy cập các dữ liệu này |

**Ghi chú khi điền biểu mẫu:**

- Không khai "thu thập" cho dữ liệu chỉ nằm trên máy (lịch sử, cài đặt) —
  theo định nghĩa Play, dữ liệu không rời khỏi thiết bị không tính là thu
  thập.
- Nếu phải khai phần gửi AI: đánh dấu là tùy chọn (người dùng tự kích hoạt),
  mã hóa khi truyền, người dùng xóa được (xóa cấu hình/gỡ app; bản sao phía
  dịch vụ AI thuộc chính sách của dịch vụ đó).
- Phân loại nội dung: khai đúng thể loại tâm linh/tham khảo, giọng
  tham khảo/giải trí, không hứa hẹn kết quả (xem `mo-ta-kho-ung-dung.md`).
