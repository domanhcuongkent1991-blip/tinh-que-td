# Báo cáo soát bug Tinh Quẻ — 12/12/2026

## Phạm vi và mốc kiểm tra

- Chỉ tìm và báo cáo bug; không sửa code/dữ liệu, không build APK, không push.
- Ba làn soát song song: kiểm tra tự động + dữ liệu; thay đổi gần đây + giao diện biên; logic module + lịch sử + AI.
- Mốc số liệu tự động: khoảng 09:32–09:36 ngày 12/12/2026, trong lúc cổng đối chiếu web/build 1.0.0-2005 đang chạy song song. Cây làm việc có nhiều thay đổi chưa commit và tiếp tục thay đổi trong lúc soát.
- Tại mốc chạy test, `pubspec.yaml` còn là `1.0.0-2004+2004` và có file tạm `test/zz_dump_20261212_test.dart` xuất hiện sau khi lượt test bắt đầu. Khi tổng hợp, kiểm tra lại thấy version đã là `1.0.0-2005+2005` và file dump không còn; hai điểm này được ghi là **đã hết trong lúc soát**, không tính vào tổng bug hiện tại. Vì code còn thay đổi song song, cần chạy lại analyze/test ở mốc chốt cuối để lấy số chính thức của bản bàn giao.
- Không báo lại các quyết đã chốt thành bug: Dịch Mã theo chi ngày; Phản Ngâm là sao/cửa đến cung đối diện; nối diễn giải Kỳ Môn; gỡ nhãn “chưa kiểm chứng”; versionName tăng theo mã bản.

## Kết luận nhanh

| Mức | Số nhóm bug | Ý nghĩa |
|---|---:|---|
| Chặn phát hành | 3 | Nên xử lý trước khi coi bản là sẵn sàng phát hành/bàn giao ổn định |
| Nên sửa | 17 | Mất dữ liệu, race, sai hiển thị/quy ước, độ bền dữ liệu hoặc chất lượng test |
| Nhỏ / cần xác nhận | 25 | Lỗi biên, trải nghiệm, vệ sinh code/dữ liệu, nghi ngờ cần kiểm chứng thêm |
| **Tổng** | **45** | Đã gộp các phát hiện trùng giữa ba làn thành từng nhóm |

Không thấy lỗi sập app trên đường dùng bình thường. Kiểm tra tự động và dữ liệu lõi đều đạt ở mốc soát; rủi ro chính nằm ở AI/lịch sử, ghi công hình ngựa, và một số biên nhập liệu/giao diện chưa có test.

## Kiểm tra tự động và toàn vẹn dữ liệu

Lệnh đã chạy một lượt:

| Lệnh | Kết quả |
|---|---|
| `~/flutter/bin/flutter analyze` | 0 issue |
| `~/flutter/bin/flutter test` | 493 đạt / 0 rớt / 0 skip |

- Không có `skip:`, `@Skip`, `skip = true`, TODO/FIXME trong test. Hai golden test glyph tiếng Việt và ngựa Dịch Mã đều đạt ở mốc soát.
- Kinh Dịch: đủ 64 quẻ, `kingWen` 1–64, 386 mục hào Ngô Tất Tố, Thoán từ không rỗng. `vanNgon` chỉ có ở Kiền/Khôn là đúng dữ liệu; placeholder `luanGiai` 64/64 đang được UI ẩn, không lọt ra màn hình.
- Tử Vi: diễn giải chính tinh đủ lưới 14 × 12 × 12 = 2.016 mục, sao phụ 93 mục, không mục rỗng. Quan sát thêm: 2.016 khóa chỉ có 672 text duy nhất, mỗi cặp sao–cung có 4 biến thể theo nhóm chi; đây là giới hạn dữ liệu nguồn hiện tại, chưa kết luận là bug nếu nguồn vốn gộp như vậy.
- Kỳ Môn: diễn giải đủ 40 mục, cách cục đủ Phục Ngâm/Phản Ngâm, khóa khớp enum.
- Tarot: 3 bộ, mỗi bộ đủ 78 lá + mặt sau, id 0–77, ảnh/manifest khớp, nghĩa không rỗng.
- Asset: pubspec bao phủ 314/314 file trong `assets/`; 75 JSON asset parse được, không khóa trùng/BOM; đường dẫn asset hard-code đều trỏ tới file/thư mục thật.

