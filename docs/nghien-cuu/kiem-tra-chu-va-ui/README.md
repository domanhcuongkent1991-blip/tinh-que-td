# Kiểm tra chữ và độ dễ nhìn — trình chủ nhân duyệt (12/12/2026)

Căn cứ: lệnh chủ nhân 18:01 kèm ảnh chụp thật; nghiên cứu phiên Hỗ trợ
`~/workspace/your_files/chu-viet-va-de-nhin-tinh-que/BAO-CAO-TONG-HOP-2026-12-12.md`
(quy ước sentence case, legend hoa đầu mục, thang chữ nâng một nấc, chữ âm
lớn hơn bỏ thu nhỏ, ô lịch cao hơn, tương phản nhãn điều hướng đạt chuẩn);
rà chữ toàn app và nghiên cứu dễ nhìn trong thư mục này.

## Kết quả

- Rà 1.945 chuỗi hiển thị, khoảng 120–130 điểm cần sửa: hoa thường cùng
  vai trò ~45, thuật ngữ hai tên ~30, Anh/nội bộ ~25, còn lại dấu câu,
  chính tả biến thể, định dạng ngày/giờ, diễn đạt, nhãn dài.
  Chi tiết: `kiem-tra-chu.md`.
- Độ dễ nhìn: màu giấy dó đạt AA gần hết; gốc khó đọc là cỡ chữ nhỏ bị thu
  thêm. Đề xuất thang chữ nâng một nấc, chữ âm 12,5–13 bỏ thu nhỏ, ô lịch
  cao 58–60, chú thích hoa đầu mục tối đa 2 dòng, bỏ thẻ ngày chọn thừa,
  tiêu đề tháng đủ năm một hàng. Chi tiết: `nghien-cuu-de-nhin.md`.

## Ảnh mẫu trình duyệt

- `mau-man-lich.png` — màn Lịch: "Tháng 12 · 2026" đủ năm, chú thích
  "Hoàng đạo · Hắc đạo · Ngày lễ" hoa đầu mục, dòng trạng thái thay 2 viên
  thuốc trùng ý, chữ âm lớn hơn, ô cao hơn, không thẻ thừa dưới lịch.
- `mau-man-kinh-dich.png` — màn Kinh Dịch: nhãn/nút sentence case, nội dung
  luận giải cỡ lớn phân cấp rõ.
- Script vẽ lại: `ve-mau.py`.

Chưa sửa code chữ hàng loạt; chờ chủ nhân duyệt mẫu và quy ước.
