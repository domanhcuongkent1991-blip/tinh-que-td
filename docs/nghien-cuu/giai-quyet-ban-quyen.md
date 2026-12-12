# Giải quyết vấn đề bản quyền — app Tinh Quẻ

> Ngày lập: 12/12/2026. Chỉ nghiên cứu, KHÔNG sửa code/dữ liệu, không push GitHub,
> không liên hệ ai bên ngoài.
>
> **Đây không phải tư vấn pháp lý.** Tài liệu này tóm tắt giấy phép công khai và
> đối chiếu thực tế trong repo; trước khi phát hành công khai/thương mại vẫn cần
> luật sư sở hữu trí tuệ rà lại, nhất là các mục ghi **[CẦN LUẬT SƯ]**.
>
> Nhãn độ tin cậy (theo quy ước tài liệu Tinh Quẻ):
> - **[ĐÃ XÁC MINH]** — kiểm trực tiếp trên code/dữ liệu trong repo ngày 12/12/2026,
>   hoặc đọc trực tiếp trang giấy phép gốc.
> - **[TỔNG HỢP]** — tóm tắt điều khoản giấy phép công khai / kiến thức phổ biến;
>   chưa đối chiếu từng điều khoản với văn bản luật.
> - **[CHƯA XÁC MINH]** — không tìm thấy bằng chứng trong repo hoặc nguồn công khai
>   trong lượt này; cần chủ nhân hoặc bên liên quan xác nhận.

## 0. Kết luận nhanh (đọc trước)

1. **Hướng phi thương mại đã được chủ nhân chốt** (phỏng vấn Kỳ Môn 11/12/2026 câu 11,
   17:09). Với hướng này, app **đủ điều kiện phát hành công khai miễn phí** sau khi
   làm xong các việc P0 ở mục 4 — không cần xin phép hay viết lại dữ liệu lớn.
   Mọi phương án thương mại đều là việc riêng, tốn tiền/công lớn, xem mục 3.5.
2. **Rủi ro lớn nhất không phải là code mà là 3 khối nội dung:**
   (a) diễn giải Tử Vi 2.016 mục CC BY-NC 4.0 — chặn thương mại toàn app khi còn
   đóng gói trong app; (b) `giaiThuong` Kinh Dịch — bản dịch tiếng Việt của chủ nhân
   nhưng phái sinh từ Wilhelm–Baynes còn bản quyền (~2046 Mỹ / hết 2047 đời+70),
   **đang nằm công khai trên GitHub** (`translations/que_64_giai_thuong_vi.json`);
   (c) tên bộ bài "Rider–Waite 1910" — ảnh gốc public domain nhưng **tên là nhãn hiệu
   đã đăng ký của U.S. Games Systems** (Mỹ, số đăng ký 1640623, đã gia hạn).
3. **Tin tốt — nhiều việc đã sạch:** tinix đã gỡ khỏi asset (chỉ còn placeholder);
   bộ Thái Dương đã gỡ khỏi repo (commit `c5f70e2`, 09/12/2026); diễn giải phụ tinh
   Tử Vi 93 mục và toàn bộ diễn giải Kỳ Môn 40 mục đều tự viết; phông OFL dùng
   thương mại được; engine Kỳ Môn tự viết, repo MIT chỉ làm chuẩn đối chiếu.
4. **Việc P0 rẻ nhất mà giá trị cao nhất:** sửa màn Credits cho khớp thực tế +
   đổi tên bộ RWS + dọn script build Kinh Dịch + ghi rõ giấy phép từng khối dữ
   liệu trong README/NOTICE. Tổng ~2–3 buổi, không cần quyết tiền.

---

## 1. Bảng kiểm kê toàn bộ tài sản có rủi ro bản quyền

Đối chiếu thực tế trong repo ngày 12/12/2026 (`git ls-files`, đọc asset, đọc
`lib/core/data_credits/data_credits_page.dart`, `pubspec.yaml`/`pubspec.lock`).

