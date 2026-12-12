# Mẫu biểu tượng: mặt trời ở giữa bát quái

Vẽ ngày 12/12/2026 theo ý chủ nhân: mặt trời ở giữa, vòng bát quái bao quanh.
Quy trình skill logo-design: lưới 256, hình học phẳng ít màu, kiểm rõ 72/48px,
`svg_audit.py` điểm 81–89/100 (cảnh báo góc lệch là cạnh tia/quai xoay có chủ đích).

**Bát quái theo tiên thiên, Càn ở trên**, rồi Đoài–Ly–Chấn–Khôn–Cấn–Khảm–Tốn
theo chiều kim đồng hồ. Mỗi quẻ 3 hào xếp theo hướng bán kính (hào dưới gần tâm,
hào trên xa tâm), hào đứt có khe giữa.

![Xem trước 72/48px](xem-truoc-48-72px.png)

| Mẫu | Mô tả |
|---|---|
| 01-tron-do | Mặt trời tròn đỏ tia ngắn vàng, bát quái đỏ sẫm, nền kem giấy dó |
| 02-vang-co-mat | Mặt trời vàng có mặt (mắt nhắm, miệng cười, má hồng), bát quái vàng kim, nền chàm đêm |
| 03-moc-nua-vong | Mặt trời mọc nửa vòng trên sóng nước, bát quái đen trong vòng tròn, nền trắng |
| 04-xoay | Mặt trời xoáy cam–vàng, bát quái kem, nền xanh ngọc đậm |

Đề xuất chính: **mẫu 01 tròn đỏ** — tương phản rõ nhất ở 48px, đúng nghĩa mặt trời
giữa bát quái, màu kem/đỏ khác hẳn các đợt trước. Dự phòng mẫu 02 nếu muốn
thân thiện, mẫu 03 nếu muốn tối giản trắng đen.

Mỗi mẫu gồm PNG 512, SVG nguồn, lớp adaptive tiền cảnh (thu vùng an toàn 72%)
và hậu cảnh màu nền. Script vẽ lại: `ve_icon_mat_troi_bat_quai.py`
(PNG vẽ bằng PIL siêu mẫu 4×, SVG là nguồn tương đương).
Chưa thay icon app, chờ chủ nhân chọn mẫu.
