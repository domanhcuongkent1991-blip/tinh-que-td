# Nghiên cứu repo GitHub liên quan — Tinh Quẻ

> **Thời điểm tra cứu: 09/12/2026** (trang repo được đọc lúc ~05:00 UTC cùng ngày).
> Mọi số sao/fork/commit dưới đây là số tại thời điểm đó, sẽ thay đổi.
> Phạm vi: **chỉ nghiên cứu đọc** — tìm qua web search, đọc trang repo/README.
> Không cài, không clone, không chạy code lạ, không sửa `lib/`, không đẩy GitHub.
> Rà soát an toàn ở mức đọc theo tinh thần skill `repo_security_audit`:
> giấy phép, bảo trì, sao/fork, phụ thuộc, script cài đặt, rủi ro áp dụng.
> **Chưa làm** (ngoài phạm vi đọc): kiểm lỗ hổng đã biết qua OSV/GitHub Advisory,
> đọc toàn bộ mã nguồn, kiểm checksum bản phát hành. Kết luận dưới đây vì vậy
> là đánh giá rủi ro ban đầu, không phải chứng nhận an toàn.

## 1. App đang dùng gì (đối chiếu)

Từ `pubspec.yaml` + `pubspec.lock` của repo `tinh-que-td` ngày 09/12/2026:

| Hạng mục | Đang dùng | Phiên bản khóa | Ghi chú trong code |
|---|---|---|---|
| Engine Tử Vi | `ziwei_core` (pub.dev) | 1.1.0 (kéo `ephemeris_lite` 1.1.0) | Thuần Dart, MPL-2.0; app phủ lớp quy tắc Việt (`lib/tuvi/logic/quy_tac_viet.dart`), tự an 12 sao engine không có |
| Âm lịch VN | `vnlunar` (pub.dev) | 1.2.0 | BSD-3-Clause (theo màn Nguồn dữ liệu trong app); thuật toán gốc Hồ Ngọc Đức, múi +7, dùng cho Mai Hoa và đầu vào Tử Vi |
| Kinh Dịch / Mai Hoa | Tự viết (`lib/kinhdich/logic/mai_hoa.dart`) + dữ liệu JSON trong `assets/data/kinh_dich/` | — | Nội dung Ngô Tất Tố (public domain) + các nguồn đã khai trong màn Nguồn dữ liệu |
| Tarot | Tự viết + `assets/data/tarot/laconthe_78_vi.json` (nghĩa tự viết), bộ RWS 1910 public domain | — | Không phụ thuộc thư viện Tarot ngoài |

Lưu ý đối chiếu: màn Nguồn dữ liệu trong app (`data_credits_page.dart`, 9 mục)
**chưa có mục cho `ziwei_core`** dù đây là engine Tử Vi đang chạy thật — nên bổ
sung khi có đợt sửa code (tài liệu này không sửa code).

Hai nguồn Kinh Dịch app đã dùng mà chính app đã tự gắn cờ rủi ro giấy phép,
giữ nguyên cảnh báo đó khi cân nhắc phát hành công khai/thương mại:

- `tinix-bazi-pro` (GitHub): không có LICENSE — app ghi "chỉ dùng cho bản cá nhân".
- `iching-wilhelm-dataset` (GitHub): MIT cho phần đóng gói, nhưng text
  Wilhelm–Baynes 1950 còn bản quyền — app ghi "chỉ dùng cho bản cá nhân".

## 2. Bảng tổng hợp repo — giấy phép — bảo trì — rủi ro — khuyến nghị

Khuyến nghị dùng ba mức: **Dùng** (đưa vào app được, kèm điều kiện ghi rõ),
**Tham khảo** (đọc để đối chiếu thuật toán/dữ liệu, không đưa code/dữ liệu vào
app), **Không dùng** (không đưa vào app ở dạng hiện tại).

### 2.1 Tử Vi (lập lá số) + âm lịch