| # | Tài sản | Dùng ở đâu trong app | Giấy phép hiện tại | Đã xác minh? | Rủi ro cụ thể |
|---|---|---|---|---|---|
| R1 | Diễn giải Tử Vi chính tinh — `assets/data/tuvi/dien_giai.json`, trường `m` = **2.016 mục** (14 sao × 12 chi × 12 cung), text tiếng Việt lấy nguyên văn từ dataset | `lib/tuvi/` — bấm sao xem diễn giải | **CC BY-NC 4.0** (nhatnguyet/ziwei-knowledge) | [ĐÃ XÁC MINH] — script `tools/build_tuvi_dien_giai.py` ghi rõ nguồn + đã kiểm định ngày 08/12/2026 (`G:\_KIEMDINH\2026-12-08\ziwei-knowledge`); trang nhatnguyet.org xác nhận readings/knowledge chuyển sang CC BY-NC 4.0 từ **20/11/2026**, bản trước đó giữ CC BY 4.0 — bản app dùng đã kiểm định **sau** mốc đổi giấy phép nên nhãn NC đứng vững | **Chặn thương mại hóa toàn app** khi còn đóng gói: CC BY-NC cấm dùng thương mại (bán app, thu phí tính năng, quảng cáo, bán lượt luận giải AI dùng dữ liệu này). Phát hành miễn phí không thu tiền thì được, với điều kiện ghi công đúng. File này **đang track công khai trên GitHub** — chia sẻ lại phi thương mại kèm ghi công thì được, nhưng tên repo LICENSE Apache-2.0 dễ gây hiểu lầm (xem R8) |
| R2 | Diễn giải Tử Vi phụ tinh/tạp diệu/vòng/Tuần/Triệt — cùng file, trường `phu` = **93 mục** | `lib/tuvi/` — bấm sao phụ xem diễn giải | **Tự viết** (không phải CC BY-NC) | [ĐÃ XÁC MINH] — header `nguonPhu` trong asset ghi: "Tinh Quẻ tự biên soạn 09/12/2026, đối chiếu ý cổ tịch Toàn Thư/Toàn Tập (nguyên văn Hán public domain), Tân Biên và Hàm Số; không chép nguyên văn sách còn quyền" | Thấp. Lưu ý còn lại: "đối chiếu ý" Tân Biên/Hàm Số (sách hiện đại) — tóm tắt ý bằng lời của mình thì được, nhưng không có biên bản đối chiếu từng mục để chứng minh; nếu sau này có tranh chấp thì thiếu bằng chứng. Nên giữ lại ghi chú nguồn theo từng nhóm mục khi viết thêm |
| R3 | `giaiThuong` Kinh Dịch — dịch nghĩa thoán từ tiếng Việt, 64/64 quẻ, file `assets/data/kinh_dich/que_64_vi.json` + `translations/que_64_giai_thuong_vi.json` (65 mục) | `lib/kinhdich/` — hiển thị dịch nghĩa thoán từ | **Phái sinh từ Wilhelm–Baynes 1950, còn bản quyền** | [ĐÃ XÁC MINH] — `kinh-dich-mai-hoa.md` §6.3 + spec dự án ghi rõ: bản dịch của chủ nhân, nền là Wilhelm–Baynes đối chiếu Hán văn | **Rủi ro cao thứ hai.** Baynes mất 1977 → đời+70 hết **2047**; Mỹ 95 năm từ 1950 → hết **2045**. Bản dịch phái sinh từ bản còn quyền vẫn mang rủi ro khi phát hành công khai, dù người dịch là chủ nhân. `translations/que_64_giai_thuong_vi.json` **đang track công khai trên GitHub** → phơi bày công khai. `que_64_vi.json` thì ngoài git (đã `.gitignore`) nhưng **vẫn đóng gói trong APK** qua `pubspec.yaml` |
| R4 | `luanGiai` Kinh Dịch (tinix-bazi-pro) — luận giải theo quẻ | Trước đây ở `que_64_vi.json`; **hiện tại 64/64 là placeholder** "(Chưa có đoạn luận giải…)", `hao` rỗng 64/64 | **Không LICENSE = giữ mọi quyền** | [ĐÃ XÁC MINH] — đo trực tiếp asset ngày 12/12/2026; repo tinix không có LICENSE (đã kiểm ở vòng trước) | Nội dung đã gỡ khỏi asset nên rủi ro nội dung = 0. **Rủi ro còn lại nằm ở script**: `tools/build_kinh_dich_data.py` vẫn đọc `data_sources/interpretations.js` (tinix) + `iching_wilhelm_translation.js` để sinh lại asset — 2 file này hiện **không còn** trong `data_sources/` (chỉ còn `kinh_dich_ngo_tat_to.md`), nên chạy lại script sẽ lỗi, và nếu ai khôi phục nguồn cũ thì sẽ sinh lại nội dung rủi ro. Cần dọn script |
| R5 | Ngô Tất Tố — `assets/data/kinh_dich/ngtt/que_01..64.json` (386 mục hào, lời kinh + giải nghĩa Trình Di/Chu Hy/tiên Nho) | `lib/kinhdich/` — 4 tab nội dung 64 quẻ | **Quyền tài sản hết hạn** (tác giả mất 1954; VN đời+50 hết 31/12/2004; đời+70 hết 31/12/2024) | [ĐÃ XÁC MINH] — mốc luật + năm mất đã đối chiếu nhiều nguồn; nguồn chép là bản số hóa AnyFlip (bản TVE-4U), có 2 chỗ thiếu đã ghi rõ tại chỗ | Thấp. Còn lại: (a) **quyền nhân thân vô thời hạn** (VN) — phải ghi tên tác giả, không xuyên tạc (app đã ghi); (b) quyền của **ấn bản/bản số hóa cụ thể** (biên tập, chú thích bổ sung, trình bày của đơn vị số hóa) — hết hạn của tác giả gốc không tự xóa quyền lớp này, mức rủi ro thấp nhưng không phải bằng 0; (c) asset ngoài git (đã `.gitignore`) nên cần đường cấp riêng khi phát hành |
| R6 | Bộ bài RWS 1910 — `assets/tarot/decks/rws_1910/` (78 ảnh webp + mặt lưng) | `lib/tarot/` — bộ mặc định | Ảnh gốc **public domain**; **tên "Rider-Waite" là nhãn hiệu đã đăng ký** | [ĐÃ XÁC MINH] ảnh PD: Pamela Colman Smith mất 1951 → UK/EU public domain từ 01/01/2022 (đời+70); Mỹ xuất bản 1909, trước mốc, không gia hạn → PD. **[MỚI — ĐÃ XÁC MINH ngày 12/12/2026]** "THE RIDER-WAITE TAROT DECK" là nhãn hiệu đã đăng ký của U.S. Games Systems, Inc., số đăng ký USPTO **1640623**, đăng ký 09/04/1991, trạng thái Registered And Renewed (gia hạn 16/11/2020); "RIDER-WAITE" riêng cũng đã đăng ký (số 90464140, 2021). U.S. Games còn giữ bản quyền bản tô màu lại 1971 + mặt lưng/hộp hiện đại | **Rủi ro tên gọi, không phải rủi ro ảnh.** App đang hiển thị tên bộ là "Rider–Waite 1910" (manifest `ten`) — dùng tên nhãn hiệu để đặt tên bộ bài trong app thương mại/công khai có thể bị coi là xâm phạm nhãn hiệu. Ảnh thì dùng được **nếu đúng là scan Pam-A lịch sử** — nhưng repo chưa có hồ sơ từng file (URL Wikimedia + checksum từng ảnh) để chứng minh, đây là điểm chưa xác minh |
| R7 | Mặt lưng RWS — `back.webp`, ghi "Tarot nouveau Grimaud 1898" | Cùng bộ RWS | Tuyên bố public domain theo năm 1898 | [CHƯA XÁC MINH] — chỉ có dòng ghi trong manifest, chưa có URL nguồn/checksum để đối chiếu | Thấp–trung bình. Mặt lưng là tác phẩm riêng, không suy giấy phép từ 78 mặt lá. Cần hồ sơ nguồn riêng trước phát hành |
| R8 | Bộ Thái Dương — 78 ảnh + nghĩa riêng | **Đã gỡ khỏi repo và app** (commit `c5f70e2`, 09/12/2026); `assets/tarot/decks/` hiện chỉ còn rws_1910, so_khai, hang_trong_thang_long; grep `lib/` không còn tham chiếu (chỉ còn tên sao Tử Vi "Thái Dương" — khác hẳn) | "Tự thiết kế" — chưa từng xác nhận quyền | [ĐÃ XÁC MINH đã gỡ] | Thấp, còn tồn dư: (a) docs cũ (spec/plan/tài liệu nghiên cứu) còn nhắc tới — chỉ là tài liệu, không đóng gói; (b) bản sao có thể còn trong thùng rác Muse (khôi phục tới 08/01/2027) — không nằm trong repo/APK; (c) cần chặn tái thêm: ghi rõ trong hồ sơ là bộ này **không dùng** khi phát hành |
| R9 | Bộ Sơ Khai + Hàng Trống Thăng Long — mỗi bộ 78 ảnh webp + mặt lưng + `meanings.json` (78 mục tự viết) | `lib/tarot/` — 2 bộ bài Việt | Manifest ghi "Tự thiết kế" / "Bộ bài tự thiết kế của chủ nhân" | **[CHƯA XÁC MINH]** — trong repo không có hồ sơ nguồn gốc: không ghi ai vẽ, vẽ bằng công cụ gì (AI hay tay), có hợp đồng/điều khoản chuyển quyền hay không. Gói zip gốc `kho-tarot/*.zip` (ngoài git) chỉ có README mô tả bố cục file, không có thông tin tác giả/công cụ. Nghĩa lá tự viết thì sạch | **Rủi ro hồ sơ, không phải rủi ro nội dung nhìn thấy được.** "Tự thiết kế" là tuyên bố, chưa phải bằng chứng chuyển quyền nếu có nhiều người/AI/dịch vụ tham gia. Hai bộ **đang track công khai trên GitHub** (247 file asset được track) — nếu nguồn gốc có vấn đề thì phơi bày công khai. Cần chủ nhân xác nhận cách làm ra ảnh (xem mục 3.4) |
| R10 | Nghĩa Tarot chung — `assets/data/tarot/laconthe_78_vi.json` (78 lá, tự viết) | `lib/tarot/` — nghĩa mặc định bộ RWS | Tự viết (nội bộ dự án) | [ĐÃ XÁC MINH theo spec/tài liệu trước] | Thấp. Lưu ý biên tập: vài tên dịch lệch phổ biến ("Bà" cho Page, "Nhà Ảo Ranh"…) — vấn đề chất lượng thuật ngữ, không phải bản quyền; cần chủ nhân chốt tên trước khi phát hành để khỏi phải sửa sau |
| R11 | Diễn giải Kỳ Môn — `assets/data/kymon/dien_giai.json` (40 mục: 8 thần + 8 cửa + 9 tinh + 10 can + 5 thuật ngữ) + `cach_cuc.json` (Phục/Phản Ngâm) | `lib/kymon/` — hiện 0/40 hiển thị đầy đủ trên UI (chờ duyệt gom cuối); 2 cách cục đã hiển thị | **Tự viết**, `nguon == 'tu-viet'`, nhãn "tham khảo" | [ĐÃ XÁC MINH] — header `_credit` trong asset + file duyệt gom 11/12/2026 | **Sạch.** Không vướng NC. Lưu ý: bảng thập can khắc ứng (~90 cặp) + cách cục đợt 2 **phải tự soạn**, không chép từ sách/trang hiện đại (kể cả tuvivietnam.vn — trang chỉ cho xem, không cấp quyền sao chép luận giải) |
| R12 | Engine Kỳ Môn + dữ liệu bảng (bảng cục 72 ô, bảng sao/cửa/thần, quy tắc lập bàn) | `lib/kymon/` | Tự viết; đối chiếu bảng cục với `arc119226/qimen_dunjia` (**MIT**); vector B7 từ tuvivietnam.vn chỉ làm chuẩn đối chiếu ngoại tuyến, **không đóng gói vào app** | [ĐÃ XÁC MINH] | **Sạch.** MIT chỉ ràng buộc khi sao chép/phân phối code của họ — app chỉ đối chiếu, không nhúng code. Ghi credit trong màn Credits đã có (mục Kỳ Môn). Lưu ý: nếu đợt 2 dịch bảng từ repo tiếng Trung `perfhelf/bigfishmarquis-qimen` (MIT) thì giữ notice MIT |
| R13 | Thư viện Dart: `ziwei_core` 1.1.0 + `ephemeris_lite` 1.1.0 (**MPL-2.0**), `vnlunar` 1.2.0 (**BSD-3-Clause**), các package Flutter khác (riverpod, go_router, sqflite…) | Toàn app | MPL-2.0 / BSD-3-Clause / MIT-Apache tương ứng | [ĐÃ XÁC MINH] — `pubspec.yaml` + `pubspec.lock` ngày 12/12/2026 | Thấp, với điều kiện: (a) app **dùng nguyên bản qua lớp phủ**, không sửa file MPL — đúng như hiện tại, nên không phát sinh nghĩa vụ công bố mã sửa; (b) MPL-2.0 yêu cầu kèm thông báo giấy phép khi phân phối — app chưa có trang giấy phép thư viện (`showLicensePage` không được dùng trong `lib/`); (c) BSD-3-Clause yêu cầu giữ copyright notice — cùng điểm (b) |
| R14 | Phông Cormorant + Inter — `assets/fonts/*.ttf` | Toàn app | **SIL Open Font License 1.1** | **[ĐÃ XÁC MINH ngày 12/12/2026]** — Cormorant (Catharsis Fonts) OFL 1.1; Inter (rsms/inter) OFL 1.1; cả hai đều dùng thương mại được, không được bán riêng file phông | **Sạch.** Điều kiện duy nhất: giữ copyright notice + giấy phép kèm theo khi phân phối phông (file phông đã mang metadata; nên kèm thêm `OFL.txt` trong repo + ghi trong Credits — Credits đã ghi OFL 1.1, đủ về mặt ghi nhận) |
| R15 | Dữ liệu Nhat Nguyệt khác (CC BY 4.0): bảng 64 quẻ (tên/quái/tượng), lịch âm, mốc Lập Xuân, 22+56 lá Tarot (nếu dùng sau này) | Kinh Dịch (bảng King Wen), âm lịch, Tarot (tham khảo) | **CC BY 4.0** — dùng cả thương mại, bắt buộc ghi công + link giấy phép + nêu thay đổi | [ĐÃ XÁC MINH theo tài liệu trước + trang open data nhatnguyet.org] | Thấp, với điều kiện ghi công đúng. **Lỗi ghi công hiện tại:** màn Credits ghi 3 mục nhatnguyet đều dùng chung URL `https://huggingface.co/datasets/nhatnguyet` (trang chung), không trỏ đúng dataset; credit line chuẩn phải là `Data: Nhat Nguyet (nhatnguyet.org)`. Ngoài ra tên/logo "Nhat Nguyet" là **nhãn hiệu** của họ — không được trình bày sản phẩm như của họ |
| R16 | Nguồn chỉ tham khảo, **không đóng gói**: tuvivietnam.vn (lá mẫu Tử Vi, bàn Kỳ Môn B7), mykfortune, qimen-rs/qimen-dunjia-engine (MIT, chỉ chạy đối chiếu), sách/web Tarot tiếng Việt (hieuban, thientue — không giấy phép tái sử dụng) | Chỉ dùng đối chiếu nội bộ/test | Không có giấy phép mở | [ĐÃ XÁC MINH] | Thấp **nếu giữ đúng ranh giới**: chỉ đọc/đối chiếu, không chép nội dung/dữ liệu hàng loạt vào app. Rủi ro phát sinh khi: scrape nội dung luận giải từ tuvivietnam.vn; chép nguyên văn sách/web hiện đại; dùng ảnh chụp màn hình lá mẫu làm asset |
| R17 | Văn bản cổ (Chu Dịch nguyên văn Hán, *Độn Giáp Diễn Nghĩa*, *Thống Tông*, *Yên Ba Điếu Tẩu Ca*, Toàn Thư/Toàn Tập) | Nền tri thức; đối chiếu quy tắc | **Public domain** (tác giả mất > 100 năm); bản chấm câu/biên tập hiện đại của ctext có thể có quyền riêng | [TỔNG HỢP] | Thấp. Quy tắc: trích nguyên văn Hán cổ kèm nguồn được; **bản dịch tiếng Việt hiện đại** (kể cả Tân Biên) không được chép nếu chưa rõ phép — chỉ tóm tắt ý bằng lời của mình |

