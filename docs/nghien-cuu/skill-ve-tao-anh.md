# Nghiên cứu skill vẽ/tạo ảnh cho biểu tượng và hình ảnh Tinh Quẻ (12/12/2026)

Chỉ nghiên cứu + đề xuất, chưa cài đặt gì. Quy tắc áp dụng: nạp chọn lẻ sau rà soát an toàn,
không cài nguyên kho lớn, cấm codec-review, chưa nạp skill ngoài trừ khi có lý do rõ.

## 1. Năng lực hiện tại

**Bằng chứng (đã kiểm trên máy):**
- `uxui_pro_max` (từ nextlevelbuilder/ui-ux-pro-max-skill, MIT): tra cứu style/bảng màu/font/icon,
  quy trình mẫu duyệt + kiểm chứng. Phần lõi đã rà soát an toàn 21/11/2026. Skill anh em `design`
  (logo 55 style, icon 15 style, tạo ảnh Gemini/Atlas/MuAPI) **chưa nạp** — ghi chú trong skill
  hiện tại nói rõ script tạo ảnh/logo chỉ dùng khi có key riêng và chủ nhân đồng ý.
- Công cụ tạo/sửa ảnh của Muse: tạo ảnh mới, sửa ảnh, icon vuông — không cần key ngoài.
- Đội đã vẽ 3 mẫu icon bằng script (`docs/nghien-cuu/mau-icon/ve_mau_icon.py`), xuất 512px +
  lớp tiền cảnh/hậu cảnh adaptive + ảnh xem trước 48/72px. Chủ nhân chưa chọn, yêu cầu vẽ 10 mẫu.
- Kho skill hiện 46 skill, đã dọn trùng lặp; chưa có skill chuyên logo/icon, chưa có
  `flutter_launcher_icons` trong pubspec.

**Nhận định — thiếu gì:**
- Thiếu quy trình thiết kế logo/icon bài bản: lưới dựng hình, kiểm tra kích thước nhỏ,
  xuất SVG + nhiều kích thước, kiểm tương phản/một màu. Hiện đội tự chế bằng script từng lần.
- Thẩm mỹ/nhất quán phong cách: công cụ tạo ảnh mạnh về ý tưởng nhưng icon cuối cần vector
  sạch, nét đều, đọc được ở 48px — ảnh AI thô thường phải vẽ lại vector.
- Adaptive icon + xuất mipmap nhiều kích thước: làm tay được nhưng dễ sai safe-zone;
  package chuyên dụng giảm lỗi.
- Prompt tạo ảnh: chưa có thư viện prompt/mẫu phong cách riêng cho Tinh Quẻ (hào quẻ,
  bát quái, thư pháp, la bàn...) nên mỗi lần vẽ lại từ đầu, khó nhất quán giữa các đợt.

## 2. Ứng viên bên ngoài

### Nhóm A — Skill thiết kế logo/icon

| Ứng viên | Giấy phép | Phổ biến/cập nhật | Nội dung chính | Rủi ro | Nạp chọn lẻ |
|---|---|---|---|---|---|
| kaankiziltug/logo-design-skill | MIT (trừ thư viện logo mẫu là nhãn hiệu chủ sở hữu, chỉ tham khảo) | ~7.900–8.600 sao, đẩy cuối 07/12/2026 | Quy trình brief → SVG sản xuất, script Python không dependency, kiểm hình học, xuất icon, brand guideline | Thư viện 1.400+ SVG nhãn hiệu — phải loại bỏ khi nạp; script cần rà soát trước khi chạy | Được: chỉ lấy `skills/logo-design/`, bỏ `assets/library/` |
| mia-cx/skills — logo-design | CC0-1.0 | Nhỏ (3–4 sao), sửa ~18 ngày trước | Dựng logo từ lưới hình học, script Node 0 dependency, proof ở 64/32/16px trắng/đen | Ít người dùng, chưa kiểm chứng rộng; script Node cần rà soát | Được: 6 file, rất nhẹ |
| nextlevelbuilder `design` (anh em uxui_pro_max) | MIT | Cùng repo đã nạp một phần | Logo 55 style, icon 15 style SVG, tạo ảnh qua Gemini/Atlas/MuAPI | Cần API key ngoài + gửi prompt ra dịch vụ ngoài; trùng một phần uxui_pro_max | Được nhưng chỉ nên lấy phần tra cứu style, không lấy script gọi API |
| ReScienceLab logo-creator | Apache-2.0 | ~1.958 sao pack, cập nhật gần | Tạo logo bằng AI, 20 biến thể, xóa nền, xuất SVG | Bắt buộc 3 API key ngoài (Gemini, remove.bg, Recraft) + skill phụ nanobanana — gửi dữ liệu ra ngoài, tốn phí | Không khuyến nghị |
| neonwatty/logo-designer-skill | MIT | Nhỏ | Tạo/tinh chỉnh logo SVG qua vòng lặp | Ít thông tin kiểm chứng | Được nhưng yếu hơn 2 ứng viên đầu |

### Nhóm B — Skill prompt tạo ảnh AI

