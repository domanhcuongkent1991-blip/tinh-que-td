# Mẫu biểu tượng: cây + bát quái phía sau

Ý chủ nhân (12/12/2026): hình cái cây, phía sau cái cây là bát quái.
Vẽ theo quy trình skill `logo-design`: brief → lưới 256 → hình học phẳng
ít màu → kiểm kích thước nhỏ 72/48px + `svg_audit.py` (81–90/100).
Bát quái theo tiên thiên (Càn trên, Đoài–Ly–Chấn–Khôn–Cấn–Khảm–Tốn
theo chiều kim đồng hồ), mỗi quẻ 3 hào, hào đứt có khe giữa.

![Xem trước 72/48px](xem-truoc-48-72px.png)

| Mẫu | Kiểu cây | Cách đặt bát quái | Bảng màu |
|---|---|---|---|
| 01 cổ thụ | Tán tròn nhiều lớp, thân nâu | Vòng bát quái vàng kim sau tán + vòng tròn mảnh | Chàm đêm / vàng kim / xanh lá |
| 02 bonsai | Bonsai 3 tầng tán, chậu đất nung | Bát quái vàng mờ làm nền, tâm tròn nhạt | Giấy dó / vàng / đất nung |
| 03 liễu | Liễu rủ hai bên, thân mảnh | Vòng bát quái kem quanh thân | Xanh ngọc đậm / kem / xanh lá sáng |
| 04 hình học | Tán tròn tối giản, khoét lỗ sáng, rễ 3 nhánh | Vòng bát quái đen đậm | Vàng nghệ / đen than / xanh lá |

Đề xuất chính: **mẫu 01 cổ thụ** — cây và vòng bát quái đều rõ ở 48px,
tương phản cao, đúng nghĩa "cây trước, bát quái sau". Dự phòng: mẫu 04
nếu muốn tối giản hiện đại, mẫu 02 nếu muốn cảm giác giấy dó truyền thống.

Mỗi mẫu gồm: `mau-XX-512.png`, `mau-XX.svg` (nguồn vector tương đương),
`mau-XX-foreground.png` (lớp tiền cảnh adaptive, thu 72% vào vùng an toàn),
`mau-XX-background.png` (lớp hậu cảnh màu nền). PNG vẽ bằng PIL siêu mẫu
4× từ cùng danh sách hình học sinh SVG (`ve_icon_cay_bat_quai.py`).

Chưa thay icon app — chờ chủ nhân chọn mẫu.