### Hồ sơ Credits hiện tại — đối chiếu thực tế

Màn `lib/core/data_credits/data_credits_page.dart` hiện có **9 mục** (test ghim đúng 9):

| Mục trong app | Đánh giá ngày 12/12/2026 |
|---|---|
| Nhat Nguyệt (HuggingFace) CC BY 4.0 | Đúng nhưng URL chung, chưa trỏ đúng dataset |
| opencosmos-ai/iching CC0 | Đúng |
| vnlunar BSD-3-Clause | Đúng |
| Cormorant + Inter OFL 1.1 | Đúng |
| Ngô Tất Tố — Public domain | Đúng (nên ghi thêm "quyền nhân thân: ghi tên tác giả") |
| nhatnguyet/ziwei-knowledge CC BY-NC 4.0 | **Ghi sai mức độ sử dụng:** mô tả "nền đối chiếu khi viết TuViEngine" — thực tế asset chứa **2.016 mục diễn giải nguyên văn** từ dataset. Phải sửa mô tả thành "diễn giải chính tinh Tử Vi (2.016 mục)" + credit line chuẩn `Data: Nhat Nguyet (nhatnguyet.org)` + URL đúng dataset |
| nhatnguyet 0.4.0 MIT / dữ liệu CC BY-NC | Đúng về giấy phép; URL chung, cần trỏ đúng package/dataset |
| ziwei_core + ephemeris_lite MPL-2.0 | Đúng — đã bổ sung (trước đây thiếu) |
| Kỳ Môn — tự viết; đối chiếu arc119226 (MIT) | Đúng |