| Ứng viên | Giấy phép | Nội dung | Nhận định |
|---|---|---|---|
| calesthio/generative-media-skills | MIT | 150+ skill media (ảnh/video/audio) | Kho lớn — trái quy tắc không cài nguyên kho; chỉ đáng mượn ý từng skill lẻ nếu thật cần |
| Sugamdeol/UltraReal-Prompt-Architect | MIT | Prompt ảnh chân thực kiểu nhiếp ảnh | Lệch nhu cầu icon/logo phẳng |
| AlbertAZ1992/albert-imagebook | MIT | 24 phong cách biến ảnh thành tranh | Hợp minh họa, không hợp icon; cần Node 22 + ImageMagick |
| MixMatter / mono-color-skill | MIT | Phong cách in ấn biên tập | Phong cách hẹp, không phải nhu cầu hiện tại |

### Nhóm C — Bộ icon vector giấy phép mở (cho icon trong app, không phải logo)

- **Tabler Icons** — MIT, ~5.491 outline + 1.054 filled, ~21.500–22.500 sao, cập nhật liên tục.
- **Lucide** — ISC (một phần MIT), ~2.098 icon, ~25.300 sao, phát hành dày.
- **Phosphor** — MIT, 1.512 icon × 6 độ đậm, có package Flutter chính thức, nhưng ít icon mới từ 2024.
Nhận định: chỉ cần khi app thiếu icon UI đồng bộ; lấy từng SVG lẻ + ghi công trong Credits,
không nạp cả bộ vào kho skill.

### Nhóm D — Công cụ sinh adaptive icon

- **flutter_launcher_icons** — MIT, ~2.119 sao, bản 0.14.4 (06/2025), publisher fluttercommunity.dev.
  Sinh mipmap + adaptive foreground/background/monochrome từ 1 ảnh nguồn, hỗ trợ flavor.
  Đây là dev_dependency chạy lúc build, không phải skill; rủi ro thấp, cần rà soát như mọi package.
  Lưu ý máy build offline: phải nạp vào kho local-maven trước khi dùng.

## 3. Kết luận và đề xuất

**Có cần nạp thêm không: có, nhưng chỉ 1 skill chọn lẻ + 1 package dev, không nạp kho lớn.**

1. **Nạp trước (đề xuất chính): `kaankiziltug/logo-design-skill`** — chỉ thư mục
   `skills/logo-design/`, loại bỏ thư viện SVG nhãn hiệu, rà soát script Python trước khi chạy,
   ghim commit. Lý do: đúng chỗ thiếu nhất (quy trình logo/icon bài bản, SVG sản xuất,
   kiểm kích thước nhỏ), giấy phép MIT rõ, không cần API key, không gửi dữ liệu ra ngoài.
   Phương án nhẹ thay thế: `mia-cx/logo-design` (CC0, 6 file) nếu muốn tối giản.
2. **Khi áp icon đã duyệt: thêm `flutter_launcher_icons`** (dev_dependency, MIT) để sinh
   adaptive icon/mipmap đúng chuẩn thay làm tay; nạp offline vào local-maven, rà soát trước.
3. **Không nạp:** ReScienceLab logo-creator (3 API key ngoài), generative-media-skills nguyên kho
   (150+ skill), các skill prompt ảnh chân thực/biên tập (lệch nhu cầu), skill `design` phần gọi API.
4. **Quy trình thay thế bằng công cụ hiện có** (kể cả khi chưa nạp gì): uxui_pro_max chọn
   style/bảng màu → công cụ tạo ảnh Muse phác thảo 10 hướng → chọn 1–2 hướng vẽ lại vector
   bằng script (lưới hình học, một màu kiểm tra) → xuất 512px + adaptive 2 lớp + xem trước
   48/72px → chủ nhân duyệt mẫu → áp icon + ghi công nguồn cảm hứng/tài sản nếu có.
   Viết prompt mẫu phong cách Tinh Quẻ lưu trong repo để các đợt sau nhất quán (luật 3 lần
   thành skill nội bộ nếu lặp lại).

## 4. Giới hạn tra cứu

- Số sao/cập nhật lấy từ kết quả tìm kiếm web ngày 12/12/2026, có thể lệch thực tế tại thời điểm nạp.
- Chưa clone/rà soát mã nguồn ứng viên nào; kết luận an toàn chỉ ở mức giấy phép + mô tả công khai.
  Trước khi nạp phải rà soát script thật như đã làm với uxui_pro_max.
- Chưa kiểm chứng chất lượng đầu ra của skill ứng viên trên bài toán icon Tinh Quẻ cụ thể.

## Việc cần chủ nhân quyết (gom một lần)

1. Duyệt nạp chọn lẻ logo-design-skill (bỏ thư viện nhãn hiệu) hay bản nhẹ mia-cx CC0, hay chưa nạp.
2. Duyệt thêm flutter_launcher_icons khi áp icon đã chọn.
3. 10 mẫu icon đang vẽ: chọn hướng sau khi xem, đội vẽ lại vector theo quy trình trên.