| Repo | Giấy phép | Bảo trì / quy mô (09/12/2026) | Rủi ro chính | Khuyến nghị |
|---|---|---|---|---|
| `ziwei_core` trên pub.dev (publisher `redsc1.com`); **không tìm thấy repo GitHub công khai trong lượt tra này** | MPL-2.0 (bản 1.x viết lại, chuyển thể từ `ziwei-lite`; bản cũ 0.13.x là MIT) | 1.1.0 là bản mới nhất, phát hành ~09/2026; 22 phiên bản từ 02/2026; 120/160 pub points, ~649 lượt tải (số pub.dev tại lúc tra) | Cộng đồng rất nhỏ (1 like), một nhà xuất bản duy nhất giữ cả `ephemeris_lite`/`bazi_core` — rủi ro "một người" cao; API từng thay đổi phá vỡ ở mốc 1.0; MPL-2.0 là copyleft mức file (sửa file của thư viện thì phải mở mã phần sửa) — app hiện chỉ *dùng* qua pub.dev, không sửa file thư viện, nên không vướng; không có repo GitHub để rà soát CI/SECURITY.md | **Dùng tiếp** (đã tích hợp, có lớp quy tắc Việt + fixture đối chiếu). Ghim phiên bản như hiện tại, nâng cấp phải chạy lại fixture lá số. Bổ sung mục ghi nguồn trong app |
| [SylarLong/iztro](https://github.com/sylarLong/iztro) (TypeScript/JS) | MIT | 4.533 sao, 724 fork, 745 commit, 43 release; tạo 2023-07-27; có `SECURITY.md`, `yarn.lock`, CI/codecov; bản 2.6.x cuối 2026 theo kết quả tìm kiếm | Không phải Dart — đưa vào Flutter phải port hoặc chạy JS, chi phí cao; README nay đẩy mạnh dịch vụ AI trả phí qua API key (phần đó không liên quan thư viện mở, nhưng tuyệt đối không nhúng key vào app); lịch âm theo lối Trung, không phải âm lịch VN | **Tham khảo** — chuẩn đối chiếu thuật toán an sao/tứ hóa và bộ test; không thay `ziwei_core` |
| [Nhat-Nguyet/nhatnguyet-lunar-ziwei-bazi-numerology](https://github.com/Nhat-Nguyet/nhatnguyet-lunar-ziwei-bazi-numerology) (JS + Python) | Mã MIT; dữ liệu CC BY 4.0, dữ liệu luận giải (readings/knowledge) **CC BY-NC 4.0 phi thương mại** (có file `DATA-LICENSE` riêng) | 39 sao, 28 fork, 23 commit, 4 release; tạo 2026-11-19 (rất mới); có `SECURITY.md`; tuyên bố 17.291 vector kiểm tra dùng chung, đối chiếu NASA/IMCCE 1900–2100, âm lịch theo quốc gia gồm VN, kết quả tiếng Việt | Repo mới ~3 tuần tuổi tại lúc tra, ít commit — độ chín chưa chứng minh qua thời gian; không có bản Dart; phần dữ liệu luận giải phi thương mại — app đã dùng `nhatnguyet/ziwei-knowledge` (CC BY-NC) cho diễn giải offline nên ràng buộc này **đã tồn tại sẵn** trong app | **Tham khảo mạnh / dùng dữ liệu có điều kiện** — nguồn đối chiếu tốt nhất cho lối Việt + âm lịch VN (app đã dùng làm vector/fixture). Chỉ lấy phần CC BY 4.0 nếu muốn thương mại; phần CC BY-NC giữ nguyên giới hạn phi thương mại |
| [Renhuai123/ziwei-doushu](https://github.com/Renhuai123/ziwei-doushu) (TypeScript/Next.js) | Mã MIT; dataset CC BY 4.0; nguyên văn bài giảng trong `docs/tianji-ziwei/` là CC BY-NC-SA 4.0 (phi thương mại) | 21.033 sao, 4.094 fork, 158 commit; tạo 2026-05-01; README cập nhật 2026-12-06; có `package-lock.json`, CI | Là ứng dụng web Next.js + dataset diễn giải khổng lồ (v4.0: 674.976 lá số, giải nén 56,6 GB) — không phải thư viện nhúng được vào Flutter; phần lõi luận giải thật (`db-analysis.ts`) là placeholder, bản mở không chứa; trộn nhiều giấy phép trong một repo, dễ lấy nhầm phần phi thương mại; sao tăng rất nhanh trong thời gian ngắn nên sao không phản ánh độ chín | **Tham khảo** (cách tổ chức格局/kiến thức, đối chiếu thuật toán). **Không dùng** dataset/nguyên văn bài giảng vào app |
| [nguyen703/vnlunar](https://github.com/nguyen703/vnlunar/blob/HEAD/README.md) (Dart, gói `vnlunar` trên pub.dev) | BSD-3-Clause (theo khai báo trong app; trang README đọc được không hiển thị file LICENSE để đối chiếu độc lập) | pub.dev: 1.2.0 cập nhật 2026-09-30, 160/160 pub points, ~432 lượt tải, 9 like; hỗ trợ 1800–2199, tháng nhuận | Cộng đồng nhỏ, một tác giả; phạm vi hẹp (chỉ đổi lịch) nên rủi ro thấp; thuật toán gốc Hồ Ngọc Đức là chuẩn âm lịch VN được dùng rộng rãi | **Dùng tiếp** — đúng nhu cầu âm lịch VN múi +7, thuần Dart, không phụ thuộc ngoài. Không có lý do đổi sang thư viện lịch Trung Quốc (lệch ngày ở một số mốc Tết/tháng) |

### 2.2 Kinh Dịch — Mai Hoa Dịch Số

| Repo | Giấy phép | Bảo trì / quy mô (09/12/2026) | Rủi ro chính | Khuyến nghị |
|---|---|---|---|---|
| [manpoai/ask-yi-i-ching](https://github.com/manpoai/ask-yi-i-ching) (dữ liệu JSON/CSV, Trung–Anh) | CC BY 4.0 cho bản dịch (GitHub hiển thị "Other/NOASSERTION" vì giấy phép không phải mẫu chuẩn — phải đọc README/LICENSE trong repo); dùng thương mại được, ghi nguồn | 2 sao, 0 fork, 4 commit, 1 release; tạo 2026-11-19; chỉ có thư mục `data/` + README/LICENSE/CITATION — **không có script cài đặt** | Rất mới, gần như chưa có cộng đồng kiểm chứng; chỉ có kinh văn gốc (64 quẻ, 450 đoạn), không có Thập Dực/tượng truyện, không có tiếng Việt; bản dịch Anh là của tác giả repo, chất lượng chưa được đối chiếu độc lập trong lượt này | **Tham khảo / dùng dữ liệu có điều kiện** — an toàn về mặt kỹ thuật (chỉ là file dữ liệu tĩnh) và sạch giấy phép thương mại nếu cần bản Hán văn + Anh văn đối chiếu; không thay nội dung Ngô Tất Tố tiếng Việt hiện có |
| [Johnson-Jia/liuyao-divination](https://github.com/Johnson-Jia/liuyao-divination) (Python, Lục Hào/nạp giáp) | MIT | 14 sao, 6 fork, 30 commit, 0 release; tạo 2026-07-17; có `pyproject.toml`, thư mục `tests/` với ca kiểm chứng cổ điển, `data/zhouyi.json` (nguyên văn công cộng) | Là kỹ năng cho AI agent + engine Python, không phải Dart; mới, ít người dùng; phương pháp Lục Hào (nạp giáp, lục thân, thế ứng) khác Mai Hoa app đang làm — lấy về là thêm một hệ luận giải mới, không phải sửa lỗi hệ cũ | **Tham khảo** nếu sau này app mở thêm Lục Hào; không đưa code Python vào app |
| `muyen/meihua-yishu` (kỹ năng AI Mai Hoa; biết qua kết quả tìm kiếm, **chưa mở trực tiếp trang repo trong lượt này**) | CC BY-NC-SA 4.0 (phi thương mại, chia sẻ tương tự) theo trang giới thiệu | Không ghi số sao/fork vì chưa đọc trực tiếp repo | Giấy phép phi thương mại + share-alike — vướng nếu app thương mại hóa; dạng kỹ năng AI (SKILL.md) chứ không phải thư viện lập trình | **Không dùng** trong app; chỉ đọc tham khảo cách trình bày phương pháp nếu cần, và không sao chép nội dung vào app |
| Dữ liệu 64 quẻ của Nhật Nguyệt (`nhatnguyet.org/du-lieu`, cùng hệ với repo ở mục 2.1) | CC BY 4.0 (bảng 64 quẻ: tên Việt, tên Hán, thượng/hạ quái, tượng quẻ; phiên bản dữ liệu 1.1.2 tại lúc tra) | Cùng dự án Nhat-Nguyet ở trên | App đã dùng nguồn này (khai CC BY 4.0 trong màn Nguồn dữ liệu) — rủi ro chính là dự án còn mới, nên ghim phiên bản dữ liệu đã lấy thay vì tự động cập nhật | **Dùng tiếp** phần CC BY 4.0 như hiện tại, ghi nguồn đầy đủ |

Nhận xét chung mảng Kinh Dịch/Mai Hoa: **không tìm thấy thư viện Dart/Flutter
nào đáng kể cho Mai Hoa Dịch Số** trong lượt tra này. Logic Mai Hoa của app
(tự viết, dựa trên âm lịch `vnlunar`) là hướng đúng; các repo trên chỉ có giá
trị đối chiếu dữ liệu/phương pháp. Các SDK API trả phí xuất hiện trong kết quả
tìm kiếm (kiểu `vedika_sdk`, `roxyapi` trên pub.dev) là client gọi dịch vụ
ngoài bằng API key — **không khuyến nghị**: phá vỡ tính offline của app, thêm
chi phí/rủi ro lộ key nhúng trong app, và không kiểm chứng được thuật toán.

### 2.3 Tarot

| Repo | Giấy phép | Bảo trì / quy mô (09/12/2026) | Rủi ro chính | Khuyến nghị |
|---|---|---|---|---|
| [ekelen/tarot-api](https://github.com/ekelen/tarot-api) (Node.js REST API + JSON) | **Không thấy file LICENSE ở thư mục gốc** trong danh sách file đọc được — mặc định là giữ mọi quyền, dù README mời lấy file JSON dùng cho dự án riêng | 416 sao, 117 fork, 71 commit; tạo 2018-02-12; cập nhật README gần nhất 2023-12-19; không thấy lockfile trong danh sách gốc; có thư mục `scraper` | Thiếu giấy phép rõ ràng là rủi ro pháp lý lớn nhất; nội dung parse từ *The Pictorial Key to the Tarot* của A. E. Waite (1911, bản gốc công cộng) nhưng phần đóng gói/biên tập của repo không có giấy phép; code Node cũ (yêu cầu Node ≥10), không liên quan Flutter; gọi API ngoài `tarotapi.dev` thì phụ thuộc máy chủ bên thứ ba | **Không dùng** dữ liệu/code vào app khi chưa có giấy phép rõ; chỉ tham khảo cấu trúc JSON. Không gọi API ngoài trong app offline |
| [Tarotoo-com/tarotoo-tarot-dataset](https://github.com/tarotoo-com/tarotoo-tarot-dataset/blob/HEAD/README.md) (dataset 78 lá JSON/JSONL/CSV + gói npm/PyPI) | MIT (kể cả dùng thương mại; ghi nguồn được khuyến khích) | Có CI kiểm chứng (badge validate), DOI Zenodo, bản 2.0.0; số sao/fork **không đọc được** trong lượt này vì chỉ mở được trang README, không mở trang chính repo | Nội dung nghĩa lá bài do AI sinh rồi biên tập lại (repo tự khai) — chất lượng/lối luận chưa đối chiếu với nguồn cổ điển ngoài tuyên bố của repo; tiếng Anh, trong khi app đã có nghĩa 78 lá tiếng Việt tự viết; có `scripts/build.py` và gói npm/PyPI — nếu dùng chỉ lấy file `data/cards.json` tĩnh, không chạy script/gói của họ | **Tham khảo** để đối chiếu trường dữ liệu (keywords, yes/no, nguyên tố, chiêm tinh) khi mở rộng tính năng; không thay bộ nghĩa tiếng Việt hiện có |
| `TaroSchenker/tarot-card-data` (dataset 78 lá + ảnh RWS 1909; biết qua bài giới thiệu, **chưa mở trực tiếp trang repo trong lượt này**) | Dữ liệu CC BY 4.0, ảnh public domain (theo bài giới thiệu) | Không ghi số sao/fork vì chưa đọc trực tiếp repo | Chưa rà soát trực tiếp repo/LICENSE; nghĩa lá bài rất ngắn (một câu), tiếng Anh | **Tham khảo**; muốn dùng phải mở repo kiểm LICENSE trước, và app đã có bộ RWS public domain riêng nên giá trị cộng thêm thấp |

Nhận xét chung mảng Tarot: app đã tự chủ dữ liệu (nghĩa tiếng Việt tự viết +
ảnh RWS 1910 public domain) — đây là vị thế sạch nhất về giấy phép. Không repo
nào ở trên cho lợi thế đủ lớn để thay thế; giá trị của chúng là đối chiếu cấu
trúc dữ liệu và bổ sung trường thông tin (yes/no, nguyên tố) nếu cần.

## 3. Script cài đặt / phụ thuộc — điểm đã nhìn thấy ở mức đọc

- **Không repo nào trong bảng yêu cầu chạy script cài đặt lạ** để lấy phần có
  giá trị cho Tinh Quẻ: phần dùng được đều là file dữ liệu tĩnh (JSON/CSV)
  hoặc thư viện qua pub.dev. Đây là cách lấy an toàn nhất: chỉ lấy file dữ
  liệu, kiểm tra nội dung, không chạy `npm install`/`pip install`/script build
  của repo lạ trên máy làm việc.
- `iztro` có `yarn.lock` + `SECURITY.md`; `Renhuai123/ziwei-doushu` có
  `package-lock.json` nhưng kéo theo cả stack Next.js và `.env.example`
  (biến môi trường/API key cho phần AI) — thêm một lý do chỉ tham khảo.
- `ekelen/tarot-api` không thấy lockfile ở gốc và có thư mục `scraper` —
  không chạy phần này.
- `Tarotoo-com/tarotoo-tarot-dataset` có `scripts/build.py` sinh lại dữ liệu
  và gói npm/PyPI kèm MCP server chạy qua `npx` — không cần và không nên chạy;
  chỉ đọc `data/cards.json` nếu đối chiếu.
- `ziwei_core`/`vnlunar` qua pub.dev: phụ thuộc duy nhất đáng kể là
  `ephemeris_lite` (cùng nhà xuất bản với `ziwei_core`). Rủi ro chuỗi cung ứng
  nằm ở việc một nhà xuất bản giữ cả hai gói — giảm thiểu bằng ghim phiên bản
  trong `pubspec.lock` (đã có) và chạy lại test fixture khi nâng cấp.

## 4. Kết luận và đề xuất

1. **Giữ nguyên kiến trúc hiện tại**: `ziwei_core` 1.1.0 + lớp quy tắc Việt,
   `vnlunar` 1.2.0, Mai Hoa tự viết, Tarot tự chủ dữ liệu. Không repo nào
   trong lượt tra này đủ tốt để thay thế một thành phần đang chạy.
2. **Nguồn đối chiếu chính nên là Nhat-Nguyet** (lối Việt, âm lịch VN, vector
   kiểm tra) và **iztro** (chuẩn thuật toán Tử Vi phổ biến nhất) — ở vai trò
   tham khảo/fixture, không nhúng code JS/Python vào Flutter.
3. **Rủi ro giấy phép lớn nhất của app hiện nay không nằm ở repo mới** mà ở
   phần đã dùng: dữ liệu luận giải CC BY-NC 4.0 (nhatnguyet ziwei-knowledge)
   và hai nguồn Kinh Dịch tự gắn cờ "chỉ bản cá nhân" (`tinix-bazi-pro` không
   LICENSE, text Wilhelm–Baynes còn bản quyền). Nếu app chuyển sang phát hành
   công khai/thương mại, phải xử lý ba điểm này trước tiên.
4. Bổ sung `ziwei_core` (MPL-2.0) và `ephemeris_lite` vào màn Nguồn dữ liệu
   trong đợt sửa code tới.
5. Nếu sau này cân nhắc đưa bất kỳ repo/dataset nào ở trên vào app thật, cần
   một lượt rà soát sâu riêng cho đúng phiên bản sẽ dùng (đọc LICENSE gốc,
   kiểm lỗ hổng đã biết, quét file dữ liệu) trước khi tích hợp — tài liệu này
   chỉ là vòng sàng lọc ban đầu ngày 09/12/2026.

## 5. Nguồn đã đọc

- Trang repo/README: SylarLong/iztro; Nhat-Nguyet/nhatnguyet-lunar-ziwei-bazi-numerology;
  Renhuai123/ziwei-doushu; nguyen703/vnlunar (README); manpoai/ask-yi-i-ching;
  Johnson-Jia/liuyao-divination; ekelen/tarot-api;
  Tarotoo-com/tarotoo-tarot-dataset (README).
- pub.dev: trang phiên bản/điểm của `ziwei_core`, trang gói/điểm của `vnlunar`.
- Trong repo app: `pubspec.yaml`, `pubspec.lock`, `README.md`,
  `lib/core/data_credits/data_credits_page.dart`, cấu trúc `lib/kinhdich/`,
  `lib/tuvi/`, `lib/tarot/`.
- Chưa mở trực tiếp (chỉ biết qua kết quả tìm kiếm, đã ghi rõ trong bảng):
  `muyen/meihua-yishu`, `TaroSchenker/tarot-card-data`.