**Thiếu trong Credits:** (a) bộ RWS 1910 (public domain, Pamela Colman Smith) + mặt lưng Grimaud 1898;
(b) 2 bộ bài Việt Sơ Khai / Hàng Trống Thăng Long ("tự thiết kế", chờ xác nhận nguồn gốc);
(c) nghĩa Tarot chung tự viết; (d) trang giấy phép thư viện phụ thuộc (Flutter `showLicensePage`
hoặc file NOTICE). Ngoài ra comment trong file ghi nguồn chi tiết ở
`data_sources/CREDITS.md` (ngoài git) — **file này không tồn tại trên đĩa** (thư mục
`data_sources/` chỉ còn `kinh_dich_ngo_tat_to.md`), tức hồ sơ chi tiết đang không có nơi lưu.

### Điểm cấu trúc: tài sản nào đang ở đâu

- **Đang track công khai trên GitHub** (247 file asset): `dien_giai.json` Tử Vi (chứa
  dữ liệu CC BY-NC — chia sẻ phi thương mại kèm ghi công thì được), 2 bộ bài Việt
  (nguồn gốc chưa xác minh), RWS 1910, phông OFL, `translations/que_64_giai_thuong_vi.json`
  (**phái sinh Baynes — nên gỡ khỏi git công khai cho tới khi đổi nền**), `laconthe_78_vi.json`.
- **Ngoài git (đã `.gitignore`), chỉ có trên máy + trong APK:** `que_64_vi.json`
  (chứa `giaiThuong` phái sinh Baynes), `assets/data/kinh_dich/ngtt/` (Ngô Tất Tố),
  `assets/data/kymon/` (diễn giải Kỳ Môn tự viết — chưa push). Hệ quả: **clone mới
  từ GitHub không build được app** (thiếu asset mà `pubspec.yaml` khai báo) — đây vừa
  là lớp bảo vệ (tài sản nhạy cảm không nằm công khai), vừa là việc phải giải quyết
  bằng đường cấp tài nguyên riêng an toàn trước khi phát hành (xem mục 3.6).
