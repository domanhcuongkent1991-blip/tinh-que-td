# Quy trình làm việc Tinh Quẻ — bản 2 (chủ nhân duyệt 12/12/2026)

Thay quy trình nhanh bản 1 (09/12/2026). Căn cứ rà soát:
`ra-soat-quy-trinh-2026-12-12.md`. Áp dụng cho mọi chuyến code/tính năng
của Tinh Quẻ; chuyến nhỏ một module được rút gọn làn nhưng không bỏ cổng.

## Các cổng theo thứ tự

1. **Phỏng vấn chốt quyết** (skill `decision_interview`): hỏi từng câu
   kèm đề xuất + nút bấm, ghi biên bản quyết ngay. Quyết phát sinh giữa
   chuyến ghi thành **brief bổ sung có phiên bản**, không chỉ gửi tin
   nhắn nối.
2. **Tra cứu dữ liệu nguồn trước khi đề xuất:** dữ liệu/định nghĩa chuyên
   môn đặc thù (Kỳ Môn, Tử Vi, Kinh Dịch, Tarot…) phải tra nguồn bên
   ngoài trước khi đề xuất hay chốt cách tính/cách gọi; không tự suy
   định nghĩa từ logic nội bộ. Đề xuất kèm nguồn đối chiếu + mức chắc
   chắn. (Bài học Phản Ngâm 12/12/2026.)
3. **Mẫu duyệt trước khi code giao diện** (skill `uxui-pro-max`): vẽ mẫu,
   chủ nhân duyệt rồi mới code. Mẫu phải kiểm ở màn 320dp và cỡ chữ hệ
   thống 1,3× — mẫu tĩnh cỡ chữ mặc định chưa đủ (bài học bàn Kỳ Môn
   gãy dòng trên điện thoại thật).
4. **Đóng băng brief, chia làn:** tối đa 3 mục chính, module/file từng
   mục, quyết đã chốt, ngoài phạm vi, test hồi quy bắt buộc. Chia 2–3
   làn song song theo vùng file, file dùng chung chỉ một làn sở hữu.
   Yêu cầu mới giữa chừng vào brief bổ sung có phiên bản hoặc đợt sau,
   trừ lỗi chặn/sai dữ liệu/bảo mật.
5. **Test hẹp từng làn:** test hồi quy mục sửa + test module liên quan.
   Không test toàn bộ, không build trong lúc làm.
6. **Tích hợp + đóng băng mốc:** một người tích hợp đọc diff, analyze,
   test toàn bộ một lần. Xong tích hợp thì **commit nội bộ đóng băng
   mốc** (chủ nhân duyệt 12/12/2026) để soát bug/đối chiếu làm trên bản
   cố định. Không đẩy GitHub khi chủ nhân chưa duyệt; push vẫn theo
   cổng riêng (test thực tế đạt + chủ nhân duyệt, một gói duy nhất).
7. **Soát bug độc lập sau mỗi chuyến code:** đội soát riêng một lượt
   toàn diện trên mốc đóng băng — analyze/test, rà code thay đổi gần
   nhất, từng module, dữ liệu, trường hợp biên, ghi công tài sản mới.
   Báo cáo theo mức nghiêm trọng (chặn phát hành / nên sửa / nhỏ).
   Đội soát chỉ tìm/báo cáo, không tự sửa cùng lượt; **bug chặn phát
   hành sửa trước khi bàn giao**, sửa theo thứ tự chủ nhân duyệt danh
   sách bug. (Test xanh không thay được soát độc lập — 12/12/2026 test
   493/0 mà vẫn còn 3 bug chặn phát hành.)
   **Ca kiểm bắt buộc — đường cập nhật widget trên máy thật:** sau khi
   cài đè bản mới và sau khi khởi động lại máy, chờ app cập nhật widget
   rồi đối chiếu nền giấy dó, dải Giờ hoàng đạo, cắt chữ và kéo giãn
   widget với mẫu đã duyệt; ghi kết quả vào báo cáo soát bug. Không chỉ
   nhìn widget ngay lúc khởi động/cài xong, vì bản đệm có thể giống mẫu
   rồi đổi khác khi RemoteViews cập nhật. (Bài học 13/12/2026: widget
   đổi nền nâu tối, mất dải Giờ hoàng đạo sau cập nhật; chat chính quyết
   bổ sung ca kiểm này ngày 13/12/2026.)
8. **Đối chiếu web tại thời điểm cố định trước bàn giao** (skill
   `doi-chieu-web-vector`): lập quẻ/lá số/bàn trên trang chuẩn
   (tuvivietnam.vn; Kỳ Môn: phongthuythanglong.vn) tại một thời điểm cố
   định, so từng cung/hào/sao với app tại đúng thời điểm đó, phân loại
   lệch (lỗi tính toán / lỗi hiển thị / khác quy ước đã chốt), sửa và
   đối chiếu lại tới khi ổn định mới bàn giao. Trang dùng form JS mà
   đội code không tự lập được thì dừng, báo điểm chặn + đầu vào cần lập
   để phiên chính chạy trình duyệt thật — không tự bịa kết quả web,
   không bỏ qua cổng.