## Bảng bug chặn phát hành

| ID | Bug | Nơi | Cách tái hiện / bằng chứng | Mức chắc chắn |
|---|---|---|---|---|
| P0-1 | Hình ngựa Dịch Mã lấy path Font Awesome Free 6.2.0 (CC BY 4.0) nhưng màn Credits chưa ghi công Font Awesome/Fonticons | `lib/kymon/pages/widgets/dich_ma_horse_icon.dart:11-17`; `lib/core/data_credits/data_credits_page.dart:35-95` | Mở Nguồn dữ liệu/Credits và tìm Font Awesome: không có mục. Chính comment trong code ghi việc bổ sung Credits chưa làm. | Cao |
| P0-2 | Kinh Dịch: AI trả JSON hỏng/cụt/rỗng/sai kiểu thì hiện nguyên JSON thô; trường Map/List còn hiện dạng `toString()` | `lib/kinhdich/pages/widgets/hien_thi_luan_giai_ai.dart:21-28`; `lib/core/ai/ai_luan_giai.dart:49-105` | Cho model trả JSON bị cắt, trường rỗng hoặc object lồng nhau. Parser trả null/`mucHienThi` rỗng thì UI dùng `Text(raw)`. Kết quả còn lưu vào lịch sử nên mở lại vẫn lộ. Tarot/Kỳ Môn đã có parser cứu hộ và nguyên tắc không hiện JSON thô, Kinh Dịch chưa theo mẫu. | Cao |
| P0-3 | Kỳ Môn: diễn giải AI đã lưu vào lịch sử nhưng mở lại không hiện; bấm AI lại có thể ghi đè kết quả cũ chưa từng xem lại | Ghi ở `lib/kymon/logic/kymon_controller.dart:87`; mở lại ở `lib/kymon/pages/widgets/ky_mon_history_card.dart:56-63`; `lib/kymon/pages/ban_page.dart:126,141` | Lập bàn → Diễn giải AI → Lịch sử → mở lại bàn: không thấy diễn giải AI. Grep cho thấy `luanGiaiAI` chỉ có chỗ ghi, không có chỗ đọc để nạp vào trang. Kinh Dịch/Tarot đều hiện lại AI từ lịch sử. | Cao |

## Bảng bug nên sửa