- **Giấy phép repo:** `LICENSE` gốc là Apache-2.0. Apache-2.0 chỉ bao phủ code của repo;
  nó **không ghi đè** giấy phép của dữ liệu bên trong (CC BY-NC, MPL-2.0, OFL…).
  Nhưng người ngoài nhìn vào dễ hiểu lầm "toàn bộ repo là Apache-2.0" — cần ghi rõ
  trong README + file NOTICE (xem mục 4).

---

## 2. Phân tích từng rủi ro + phương án giải quyết

### 2.1. R1 — Diễn giải Tử Vi CC BY-NC 4.0 (rủi ro lớn nhất, chặn thương mại)

**Bản chất:** CC BY-NC 4.0 cho phép chia sẻ/sửa đổi **chỉ cho mục đích phi thương mại**,
với điều kiện ghi công + link giấy phép + nêu thay đổi. "Thương mại" theo CC bao gồm
mọi hình thức kiếm tiền từ tác phẩm: bán app, thu phí tính năng, quảng cáo trong app,
bán lượt luận giải, dùng làm mồi bán dịch vụ khác. App hiện tại (bản cá nhân, không thu
tiền, không quảng cáo) **tuân thủ** NC.

| Phương án | Lợi ích | Rủi ro | Chi phí / độ khó |
|---|---|---|---|
| **A. Giữ hướng phi thương mại (đề xuất chính — đã chốt 11/12/2026)** | 0 đồng, 0 công viết lại; dùng tiếp 2.016 mục đã có; chỉ cần sửa Credits cho đúng (mô tả + credit line + URL dataset). Phát hành công khai miễn phí được ngay sau P0 | Mất toàn bộ đường kiếm tiền từ Tử Vi (và thực tế là từ app, vì dữ liệu NC nằm chung trong app — không tách riêng module thương mại được nếu module đó dùng chung dữ liệu). Nếu sau này đổi ý thì phải làm lại từ đầu (phương án B/C) | 0,5 buổi (sửa Credits) |
| **B. Xin phép thương mại từ Nhat Nguyệt** | Giữ nguyên 2.016 mục + được thương mại hợp pháp; giữ quan hệ tốt với nguồn | Không có giá công khai — phải gửi yêu cầu và chờ trả lời; có thể bị từ chối hoặc phí cao; phạm vi phép (toàn bộ app? chỉ Tử Vi? có thời hạn?) phải đàm phán. Đường đi: gửi yêu cầu xin phép thương mại tới Nhat Nguyệt qua trang mã nguồn mở của họ (nhatnguyet.org — trang này ghi rõ "commercial use by permission"); **không thấy địa chỉ email công khai trong lượt tra này — cần mở trang để lấy kênh liên hệ, không đoán địa chỉ** | Chi phí: chưa biết, hỏi mới biết. Công: 0,5 buổi chuẩn bị hồ sơ (mô tả app, phạm vi dùng, mô hình thu tiền) + thời gian chờ trả lời (không kiểm soát được) |
| **C. Viết lại 2.016 mục bằng lời của dự án** | Sạch hoàn toàn, thương mại tự do; không phụ thuộc ai | Khối lượng lớn nhất trong mọi phương án: 2.016 mục (mỗi mục nghĩa sao + câu theo độ sáng/cung). Tham chiếu: 93 mục phụ tinh tự viết đã mất ~1 ngày; 2.016 mục tương đương **15–25 buổi viết + duyệt**, chưa kể kiểm chất lượng (nguy cơ viết sai ý cổ tịch nếu không có người rành duyệt — cần expert review). Trong lúc viết lại, app phải chạy song song 2 bộ dữ liệu hoặc tạm gỡ diễn giải chính tinh | 15–25 buổi viết + duyệt; rủi ro chất lượng nội dung trung bình–cao |
| **D. Chỉ thay phần lõi hay dùng (phương án rút gọn của C)** | Rẻ hơn C: viết lại trước các mục hay gặp (vd sao tại Mệnh + 12 cung), giữ NC cho phần ít dùng — **nhưng** vẫn phải gỡ toàn bộ dữ liệu NC khỏi bản thương mại, nên phương án này chỉ khả thi nếu bản thương mại tách hẳn dữ liệu NC ra (xem mục 3.6) | Phức tạp về mặt kỹ thuật + pháp lý (2 bản dữ liệu, 2 bản phát hành); dễ nhầm lẫn khi đóng gói | 5–10 buổi + 1 buổi tách đóng gói; độ khó trung bình |

**Lưu ý pháp lý nhỏ:** bản phát hành dataset trước 20/11/2026 giữ CC BY 4.0 — nhưng
bản app dùng đã kiểm định ngày 08/12/2026 và ghi nhãn CC BY-NC 4.0, nên **không tự suy**
"đã tải trước mốc nên được thương mại". Muốn theo hướng này phải có hồ sơ kiểm định
chứng minh bản đã tải thuộc release CC BY cũ — hồ sơ hiện tại không chứng minh được điều đó.

### 2.2. R2 — `giaiThuong` phái sinh Wilhelm–Baynes

| Phương án | Lợi ích | Rủi ro | Chi phí / độ khó |
|---|---|---|---|
| **A. Đổi nền sang Legge 1899 / Hán văn CC0 (đề xuất chính)** | Sạch hoàn toàn, dùng cả thương mại. Legge (*The Yî King*, 1882, bản 2 1899) đã public domain; Hán văn Chu Dịch cổ cũng PD; dataset opencosmos-ai/iching gắn CC0 đã có trong Credits | Phải dịch/biên tập lại 64 thoán từ (và kiểm lại phần hào nếu có dùng Baynes ở đó — hiện `hao` rỗng nên chỉ còn thoán từ). Bản dịch mới phải đối chiếu Hán văn, không "rửa" bản Baynes bằng cách đổi vài chữ (đổi chữ mà vẫn bám cấu trúc/cách diễn đạt của bản còn quyền thì vẫn là phái sinh) | **2–4 buổi** biên tập (dịch 64 mục từ Hán văn/Legge + đối chiếu) + chủ nhân duyệt mẫu 3–5 quẻ trước khi làm hết |
| **B. Giữ nguyên, chỉ dùng cho bản cá nhân** | 0 công | Không phát hành công khai được (kể cả miễn phí — phát hành công khai bản phái sinh vẫn là phân phối tác phẩm phái sinh chưa phép). File đang nằm công khai trên GitHub → phải gỡ khỏi git ngay cả khi giữ phương án này | 0,5 buổi (gỡ file khỏi git + `.gitignore`) |
| **C. Chờ hết bản quyền (2046/2048)** | Không làm gì | Không thực tế; 20 năm nữa | — |
| **D. Xin phép Princeton University Press (giữ quyền Bollingen)** | Hợp pháp, giữ nguyên bản dịch | Đường đi dài, phí bản quyền sách thường cao và không chắc được cấp cho app; phải liên hệ nhà xuất bản, không có giá công khai | Chi phí chưa biết; thời gian chờ dài; độ khó cao |

