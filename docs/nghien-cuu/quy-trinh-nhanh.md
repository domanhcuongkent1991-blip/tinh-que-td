# Quy trình nhanh Tinh Quẻ (chủ nhân duyệt 09/12/2026)

Áp dụng từ đợt sau đợt 2. Mục tiêu: giảm thời gian đợt nhiều module
(ước lượng 56 → 25–35 phút) mà giữ nguyên cổng chất lượng.

1. **Đóng băng brief trước khi giao:** tối đa 3 mục chính, module/file
   từng mục, quyết định đã chốt, ngoài phạm vi, test hồi quy bắt buộc,
   chỉ build một APK cuối. Yêu cầu mới giữa chừng vào đợt sau, trừ lỗi
   chặn/sai dữ liệu/bảo mật.
2. **Chia 2–3 làn song song theo vùng file:** mỗi làn chỉ sửa vùng của
   mình, file dùng chung chỉ một làn sở hữu. Không quá 3 làn sửa code.
3. **Test hẹp từng làn:** test hồi quy mục sửa + test module liên quan.
   Không test toàn bộ, không build trong lúc làm.
4. **Một người tích hợp:** đọc diff, analyze, test toàn bộ một lần,
   build một APK cuối, kiểm dung lượng/mã băm/chữ ký, bàn giao test
   một thể trên điện thoại thật.
5. **Đo thời gian từng công đoạn** mỗi đợt một dòng; đánh giá lại sau
   2–3 đợt.

Không cắt: test hồi quy lỗi thật, test toàn bộ cuối, kiểm chứng điện
thoại thật, đối chiếu dữ liệu đặc thù, phản biện quyết định khó đảo
ngược, đọc diff tích hợp, kiểm APK cuối.