| ID | Bug | Nơi / bằng chứng | Tái hiện hoặc hệ quả |
|---|---|---|---|
| S1 | Test drag trượt mục tiêu nhưng vẫn đạt | `test/kymon/ban_page_test.dart:545`; log cảnh báo offset ngoài `Size(360,800)` | Bước kéo tới mục Gợi ý không chạm widget, phần kiểm sau drag có thể không kiểm đúng trạng thái đã cuộn. Nên `ensureVisible`/cuộn đúng trước khi drag. |
| S2 | Tab Giải nghĩa quẻ Kiền/Khôn hiện tiêu đề Ngô Tất Tố nhưng trống nội dung | `assets/data/kinh_dich/ngtt/que_01.json`, `que_02.json`: `giaiNghiaQue=[]`; `lib/kinhdich/pages/widgets/ngtt_tab_giai_nghia.dart:50-52` | Mở chi tiết Kiền hoặc Khôn → tab Giải nghĩa: thấy tiêu đề và khoảng trống. Ẩn tiêu đề khi rỗng hoặc bổ sung dữ liệu nếu nguồn có. |
| S3 | Chi chân ô Tử Vi vẫn là chi cung, chưa đổi sang chi năm tiểu hạn như nghiên cứu đã kết luận | `lib/tuvi/pages/la_so_page.dart:692-699`; `docs/nghien-cuu/chi-chan-o-tu-vi.md` | Lá 12/12/2026 lệch cả 12 chân ô so với web; ví dụ Mệnh Thân app ghi Thân, web ghi Tuất. Đây là phần P1 còn chờ quyết/sửa, không phải quyết đã chốt. |
| S4 | Độ sáng tứ hóa đang ngoại suy theo `(hóa, chi)`, chưa chứng minh không phụ thuộc sao gốc | `lib/tuvi/logic/quy_tac_viet.dart:228-258`; `lib/tuvi/logic/tuvi_engine.dart:229-243` | Ô Lộc–Thân (Đ) quan sát từ Cự Môn hóa Lộc sẽ áp cho sao khác hóa Lộc đóng Thân. Cần lá web cùng hóa + chi nhưng khác sao gốc để xác nhận, hoặc ghi rõ giả thuyết. |
| S5 | Provider diễn giải Kỳ Môn lỗi một lần thì đóng/mở sheet không thử lại; asset thiếu một phần bị nuốt im lặng | `lib/kymon/data/kymon_dien_giai_repository.dart:187-246`; `lib/kymon/pages/cung_chi_tiet_page.dart:233-238` | Repository xóa cache nhưng `FutureProvider` thường giữ lỗi; thông báo “đóng sheet rồi mở lại” không đúng. `fromJson` bỏ mục hỏng, không kiểm đủ 40; thiếu `phanNgan` làm mục Cách cục biến mất không cảnh báo. Asset hiện tại đủ. |
| S6 | Hai dialog Kỳ Môn nội dung dài không cuộn được | `lib/kymon/pages/ban_page.dart:697-721`; `lib/kymon/pages/cung_chi_tiet_page.dart:329-351` | Màn ngang thấp ~360dp + cỡ chữ 1,3×, mở cách cục hoặc mô tả việc dài 500 ký tự: nguy cơ tràn/cắt, khó tới nút đóng. Cần bọc cuộn + widget test 320×360, 1,3×. |
| S7 | Huy hiệu ★/○ và số 5 trung cung có thể mờ trong theme sáng | `lib/kymon/pages/widgets/o_cung_kymon.dart:34-41,98-109,205,246` | Nền ô luôn tối cố định nhưng màu huy hiệu lấy theo theme sáng (tím đậm/xám), tương phản thấp trên nền xanh đen/nâu đen. Đây là thông tin chức năng. |
| S8 | Lịch sử cũ/hỏng thiếu kiểm tra khoảng giá trị khi rehydrate, có thể crash hoặc hiện sai | Tarot `tarot_history_detail_page.dart:121,196`; Kỳ Môn `kymon_model.dart:117-122,246-266,347-352,375-448`; Kinh Dịch `ket_qua_gieo.dart:49-53` | `viTriIndex` âm gây truy cập `[-1]`; Kỳ Môn nhận `soCung` trùng/ngoài 1–9, chi ngoài 0–11, `cungTheoSo` lấy theo vị trí mảng, Phản Ngâm `doiCung[...]!` có thể crash; Kinh Dịch nhận `haoDong` ngoài 1–6. Chưa có bằng chứng DB thật hiện chứa dữ liệu như vậy. |
| S9 | Năm xem Tử Vi nhập trống/chữ bị lặng lẽ thay bằng năm hiện tại; biên năm âm/dương và trần năm chưa nhất quán | `lib/tuvi/pages/la_so_page.dart:92-123`; `lib/tuvi/model/tuvi_input.dart:33-40,81-94` | Xóa trắng/gõ chữ ô Năm xem vẫn lập theo năm nay không báo. Sinh 15/01/2027 thuộc năm âm 2026 nhưng nhập năm xem 2026 bị chặn. Nhập 9999 vẫn lập, tuổi rất lớn, đại vận hiện tại rỗng. Nhập âm lịch ngoài 1900–2199 chưa chặn ở tầng input. |
| S10 | Tarot “Trộn lại” sau khi đã lật làm lá mới hiện ngay nhưng không lưu lịch sử | `lib/tarot/pages/tarot_home_page.dart:209-212,402`; `lib/tarot/tarot_controller.dart:185-189` | Rút → Lật lá → Trộn lại: thứ tự mới hiện mặt ngửa/nghĩa, nút Lật lá bị khóa, lịch sử vẫn giữ thứ tự cũ trừ khi gọi AI. |
| S11 | Tarot có thể lưu trùng lịch sử khi lật lá rồi bấm AI ngay | `lib/tarot/tarot_controller.dart:200-222`; `lib/tarot/pages/tarot_home_page.dart:65-77` | `_lastHistoryId` chỉ gán sau nhiều `await`; hai lần `luuLichSu` song song cùng thấy null và insert hai bản ghi, một bản không có AI. |
| S12 | AI cả 3 module có thể bị bấm đúp trước khi cờ đang chạy bật, gọi 2 lần/tốn quota 2 lần | Kinh Dịch `ket_qua_page.dart:324-337`; Tarot `tarot_home_page.dart:80-92`; Kỳ Môn `ban_page.dart:735-749` | Guard nằm trước `await` nạp settings hoặc không có guard đầu hàm; hai lần bấm nhanh đều qua, kết quả về sau ghi đè kết quả/lịch sử trước. |
| S13 | AI đang chạy mà đổi dữ liệu/rời màn: kết quả cũ hiện/lưu sang dữ liệu mới hoặc bị bỏ | Tarot `tarot_home_page.dart:396-410,111-112`; Kỳ Môn `ban_page.dart:136-145,735-788`, `kymon_controller.dart:67-94`; cả 3 module có `if (!mounted) return` trước lưu | Tarot rút lượt mới khi chờ AI thì diễn giải cũ hiện dưới lá mới. Kỳ Môn đổi bàn khi chờ AI thì kết quả bàn A có thể hiện/lưu vào bàn B. Rời màn trong lúc chờ tới 60 giây thì kết quả đã trả tiền không được lưu. |
| S14 | Xóa bản ghi lịch sử giữa lúc AI chạy thì kết quả mất lặng lẽ, UI tưởng đã lưu | `ket_qua_page.dart:33-40`; `tarot_controller.dart:234-244`; `kymon_controller.dart` ghi AI; `history_repository.dart:133-140` | Đọc bản ghi → sửa JSON → update nhưng không kiểm số dòng ảnh hưởng. Nếu bản ghi bị xóa giữa chừng, update trúng 0 dòng mà không lỗi/dialog. |
| S15 | Controller Kinh Dịch/Kỳ Môn lỗi khi gieo/lập bàn để state kẹt Loading, UI không báo lỗi | `kinhdich_controller.dart:65,90`; `kymon_controller.dart:58-60`; `gieo_page.dart:73-112` | Đặt `AsyncLoading` rồi tính; nếu nạp dữ liệu/tính toán ném lỗi, không chuyển `AsyncError`, trang không catch. Tần suất thấp vì dữ liệu đóng gói sẵn. |
| S16 | Lịch sử không xóa được từng bản ghi thường | `lib/core/history/history_page.dart:142-214` | Chỉ xóa tất cả theo mục hoặc xóa từng bản ghi hỏng. Bản ghi chứa câu hỏi riêng tư muốn xóa một cái phải xóa cả mục. |
| S17 | Lịch sử tải toàn bộ không giới hạn; thẻ Tử Vi lập lại lá số trong `build` | `history_provider.dart:16`; `history_repository.dart:114-123`; `history_page.dart:337,402-409` | Lịch sử nhiều năm nạp toàn bộ JSON mỗi lần mở; cuộn danh sách dài tính engine lặp lại, nguy cơ giật/tốn bộ nhớ. |