### 2.3. R3 — RWS: ảnh public domain, tên là nhãn hiệu

| Phương án | Lợi ích | Rủi ro | Chi phí / độ khó |
|---|---|---|---|
| **A. Đổi tên bộ thành "Waite–Smith 1910" (đề xuất chính)** | Tránh nhãn hiệu đã đăng ký; vẫn ghi công đúng Pamela Colman Smith; tên này được cộng đồng dùng phổ biến để tránh nhãn hiệu (vd nhiều trang ghi "Waite-Smith" thay "Rider-Waite") | Phải đổi manifest + chuỗi UI + test ghim tên + tài liệu; người dùng cũ quen tên cũ (nhỏ, app chưa phát hành rộng) | 0,5 buổi |
| **B. Giữ tên "Rider–Waite 1910" + thêm tuyên bố không liên kết** | Không đổi gì | Tuyên bố miễn trừ không thay giấy phép nhãn hiệu; rủi ro vẫn còn, nhất là khi thương mại hóa hoặc phát hành tại Mỹ. Mức rủi ro thực tế cho app nhỏ miễn phí là thấp, nhưng không phải bằng 0 **[CẦN LUẬT SƯ nếu chọn B]** | 0 buổi, rủi ro pháp lý thấp–trung bình |
| **C. Lập hồ sơ từng file ảnh (làm kèm A hoặc B)** | Chứng minh được từng ảnh là scan Pam-A lịch sử, không phải bản tô màu 1971 của U.S. Games (bản này còn bản quyền riêng) | Tốn công rà 78 file; nếu phát hiện vài ảnh không phải Pam-A thì phải thay | 1 buổi (lưu URL Wikimedia + SHA-256 từng ảnh vào manifest/hồ sơ) |

### 2.4. R4 — Bộ Thái Dương + bộ Sơ Khai / Hàng Trống Thăng Long

- **Thái Dương:** đã gỡ xong. Việc còn lại: (a) ghi vào hồ sơ phát hành là bộ này
  **không dùng**; (b) không khôi phục từ thùng rác vào repo; (c) khi dọn docs cũ thì
  cập nhật các spec còn nhắc tới (không gấp). Chi phí ~0 buổi (chỉ ghi chú).
- **Sơ Khai / Hàng Trống Thăng Long:** cần **1 file hồ sơ nguồn gốc** cho mỗi bộ:
  ai là tác giả từng hình/mặt lưng, vẽ bằng công cụ gì (vẽ tay / công cụ AI nào),
  nếu AI thì điều khoản dịch vụ có cho dùng thương mại/sửa đổi/phân phối không,
  có sao chép bố cục của bộ hiện đại nào không, file gốc/prompt/biên bản giao việc
  lưu ở đâu. **Chủ nhân là người duy nhất trả lời được** — đội không tự ghi thay.
  Nếu ảnh do công cụ tạo ảnh của dự án vẽ theo lệnh của chủ nhân thì thường quyền
  sử dụng thuộc về người ra lệnh theo điều khoản dịch vụ, nhưng phải đọc đúng điều
  khoản của công cụ đã dùng mới kết luận được **[CHƯA XÁC MINH — cần chủ nhân xác nhận]**.
  Chi phí: 0,5 buổi lập hồ sơ sau khi chủ nhân xác nhận; nếu phát hiện quyền chưa đủ
  thì phải vẽ lại/thay bộ (chi phí lớn, chưa ước tính được).

### 2.5. R5 — Script build Kinh Dịch + Credits + giấy phép repo

- **Dọn `tools/build_kinh_dich_data.py`:** bỏ hẳn đầu vào tinix + Wilhelm; đầu ra
  `luanGiai` chỉ nhận nội dung tự viết (hoặc để trống có chủ đích + ghi rõ trong
  asset). Kèm test: script chạy sạch từ nguồn được phép, asset không còn placeholder
  lạ. Chi phí 0,5–1 buổi. **Ưu tiên P0** vì script hiện tại là "cửa sau" có thể sinh
  lại nội dung rủi ro nếu ai đó khôi phục nguồn cũ.
- **Sửa màn Credits (9 mục → đủ):** sửa mô tả ziwei-knowledge thành diễn giải 2.016
  mục + credit line chuẩn + URL đúng dataset; thêm mục RWS (PD, Pamela Colman Smith),
  2 bộ Việt (chờ xác nhận nguồn gốc), nghĩa Tarot tự viết; sửa URL 3 mục nhatnguyet
  trỏ đúng dataset/package; tạo lại `data_sources/CREDITS.md` (hồ sơ chi tiết ngoài git)
  vì file này hiện không tồn tại. Chi phí 0,5 buổi.
- **Giấy phép thư viện phụ thuộc:** bật `showLicensePage` (Flutter tự gom license
  của dependency) hoặc kèm file NOTICE trong app. Chi phí 0,5 buổi.
- **README + NOTICE ở gốc repo:** ghi rõ "Code: Apache-2.0; dữ liệu trong `assets/`
  mỗi khối theo giấy phép riêng (xem NOTICE.md)". Chi phí 0,5 buổi. Ngăn người ngoài
  hiểu lầm toàn repo là Apache-2.0.

### 2.6. R6 — Tách tài sản bản quyền khỏi kho công khai GitHub

Nguyên tắc: **code + dữ liệu sạch thì public; dữ liệu nhạy cảm thì kênh riêng.**