9. **Build một bản duy nhất, đánh số rõ ràng:** chỉ một APK cuối
   (skill `android_offline_build`), tăng cả `versionName` theo mã bản
   (vd `1.0.0-2005`) lẫn `versionCode`, vì versionCode không hiện trên
   điện thoại. Kiểm APK bằng aapt2 + apksigner, đối chiếu mã băm.
   **Tên file APK bàn giao theo quy tắc cứng dưới đây** — kiểm tra
   trước khi gửi, `tools/build_release.py` tự từ chối tên sai quy tắc.
10. **Checklist bàn giao cố định** (mục dưới) + **log đo mỗi chuyến**:
    một dòng thời gian từng công đoạn + skill đã kích hoạt, ghi vào
    `~/workspace/skill-log/`. Không có log thì không đánh giá được hiệu
    quả quy trình/skill.

## Checklist bàn giao

- [ ] versionName + versionCode + ngày giờ build
- [ ] Tên file APK bàn giao đúng quy tắc cứng: đúng đuôi `.apk`, chỉ
      đúng một dấu chấm ngay trước `apk` ở cuối tên (vd
      `TinhQue-v2-08.apk`) — kiểm tra tên file trước khi gửi
- [ ] Dung lượng byte + SHA-256 của APK, đã kiểm aapt2/apksigner
- [ ] Bảng đối chiếu web sau sửa (khớp/lệch từng module)
- [ ] Báo cáo soát bug: bug chặn còn mở (kỳ vọng 0), bug nên sửa/nhỏ
      còn lại ghi rõ để đợt sau
- [ ] Ca kiểm đường cập nhật widget trên máy thật đã ghi trong báo cáo
      soát bug: cài đè bản mới + khởi động lại máy, chờ widget cập nhật,
      đối chiếu nền giấy dó/dải Giờ hoàng đạo/cắt chữ/kéo giãn với mẫu
- [ ] Ghi công tài sản mới (icon/font/ảnh/dữ liệu) đã vào Credits +
      NOTICE trong cùng chuyến thêm tài sản
- [ ] Mục chưa kiểm trên điện thoại thật ghi rõ CHƯA KIỂM
- [ ] Log đo thời gian + skill của chuyến đã ghi

## Quy tắc cứng: tên file APK gửi chủ nhân (chốt 12/12/2026)

Lỗi lặp nhiều lần: file tên có dấu chấm thừa (`TinhQue-Test-1.0.0-2006.apk`,
`TinhQue-v2.07.apk`) tải về điện thoại bị cắt mất đuôi `.apk`, chủ nhân
không cài được app. Quy tắc cứng, không ngoại lệ:

- Tên file APK bàn giao **bắt buộc kết thúc đúng đuôi `.apk`**.
- Tên file **chỉ có đúng một dấu chấm**, nằm ngay trước `apk` ở cuối
  tên; mọi dấu chấm khác trong số bản thay bằng gạch ngang.
- Mẫu chuẩn: `TinhQue-v2-08.apk` cho bản 1.0.0-2008 (bản sau tăng
  tương ứng); phiên bản đầy đủ ghi trong tin nhắn kèm theo.
- **Kiểm tra tên file trước khi gửi** (kết thúc `.apk` + đúng một dấu
  chấm). `tools/build_release.py` kiểm tra tự động và từ chối tên
  bàn giao sai quy tắc; không gửi file chưa qua kiểm tra này.

## Quy tắc kèm theo

- **Ghi công khi thêm tài sản:** thêm icon/font/ảnh/dữ liệu mới thì
  cùng chuyến phải thêm mục Credits + NOTICE; đội soát bug kiểm mục
  này như một dòng cố định. (Bài học hình ngựa Font Awesome CC BY 4.0
  sót ghi công, 12/12/2026.)
- **Mẫu AI JSON + lịch sử** (skill `ai-json-lich-su`): mọi module gọi
  AI đều theo cùng mẫu chống lộ JSON thô, không lưu kết quả lỗi, mở
  lại lịch sử hiện đủ, chống bấm đúp/ghi đè.
- **Luật 3 lần thành skill:** việc lặp lại từ 3 lần trở lên mà có bước
  đáng lưu thì đóng gói thành skill trong `~/workspace/custom-skills/`,
  báo chủ nhân một câu ngắn.
- **Không nạp thêm skill/plugin ngoài** cho tới khi có quyết mới
  (chủ nhân chốt 12/12/2026): cần thì nạp chọn lẻ sau rà soát an toàn,
  không cài nguyên kho lớn, cấm `codec-review`.
- **Một nguồn chuẩn cho từng loại sự thật:** quyết đã chốt ở biên bản
  phỏng vấn, trạng thái hiện tại ở mục trạng thái `~/MEMORY.md`, bài
  học vận hành ở `~/AGENTS.md`; docs nghiên cứu chỉ chứa bằng chứng.

Không cắt: tra cứu dữ liệu trước khi đề xuất, mẫu duyệt giao diện,
test hồi quy lỗi thật, test toàn bộ cuối, soát bug độc lập, đối chiếu
web trước bàn giao, kiểm chứng điện thoại thật, phản biện quyết định
khó đảo ngược, đọc diff tích hợp, kiểm APK cuối.