## Bug nhỏ / cần xác nhận

### Dữ liệu và vệ sinh

1. **Nghĩa Sơ Khai và Hàng Trống Thăng Long giống hệt 78/78 lá.** Hai `meanings.json` chỉ khác `deckId`, trong khi comment pubspec ghi “nghĩa riêng theo bộ”. Nếu chủ đích dùng chung nghĩa Việt thì sửa comment; nếu kỳ vọng nghĩa riêng từng bộ thì dữ liệu chưa làm.
2. **Dead code:** `lib/kinhdich/pages/placeholder_page.dart` không còn route/nơi tham chiếu.
3. **Trường dữ liệu chết:** `Que.hao` rỗng 64/64 và không nơi nào đọc; `luanGiai` placeholder 64/64 vẫn đóng gói dù UI ẩn. Code tương lai đọc nhầm có thể tưởng có dữ liệu.
4. **Artefact golden còn sót:** `test/core/failures/` và `test/kymon/failures/` có 8 PNG diff untracked; `.gitignore` chưa có quy tắc `failures/`, dễ commit nhầm.

### Giao diện biên / thay đổi gần đây

5. **Điều hướng dưới chưa trừ safe-area ngang và có sàn cỡ chữ 8,5sp.** Ở 320/360dp + 1,3× hiện hợp lý, nhưng xoay ngang có tai thỏ, split-screen hẹp hơn ~272dp hoặc cỡ chữ trên 1,3× vẫn có thể cắt nhãn. `lib/core/nav/main_shell.dart:76-127`.
6. **Một số bố cục biên chưa có test:** ListTile cách cục Kỳ Môn ở 320dp + 1,3×; nhãn Tuần/Triệt Tử Vi không qua `FittedBox` trong hàng cao cố định; zoom Kỳ Môn 80% vẫn giữ ô cao tối thiểu 184dp; chưa thấy test xoay màn hình cho bàn/chi tiết cung/lá số/điều hướng.
7. **`docNhanh` ghi sai quan hệ can** ở các ca sinh/khắc ngược chiều, đều rơi vào “cùng hành” (`kymon_goi_y.dart:248-259`). Hiện chưa thấy UI production gọi, chỉ test gọi; không nên nối vào UI trước khi sửa.
8. **Độ sáng tứ hóa không nhất quán giữa ô lá số và chi tiết cung với dữ liệu cũ:** ô có fallback `doSong`, chi tiết chỉ lấy `doSongTuHoa` (`la_so_page.dart:565-572,977-984`).
9. **Màn chào lần đầu chưa nhắc Tarot/Kỳ Môn; lỗi đọc/ghi cờ đồng ý chưa có đường thoát.** `_doc()`/`_dongY()` không bắt lỗi SharedPreferences, xác suất thấp nhưng có thể kẹt splash/nút không phản hồi.