| Tài sản | Hiện tại | Đề xuất |
|---|---|---|
| Code `lib/`, test, docs nghiên cứu | Public GitHub | Giữ public |
| Dữ liệu sạch, giấy phép mở (RWS PD, phông OFL, dữ liệu CC BY có ghi công, diễn giải tự viết) | Public (trừ Kỳ Môn chưa push) | Giữ public, kèm ghi công đúng |
| Diễn giải Tử Vi CC BY-NC (2.016 mục) | Public GitHub | **Được phép ở lại** nếu giữ hướng phi thương mại + ghi công đúng (NC cho phép chia sẻ phi thương mại). Nhưng cân nhắc tách riêng để sau này đổi hướng thương mại không phải gỡ gấp: để trong repo riêng tư hoặc kênh asset riêng, repo public chỉ giữ script + hướng dẫn lấy dữ liệu |
| Ngô Tất Tố (`ngtt/`), `que_64_vi.json`, diễn giải Kỳ Môn | Ngoài git, chỉ trên máy | Giữ ngoài git; cấp cho máy build qua **kênh riêng an toàn** (file nén có mã băm chuẩn, gửi qua kênh đã duyệt — không đẩy lên GitHub công khai; không dùng link công khai có thể sửa). Ghi rõ trong README cách lấy asset để build từ clone mới |
| `giaiThuong` phái sinh Baynes | **Đang public — phải xử lý** | Gỡ khỏi git ngay (phương án B) hoặc đổi nền Legge rồi mới giữ (phương án A). Không để nguyên |
| Bộ Thái Dương | Đã gỡ | Không khôi phục vào repo |

Lưu ý: tách khỏi GitHub công khai **không tự nó làm cho nội dung thành hợp pháp** —
nội dung phái sinh Baynes dù để riêng vẫn cần đổi nền hoặc xin phép trước khi đóng gói
vào APK phát hành. Tách chỉ giảm phơi bày và giúp kiểm soát ai nhận được file.

---

## 3. Lộ trình đề xuất theo thứ tự ưu tiên

### 3.1. Trước phát hành công khai — bắt buộc (P0, ~2–3 buổi, không cần quyết tiền)

| # | Việc | Chi phí | Ghi chú |
|---|---|---|---|
| P0-1 | **Chủ nhân chốt lại hướng phát hành** (phi thương mại — đã chốt 11/12, chỉ cần xác nhận lại cho đợt phát hành này) | 0 | Quyết định nền cho mọi việc dưới |
| P0-2 | Sửa màn Credits: mô tả ziwei-knowledge đúng thực tế + credit line chuẩn + URL đúng dataset; thêm mục RWS, 2 bộ Việt, nghĩa Tarot tự viết; tạo lại `data_sources/CREDITS.md` | 0,5 buổi | Chặn rủi ro ghi công sai — rẻ nhất, giá trị cao nhất |
| P0-3 | Đổi tên bộ "Rider–Waite 1910" → "Waite–Smith 1910" (manifest + UI + test + docs) | 0,5 buổi | Tránh nhãn hiệu đã đăng ký |
| P0-4 | Dọn `tools/build_kinh_dich_data.py`: bỏ đầu vào tinix + Wilhelm; test script chạy sạch từ nguồn được phép | 0,5–1 buổi | Chặn "cửa sau" sinh lại nội dung rủi ro |
| P0-5 | Gỡ `translations/que_64_giai_thuong_vi.json` khỏi git công khai (tạm thời, cho tới khi đổi nền Legge) + thêm vào `.gitignore` | 0,5 buổi | Giảm phơi bày phái sinh Baynes |
| P0-6 | README + NOTICE: ghi rõ code Apache-2.0, dữ liệu mỗi khối theo giấy phép riêng | 0,5 buổi | Ngăn hiểu lầm + bảo vệ người tái sử dụng |
| P0-7 | Hồ sơ nguồn gốc 2 bộ bài Việt (chủ nhân xác nhận cách làm ra ảnh) + hồ sơ từng file RWS (URL + SHA-256) | 0,5 + 1 buổi | Không có hồ sơ thì chưa đủ điều kiện phát hành 2 bộ này |
| P0-8 | Bật trang giấy phép thư viện (`showLicensePage`) hoặc kèm NOTICE trong app | 0,5 buổi | Nghĩa vụ MPL-2.0/BSD |

### 3.2. Có thể để sau phát hành (P1)

- Đổi nền `giaiThuong` sang Legge/Hán văn CC0 (2–4 buổi) — **chỉ bắt buộc nếu muốn
  giữ mục dịch nghĩa thoán từ trong bản phát hành**; nếu không, tạm ẩn mục này khỏi
  UI bản phát hành và làm sau.
- Viết lại diễn giải Tử Vi (15–25 buổi) — chỉ khi đổi hướng thương mại.
- Hồ sơ từng file RWS đầy đủ (1 buổi) — làm cùng P0-7 nếu có thời gian, nếu không
  thì làm ngay sau phát hành đầu tiên.
- Chuẩn hóa thuật ngữ Tarot ("Bà", "Nhà Ảo Ranh"…), đối chiếu Nhat Nguyệt Tarot
  CC BY 4.0 nếu dùng làm nguồn đối chiếu.

### 3.3. Việc cần chủ nhân quyết (không tự chốt thay)

