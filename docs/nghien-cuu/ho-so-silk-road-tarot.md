# Hồ sơ nguồn gốc — Bộ Con đường Tơ lụa (Silk Road Tarot)

Ngày lập: 12/12/2026. Bộ áp vào app cùng ngày theo lệnh chủ nhân.

## Nguồn gốc

- Bộ do đội dự án sản xuất ngày 12/12/2026 (brief 78 lá, vẽ theo đợt,
  audit độc lập 2 lần, sửa 2 lá, đóng gói). Tên chính thức **Silk Road
  Tarot**, tên tiếng Việt **Con đường Tơ lụa Tarot**, do chủ nhân chốt
  12/12/2026 — theo tài liệu bàn giao trong gói
  (`tai-lieu/BAO-CAO-BAN-GIAO.md`, `AUDIT-LAN-2-TONG-HOP.md`,
  `BAO-CAO-SUA-2-LA.md`).
- Phong cách: bích họa Đôn Hoàng thời Đường làm trục, hoa văn
  Sogdian/Trung Á, khung lapis–vàng Ba Tư. Tên tiếng Anh in trên lá,
  nghĩa tiếng Việt kèm theo bộ.
- Tra cứu web 12/12/2026: các sản phẩm tên "Silk Road Tarot" trên mạng
  (bản 22 Major Arcana bán lẻ, Silk Road Oasis Tarot) là sản phẩm khác,
  không phải bộ này. Bộ này không có tác giả/nhà xuất bản bên thứ ba
  trong gói bàn giao.
- Ảnh khai báo **do AI tạo theo lệnh của chủ nhân dự án**, cùng cách khai
  báo với 2 bộ Việt Sơ Khai / Hàng Trống Thăng Long.

## Gói bàn giao và audit an toàn

- File chủ nhân gửi: `Silk_Road_Tarot_d__i_100_MB_0_6wba.zip`,
  96.321.957 byte, SHA-256
  `3ce2b8b9c2d86aa6d03d5b6b47da3f7a688de1931334464c7b9601464ece053e`.
- Audit tĩnh cách ly theo skill `audit-file-an-toan`: 247 mục, chỉ gồm
  238 WebP + 5 Markdown + 3 JSON + 1 CSV; không file thực thi/script/
  macro, không đường dẫn thoát thư mục, không bom nén (giải nén
  96.574.215 byte). Không chạy/cài bất cứ thứ gì trong gói.
- Cấu trúc gói: `master/` 1200×1800, `download/` 1024×1536,
  `bundle/` 640×960 (mỗi cỡ 78 lá + mặt sau), `deck.json`,
  `manifest.json/csv`, nghĩa tiếng Việt JSON/Markdown, tài liệu audit.
- Kiểm chứng ảnh bundle: 79/79 WebP 640×960, SHA-256 khớp `deck.json`.

## Áp vào app

- Chỉ đóng gói cỡ `bundle/` 640×960 như các bộ hiện có:
  `assets/tarot/decks/silk_road_tarot/` (manifest + meanings + mặt lưng
  + 78 lá), tổng khoảng 10,3 MB — app tăng tương ứng.
- Nghĩa tiếng Việt lấy từ `y-nghia-silk-road-tarot.json` trong gói,
  chuyển sang định dạng `meanings.json` của app; tên lá khớp thứ tự
  78 lá hiện có 78/78.
- Cỡ `master/` và `download/` không đóng gói vào app, giữ trong gói gốc
  của chủ nhân để in/tải riêng khi cần.
- Ghi công: màn Credits mục "Bộ bài Con đường Tơ lụa — Silk Road Tarot
  (ảnh do AI tạo)" + dòng trong `NOTICE.md`.

## Còn thiếu — chờ chủ nhân bổ sung

Cùng nhóm thông tin với 2 bộ Việt: công cụ AI tạo ảnh, điều khoản dịch
vụ của công cụ, ngày tạo từng đợt, file gốc/prompt, hậu kỳ, người viết
nghĩa lá. Chưa có các thông tin này trong gói bàn giao; không tự bịa.