### Kinh Dịch

10. Tooltip quy ước ghi cứng “năm chi theo Tết; Tý khuya dùng ngày hiện tại”, sai khi người dùng đổi cài đặt Lập Xuân/Tý mở ngày mới (`ket_qua_page.dart:112-114`).
11. Màn gieo hiện âm lịch/giờ chi cũ nếu để mở qua 23:00 hoặc qua giờ chi mới, trong khi gieo thật dùng giờ hiện tại (`gieo_page.dart:40-55`).
12. Thẻ “Quẻ gần nhất” có mũi tên nhưng không có `onTap`; bản ghi mới nhất hỏng có thể hiện “Quẻ #null”/ngày epoch (`home_page.dart:125-155`).
13. Trang chi tiết quẻ lộ thuật ngữ kỹ thuật `binary 111111`.

### Tarot

14. Nhập số lá trống/chữ/0/âm bị lặng lẽ kẹp thành 3 hoặc 1; nhập >10 có cảnh báo nhưng vẫn rút 10, không báo rõ số thực rút ở các ca đầu.
15. Prompt AI dùng tên bộ đang chọn, không phải bộ gốc của lá đã rút; đổi bộ sau khi rút rồi gọi AI sẽ ghi sai tên bộ trong prompt, nghĩa lá vẫn đúng.
16. Bộ tự thêm trùng `id` với bộ đóng gói không bị kiểm; chọn bộ lấy bản đầu, chi tiết lịch sử lấy bản cuối, cùng id cho hai kết quả khác nhau.

### Tử Vi

17. Zoom nút bấm lệch với chụm tay: `_zoom` không đồng bộ qua `onInteractionUpdate`, chụm rồi bấm +/− có thể nhảy mức và mất vị trí xem.
18. Chụp ảnh lá số không chống bấm đúp; lỗi `toImage/toByteData` ngoài try/catch; ảnh lưu vào thư mục tài liệu app thay vì thư viện ảnh nên khó tìm lại.
19. Lưu lịch sử dùng `unawaited` không catch: lỗi ghi DB không báo, rời màn ngay có thể dùng `ref` sau dispose; lập lại cùng lá tạo bản ghi trùng, cần xác nhận có phải chủ ý.
20. Cờ tháng nhuận sót khi đổi Âm lịch → Dương lịch → Âm lịch; nút “Ngay bây giờ” không reset cờ/năm xem.

### Kỳ Môn

21. Gợi ý khung giờ lập bàn tại giữa khung 2 giờ; khung chứa giờ giao tiết khí thì bàn đổi ngay trong khung, gợi ý chỉ đúng một nửa khung mà không ghi chú.
22. `lapBan` trùng lặp trả cùng Future kể cả input khác; `xemLai` trong lúc đang lập có thể bị kết quả lập ghi đè state/`lastHistoryId`. Khó gặp qua UI hiện tại.

