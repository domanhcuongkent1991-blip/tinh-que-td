# Mẫu biểu tượng app Tinh Quẻ — trình duyệt (chưa áp vào app)

> Ngày vẽ: 12/12/2026. Căn cứ: `docs/nghien-cuu/chuan-bi-phat-hanh.md` mục 3
> (nền tím đêm `#1E1B4B`/`#0F0F23`, hào quẻ vàng kim `#CA8A04`, đọc rõ ở
> kích thước nhỏ).
> **Trạng thái: chỉ là mẫu trình duyệt.** Chưa thay icon app, không đụng
> `android/app/src/main/res`, chưa commit/push.

## Nguồn gốc

Cả 3 mẫu **tự vẽ bằng code** Python/Pillow (Pillow 10.2.0 có sẵn trên máy,
không cài thêm thư viện, không dùng ảnh AI, không sao chép biểu tượng có sẵn).
Script vẽ: `ve_mau_icon.py` trong thư mục này — chạy `python3 ve_mau_icon.py`
là sinh lại toàn bộ ảnh. Vẽ ở độ phân giải gấp 4 rồi thu nhỏ để cạnh mịn.
Màu phụ dùng thêm: vàng sáng `#EAB308` cho sao điểm nhấn mẫu 3, tím vừa
`#312E81` cho nửa âm mẫu 2 (sáng hơn nền để tách khối).

## Ba mẫu

### Mẫu 1 — Quẻ 6 hào Địa Thiên Thái (`mau-1-512.png`)

6 hào vàng kim xếp dọc trên nền tím đêm bo góc: 3 hào dương (vạch liền) ở
dưới, 3 hào âm (vạch đứt) ở trên — quẻ Thái, nghĩa hanh thông, cân bằng
âm/dương. Đặc trưng Kinh Dịch nhất trong 3 mẫu. Ở 72px đọc rõ từng hào;
ở 48px vẫn phân biệt được khối đứt trên / liền dưới nhưng hào mảnh hơn hai
mẫu kia, nhìn xa hơi giống dòng chữ/danh sách.

### Mẫu 2 — Âm dương trong vòng tròn (`mau-2-512.png`)

Âm dương tối giản: nửa dương vàng kim, nửa âm tím vừa, hai chấm đảo màu,
viền vòng tròn vàng kim. Nhận diện tức thì kể cả ở 48px (cả hai chấm còn
thấy). Nhược điểm: biểu tượng âm dương rất phổ biến ở app phong thủy/tâm
linh nói chung, ít riêng cho Tinh Quẻ/Kinh Dịch; nửa tím tương phản với nền
thấp hơn vàng.

### Mẫu 3 — Bát quái Ly + sao (`mau-3-512.png`)

3 hào thật lớn, dày (liền–đứt–liền, quẻ đơn Ly — lửa/sáng) + sao 4 cánh
vàng sáng phía trên gợi chữ "Tinh". Ít chi tiết nhất nên **hào rõ nhất ở
48px**; sao ở 48px thu thành chấm sáng nhỏ, ở 72px thấy rõ hình sao.
Nhược điểm: chỉ là quẻ đơn 3 hào, không trọn vẹn như quẻ 6 hào mẫu 1.

## File trong thư mục

| File | Nội dung |
|---|---|
| `mau-1-512.png`, `mau-2-512.png`, `mau-3-512.png` | Ảnh trình duyệt 512×512, nền bo góc |
| `mau-N-foreground-512.png` | Lớp tiền cảnh adaptive icon: nền trong suốt, họa tiết nằm trong vùng an toàn ~62% ở giữa (không bị mặt nạ tròn/squircle của hãng máy cắt) |
| `mau-N-background-512.png` | Lớp hậu cảnh adaptive icon: nền tím đêm chuyển sắc `#1E1B4B` → `#0F0F23`, vuông đầy khung |
| `xem-truoc-kich-thuoc-nho.png` | 3 mẫu đặt cạnh nhau ở 48px/72px kích thước thật (nền sáng) + bản phóng to soi điểm ảnh (nền tối) |
| `ve_mau_icon.py` | Script tự vẽ toàn bộ ảnh trên |

Đã kiểm bằng mắt: bảng xem trước 48px/72px và ghép thử
foreground + background dưới mặt nạ tròn — cả 3 mẫu không bị cắt họa tiết.

## Đề xuất

**Mẫu 3 làm mẫu chính** nếu ưu tiên đọc rõ ở kích thước nhỏ + khác biệt:
hào dày rõ nhất ở 48px, sao gợi đúng tên "Tinh Quẻ", không lẫn với icon
danh sách/văn bản như nguy cơ của mẫu 1 ở kích thước bé.
**Mẫu 1** là phương án thay thế nếu muốn biểu tượng trọn quẻ 6 hào, đặc
trưng Kinh Dịch nhất (đúng hướng đề xuất ở mục 3 tài liệu chuẩn bị phát
hành). Mẫu 2 đẹp và rõ nhưng generic, xếp sau.

## Sau khi chủ nhân duyệt một mẫu (chưa làm)

1. Sinh bộ icon đầy đủ từ script: adaptive icon (`mipmap-anydpi-v26` +
   `ic_launcher.xml`, kèm lớp đơn sắc Android 13+), 5 kích thước mipmap dự
   phòng, bản tròn, ảnh 512×512 cho kho ứng dụng.
2. Đồng bộ splash + icon màn chào theo biểu tượng mới.
3. Kiểm trên điện thoại thật (màn hình chính, kích thước thật) trước khi chốt.