| # | Quyết định | Các lựa chọn | Đề xuất của đội |
|---|---|---|---|
| Q1 | **Hướng phát hành** | (a) Phi thương mại, miễn phí, không quảng cáo; (b) Thương mại (bán app/thu phí/quảng cáo) | **(a)** — đã chốt 11/12/2026; chỉ cần xác nhận lại cho đợt phát hành này |
| Q2 | **Có xin phép thương mại Nhat Nguyệt không?** | (a) Không — giữ phi thương mại; (b) Có — gửi yêu cầu, chờ báo giá | (a) trừ khi chủ nhân muốn thử đường thương mại; nếu chọn (b) thì đội chuẩn bị hồ sơ, chủ nhân gửi yêu cầu (đội không liên hệ ngoài thay chủ nhân) |
| Q3 | **`giaiThuong` xử lý thế nào?** | (a) Đổi nền Legge/Hán văn, dịch lại 64 mục (2–4 buổi); (b) Ẩn mục này khỏi bản phát hành, làm sau; (c) Giữ nguyên chỉ cho bản cá nhân, không phát hành | **(a)** nếu muốn giữ đầy đủ nội dung; **(b)** nếu muốn phát hành nhanh |
| Q4 | **Đổi tên bộ RWS?** | (a) "Waite–Smith 1910"; (b) Giữ "Rider–Waite 1910" + tuyên bố miễn trừ | **(a)** |
| Q5 | **Nguồn gốc 2 bộ bài Việt** | Chủ nhân xác nhận: ảnh vẽ bằng công cụ nào, ai vẽ, có hợp đồng/điều khoản gì không | Đội không tự ghi thay — cần câu trả lời của chủ nhân mới lập được hồ sơ |
| Q6 | **Có chi tiền mua giấy phép không?** | (a) Không chi — chỉ dùng phương án miễn phí (phi thương mại + tự viết + đổi nền PD); (b) Chi để xin phép Nhat Nguyệt và/hoặc Princeton (Baynes) | **(a)** — không có bảng giá công khai cho cả hai đường xin phép; đội không đề xuất chi tiền khi chưa có báo giá |
| Q7 | **Tách dữ liệu NC khỏi repo public?** | (a) Để nguyên trên GitHub (được phép khi phi thương mại); (b) Chuyển sang kênh riêng, repo public chỉ giữ script | (a) cho đợt phát hành đầu (đỡ việc); (b) nếu chủ nhân muốn giữ cửa đổi hướng thương mại sau này |

---

## 4. Đề xuất chính + phương án dự phòng

**Đề xuất chính — "Phát hành miễn phí, sạch P0, giữ nguyên dữ liệu":**
giữ hướng phi thương mại đã chốt; làm hết 8 việc P0 (~2–3 buổi, 0 đồng); phát hành
công khai miễn phí, không quảng cáo, không thu phí. Diễn giải Tử Vi NC và Ngô Tất Tố
được dùng hợp pháp trong khuôn khổ này; RWS đổi tên tránh nhãn hiệu; Baynes tạm gỡ
khỏi git + ẩn hoặc đổi nền Legge.

**Phương án dự phòng — "Phát hành rút gọn, làm tiếp sau":** nếu chủ nhân muốn phát
hành ngay mà chưa xong P0-7 (hồ sơ 2 bộ bài) hoặc chưa quyết Q3 (`giaiThuong`) thì
phát hành bản rút gọn: ẩn mục `giaiThuong` khỏi UI + chỉ đóng gói bộ RWS (đã đổi tên),
tạm gỡ 2 bộ Việt khỏi bản phát hành cho tới khi có hồ sơ nguồn gốc. Tử Vi + Kinh Dịch
(Ngô Tất Tố) + Kỳ Môn giữ nguyên. Sau đó làm nốt P1.

**Phương án thương mại (chỉ khi chủ nhân đổi hướng):** xin phép Nhat Nguyệt (Q2) +
đổi nền `giaiThuong` sang Legge (Q3a) + viết lại 2.016 mục Tử Vi hoặc mua phép (Q2/Q6)
+ rà lại nhãn hiệu + tư vấn luật sư. Tổng ước tính **20–30 buổi + phí xin phép chưa biết**,
không nên bắt đầu khi chưa có báo giá và chưa chốt mô hình thu tiền.

---

## 5. Giới hạn tra cứu

- Chỉ nghiên cứu giấy phép công khai + đối chiếu repo; **không có tư vấn luật sư**.
  Các mốc "hết bản quyền 2045/2047", "nhãn hiệu 1640623" là tra cứu từ nguồn công khai
  (USPTO qua Justia/TrademarkElite, Wikipedia, trang Nhat Nguyệt, GitHub) ngày 12/12/2026.
- Chưa kiểm: toàn bộ mã nguồn repo ngoài (chỉ đọc LICENSE/README/trang pub.dev);
  chưa kiểm OSV/Advisory; chưa đối chiếu từng file ảnh RWS với scan Wikimedia
  (chỉ kiểm manifest + tài liệu); chưa đọc điều khoản dịch vụ của công cụ đã tạo ảnh
  2 bộ Việt (không rõ công cụ nào — cần chủ nhân xác nhận).
- Không liên hệ ai bên ngoài trong lượt này (không gửi email xin phép, không hỏi
  Nhat Nguyệt/Princeton/U.S. Games).
- Số liệu đếm trong báo cáo này đo trực tiếp trên đĩa ngày 12/12/2026
  (`dien_giai.json` Tử Vi m=2.016/phu=93; `que_64_vi.json` hao rỗng 64/64,
  `luanGiai` placeholder 64/64, `giaiThuong` đủ 64/64; Kỳ Môn 40 mục; 247 file asset
  đang track trên git).

## 6. Nguồn đã tra (12/12/2026)

- Trong repo: `docs/nghien-cuu/{tong-hop,tu-vi,tarot,kinh-dich-mai-hoa,repo-github,
  de-xuat-cai-tien,ky-mon-don-giap,thiet-ke-module-ky-mon-don-giap,
  phong-van-ky-mon-don-giap,dien-giai-ky-mon-duyet-gom}.md`;
  `lib/core/data_credits/data_credits_page.dart`; `pubspec.yaml`/`pubspec.lock`;
  `tools/build_tuvi_dien_giai.py`, `tools/build_kinh_dich_data.py`; `.gitignore`;
  `assets/data/*/`, `assets/tarot/decks/*/manifest.json`; `kho-tarot/*.zip` (chỉ đọc
  README + danh sách file, không giải nén ảnh).
- Web (chỉ đọc): nhatnguyet.org trang mã nguồn mở + điều khoản sử dụng
  (CC BY-NC 4.0 từ 20/11/2026, thương mại xin phép; tên/logo là nhãn hiệu);
  USPTO qua Justia (nhãn hiệu "THE RIDER-WAITE TAROT DECK" số 1640623, đã gia hạn)
  + TrademarkElite (RIDER-WAITE số 90464140); GitHub CatharsisFonts/Cormorant +
  rsms/inter (SIL OFL 1.1); các nguồn đã dẫn trong tài liệu 09/12/2026.