### AI / riêng tư

23. Không retry tự động; lỗi 429/5xx chỉ báo mã số, không đọc body lỗi; Tarot/Kỳ Môn dialog lỗi không có nút Thử lại như Kinh Dịch.
24. Base URL dễ nhập sai: dán nguyên `.../chat/completions` sẽ thành `.../chat/completions/chat/completions`; URL có query/fragment cũng hỏng. Nên chuẩn hóa hoặc hướng dẫn rõ.
25. API key lưu chữ thường trong SharedPreferences; đã có `allowBackup=false` giảm rủi ro nhưng nên cân nhắc kho bảo mật hệ điều hành. Nút AI chưa có dòng nhắc câu hỏi/mô tả việc sẽ gửi tới endpoint người dùng cấu hình; lỗi mạng generic có thể kèm URL endpoint trong thông điệp.

## Đã kiểm và không thấy lỗi / không báo lại quyết đã chốt

- Kinh Dịch: placeholder `luanGiai` được ẩn đúng; `giaiThuong`/`giaiImage` không rỗng; đổi ngày 23:00 và giờ chi đúng biên; tháng nhuận dùng số tháng thường theo quyết đã chốt.
- Tarot: rút không trùng lá; lá ngược đang tắt theo quyết 02/12/2026; các trải 1/3 hành động/3 thời gian/Celtic Cross đủ vị trí.
- Tử Vi: ngày dương sai bị chặn bằng kiểm khứ hồi; âm lịch có kiểm khứ hồi gồm cờ nhuận; 9 sao lưu khi năm xem = năm sinh đã đúng ở ca 12/12/2026.
- Kỳ Môn: ô cung có `textScaler=1.0` + `FittedBox(scaleDown)`, padding 4dp; dải đầu bàn không ellipsis; chú giải dùng Wrap + ngựa; Dịch Mã chỉ rơi cung 8/6/2/4; Phản Ngâm đủ 3 mức; diễn giải đủ 40 mục có đường hiển thị; nhãn “chưa kiểm chứng” không còn trong `lib/`.
- Điều hướng dưới ở 320/360dp + 1,3× có công thức co nhãn hợp lý, vùng chạm khoảng 64×80dp ở 320dp.
- Lịch sử: migration v1→v2 không xóa dữ liệu; JSON hỏng hiện thẻ lỗi và xóa được; lịch sử rỗng có thông điệp riêng.
- AI Tarot/Kỳ Môn parse chống lộ JSON thô tốt; thiếu key/baseUrl/model báo tiếng Việt; bắt buộc HTTPS trừ localhost; timeout 60 giây có thông điệp riêng.

## Đề xuất thứ tự sửa

1. **Trước bàn giao/phát hành:** P0-2 (Kinh Dịch không lộ JSON thô) → P0-3 (Kỳ Môn mở lại thấy AI) → P0-1 (ghi công Font Awesome, gộp cùng đợt Credits/bản quyền nếu thứ tự việc cho phép; nếu bản chứa ngựa được phát hành trước đợt bản quyền thì phải làm ngay).
2. **Đợt sửa race/lịch sử:** S12 + S13 + S14 dùng một mẫu chống race/chống ghi nhầm chung cho 3 module → S10/S11 Tarot → S8 kiểm tra schema lịch sử → S16/S17 xóa từng bản ghi + phân trang/cache lịch sử.
3. **Đợt đúng quy ước/hiển thị:** S3 chi chân ô (sau khi chủ nhân chốt đổi theo nghiên cứu) → S4 kiểm chứng độ sáng tứ hóa bằng thêm lá web → S6 dialog cuộn → S7 tương phản theme sáng → S2 tiêu đề Kiền/Khôn → S9 biên năm xem.
4. **Độ bền/test:** S5 provider/asset → S15 trạng thái lỗi controller → S1 sửa test drag → chạy lại analyze/test ở mốc chốt sau khi cây ngừng thay đổi.
5. **Nhỏ/vệ sinh:** xác nhận nghĩa chung hai bộ Việt, dọn dead code/trường chết/golden failures, bổ sung test xoay màn/safe-area/cỡ chữ >1,3× và các lỗi nhỏ theo module.
