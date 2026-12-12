# Đề xuất cải tiến/sửa chữa từng module — Tinh Quẻ

> Ngày 09/12/2026. Chỉ nghiên cứu + đề xuất, không sửa code. Nền: bộ tài liệu
> `docs/nghien-cuu/` (tong-hop, tu-vi, tarot, kinh-dich-mai-hoa, repo-github)
> + đọc code 4 module. Không lặp lại 6 mục đợt 1 đang làm (ghi AI đúng
> historyId, đổi bộ Tarot không lệch ảnh/nghĩa, đường dẫn bộ bài tự thêm,
> cache diễn giải Tử Vi, dọn nhãn, golden glyph) trừ nêu phụ thuộc.
> "Buổi" ≈ nửa ngày làm tập trung gồm code + test, chưa gồm build/cài thật.

## Ba đề xuất đáng làm nhất mỗi module

**Kinh Dịch/Mai Hoa**
1. Luận Thể–Dụng + ngũ hành sinh khắc + quẻ hỗ offline, thay mục "Đoán
   giải" placeholder — trục luận cốt lõi Mai Hoa còn thiếu, tính được từ
   dữ liệu đã có, không cần nguồn văn bản mới.
2. Hiển thị giải nghĩa thoán từ đang bị ẩn (161 đoạn, 84.530 ký tự
   `thoanTuProse` giao diện không đọc) + bỏ tiêu đề mục rỗng.
3. Cấp đủ dữ kiện gốc cho AI (thoán từ, lời hào động, quẻ biến, Thể–Dụng)
   + kiểm tra đầu ra AI khớp quẻ/hào đã gieo, chống bịa.

**Tarot**
1. Lưu lịch sử lượt rút + thẻ lịch sử riêng — tab lọc "Tarot" hiện luôn
   trống; nền bắt buộc cho trải bài/AI sau này.
2. Trải bài có vị trí 1 lá / 3 lá + ô câu hỏi — rút 3 lá hiện chưa phải
   trải 3 lá.
3. Chuẩn hoá thuật ngữ nghĩa chung bộ mặc định Waite–Smith 1910 (tên cũ: Rider–Waite 1910) ("Bà" cho Page,
   "Nhà Ảo Ranh", "Xe Xa"… lệch phổ biến; sửa rẻ).

**Tử Vi**
1. Diễn giải phụ tinh/tạp diệu + vô chính diệu mượn sao đối cung — mỗi lá
   105 sao chỉ 14 chính tinh (13,3%) có nghĩa, 91 sao báo "Chưa có diễn
   giải", 19% cung vô chính diệu. Điều kiện: chủ nhân chốt mô hình phát
   hành vì dữ liệu CC BY-NC 4.0 cấm thương mại.
2. Chốt quy ước "năm xem" theo Tết âm + vá validation đầu vào — rẻ, chặn
   lệch tuổi/đại vận/lưu hóa quanh Tết.
3. Đọc được trên điện thoại: chú giải ký hiệu, nhóm sao trong chi tiết
   cung, hiện lưu hóa ở chi tiết.

**Core dùng chung**
1. Hoàn thiện ghi nguồn/credits khớp thực tế (bổ sung ziwei_core/
   ephemeris_lite MPL-2.0 + hai bộ bài, gỡ khai tinix/Wilhelm đã không còn
   trong asset, trang giấy phép gói) — rẻ, chặn rủi ro pháp lý lớn nhất.
2. Chốt đường phát hành Android: khóa ký release riêng, flavor bản Test
   tái lập được từ repo, quy ước tăng version.
3. Lịch sử bền trước dữ liệu hỏng + xóa đúng phạm vi (một bản ghi hỏng
   JSON hiện sập toàn danh sách; xóa toàn bộ xóa cả 3 loại dù đang lọc).

---

## 1. Kinh Dịch / Mai Hoa

Công thức lập quẻ theo giờ và hai số không sai lệch tài liệu nền. Vấn đề
nằm ở trục luận Thể–Dụng còn thiếu, nội dung có sẵn bị ẩn, placeholder
nổi bật, và prompt AI thiếu dữ kiện gốc.

### Sửa lỗi
| Mục | Bằng chứng | Lợi ích / rủi ro | Khó / chi phí | Test | Quyết chủ nhân |
|---|---|---|---|---|---|
| A1 Hiện `thoanTuProse`, bỏ tiêu đề rỗng | `ngtt_que.dart:116,133-157`; `ngtt_tab_loi_que.dart:19-30` không đọc trường; 161 đoạn/84.530 ký tự; tiêu đề "Văn ngôn" rỗng 62/64 quẻ | Đọc được nội dung đã có; rủi ro tab dài → khối mở rộng | Thấp / 0,5 buổi | Widget quẻ có prose thấy đoạn mẫu; quẻ 33 không tiêu đề rỗng | Không |
| A2 Tooltip quy ước ghi cứng mặc định | `ket_qua_page.dart:113-115` luôn "Tết/Tý khuya" dù setting Lập Xuân/Tý mở ngày mới (`lunar_service.dart:40-64`); kết quả không lưu snapshot quy ước | Lịch sử trung thực; bản ghi cũ ghi "không rõ quy ước" | TB-thấp / 0,5–1 | Gieo từng tổ hợp setting, tooltip khớp; JSON cũ đọc được | Không |
| A3 Màn gieo âm lịch cũ, không try/catch, thiếu nhãn tháng nhuận | `gieo_page.dart:34-55` nạp 1 lần initState; `LunarInfo.leapMonth` có mà không hiện | Thông tin trước bấm khớp lúc gieo | Thấp / 0,5 | Giả lập sát mốc giờ chi; setting lỗi vẫn hiện mặc định; tháng nhuận có nhãn | Không |
| A4 Dọn lệch asset/script/Credits | 64/64 `luanGiai` placeholder, `hao:[]`; `tools/build_kinh_dich_data.py:30-105` đòi nguồn đã mất, khôi phục nguồn cũ sẽ sinh lại tinix + fallback Wilhelm–Baynes; Credits `data_credits_page.dart:44-58` khai nguồn cũ | Tránh tái đưa nội dung rủi ro; Credits đúng thật | TB / 1–2 (nội dung thay thế riêng) | Script chạy sạch từ nguồn được phép; asset không placeholder; Credits khớp | **Có: bản quyền/phạm vi phát hành** |
| A5 Múi giờ Việt Nam thay giờ máy | `lunar_service.dart:36,45-49`, `kinhdich_controller.dart:66,91` dùng giờ địa phương máy | Cùng thời điểm cùng quẻ; rủi ro người ở nước ngoài kỳ vọng giờ địa phương | TB-thấp / 0,5–1 | Cùng mốc UTC, múi giờ máy khác nhau cho cùng kết quả | **Có: quy ước giờ VN hay địa phương** |
| A6 Validation + test 384 tổ hợp | `mai_hoa.dart:65-74` không kiểm quái 1–8/hào 1–6; test mới ghim vài ví dụ | Chặn lỗi tương lai, chứng minh mọi tổ hợp hợp lệ | Thấp / 0,5 | Property test 8×8×6; ngoài miền ném ArgumentError | Không |

### Cải tiến trải nghiệm
| Mục | Bằng chứng | Lợi ích / rủi ro | Khó / chi phí | Test | Quyết chủ nhân |
|---|---|---|---|---|---|
| B1 Thoán từ + lời hào động lên đầu màn kết quả | Khối lời hào đóng mặc định `ket_qua_page.dart:155-183`, hào động không tự mở; phần đọc ngay là Tượng + placeholder; không đường chi tiết quẻ biến | Thấy ngay dữ kiện chính; màn dài hơn → tóm tắt + mở rộng | TB-thấp / 1 | Widget thấy thoán từ/hào động không cần mở; chi tiết quẻ biến đúng | Phụ thuộc A4/C1 nội dung thay placeholder |
| B2 Tra cứu 64 quẻ + thẻ "Quẻ gần nhất" bấm được | Không màn danh sách/tìm 64 quẻ; thẻ chevron `home_page.dart:125-155` không onTap | Tận dụng kho 64 quẻ/386 hào | TB / 1–1,5 | Tìm có/không dấu, số, Hán tự; thẻ mở đúng bản ghi | Vị trí nút |
| B3 Câu hỏi trước khi gieo + lưu dấu vết | Câu hỏi chỉ ở màn kết quả, chỉ lưu khi gọi AI thành công `ket_qua_page.dart:211-224,298-338`; lịch sử không lưu âm lịch/giờ chi/quy ước | Đúng trình tự động tâm; kiểm chứng lại phép tính | TB / 1 (gộp A2) | Gieo không AI vẫn lưu câu hỏi; JSON cũ mở được | Không bắt buộc nhập (đề xuất) |
| B4 Dữ kiện gốc cho AI + kiểm đầu ra | Prompt `prompts.dart:13-18,40-48` chỉ cấp tượng quẻ gốc nhưng đòi luận hào động/quẻ biến; parser `ai_luan_giai.dart:49-67` không đối chiếu tên quẻ/hào | AI bám gốc, giảm bịa/lưu sai; prompt dài tốn token hơn | TB / 1–1,5 | Prompt chứa lời hào động/quẻ biến fixture; JSON sai quẻ bị cảnh báo/không lưu | Mức trích văn bản gửi AI, chấp nhận token |
| B5 Semantics sơ đồ hào + màn hẹp | `hao_glyph.dart:25-52` không Semantics; hai cột 120 + mũi tên dễ chật | Đọc màn hình nghe được hào; không tràn chữ lớn | Thấp / 0,5 | Semantics âm/dương/động; 320px + textScale lớn không overflow | Không |

### Thêm tính năng
| Mục | Bằng chứng | Lợi ích / rủi ro | Khó / chi phí | Test | Quyết chủ nhân |
|---|---|---|---|---|---|
| C1 Thể–Dụng + ngũ hành + quẻ hỗ offline ⭐ | Tài liệu nền mục 4–5.2: trục chính Mai Hoa, code chưa có; dữ liệu quái/hào/binary đã đủ (`que.dart:29-31`) | Mai Hoa đúng nghĩa, luận offline thay placeholder; quy ước trường phái phải ghim + nhãn "theo quy ước Mai Hoa", tránh khẳng định cát/hung quá mức | TB / 1,5–2,5 | Bảng ngũ hành 8 quái; hào 1–3/4–6 Thể-Dụng; đủ 5 quan hệ; ví dụ Độn 33 hào 5; 384 tổ hợp | **Có: mức khẳng định câu luận, luận quẻ hỗ/biến ngay hay sau** |
| C2 Tóm tắt offline có cấu trúc | Đã có thoán từ/lời hào/tượng/giải nghĩa nhưng chưa ghép theo lần gieo | Không AI vẫn có bản đọc mạch lạc; câu nối phán đoán thành nội dung mới cần duyệt | TB / 1–1,5 sau C1+B1 | Fixture Độn 33 hào 5 đúng thoán/hào/biến Lữ 56 | **Có: mẫu câu nối, độ dài** |
| C3 Phép ba số + nhãn Random máy sinh | Tài liệu mục 3.3; app chỉ hai số, Random 1–999 `gieo_page.dart:67-71` | Thêm lối lập quẻ quen; màn gieo phức tạp hơn | Thấp-TB / 0,5–1 | Ba số đúng thượng/hạ/hào, dư 0→8/8/6 | **Có: phạm vi/trường phái** |
| C4 Quẻ đối/đảo trong chi tiết | Tài liệu mục 4.3; binary đủ tính | Học/tra cứu sâu; dễ loãng trọng tâm → để trong chi tiết | Thấp / 0,5–1 sau B2 | Đối đảo 6 bit; đảo lật thứ tự; liên kết đúng King Wen | Phạm vi học thuật |

Thứ tự module: A1 → C1 → B1 → B4 → A2+B3 → A4 → B2 → A3/A5/A6/B5 → C2/C3/C4.

---

## 2. Tarot

Khung 78 lá đúng, hai bộ đủ ảnh + nghĩa xuôi/ngược 78/78, rút không trùng.
Lá ngược tắt theo quyết 02/12/2026, không coi là lỗi.

### Sửa lỗi / độ bền
| Mục | Bằng chứng | Lợi ích / rủi ro | Khó / chi phí | Test | Quyết chủ nhân |
|---|---|---|---|---|---|
| S1 Lưu lịch sử lượt rút + thẻ riêng ⭐ | Phân loại 'tarot' khai `history_repository.dart:27`, chip lọc `history_page.dart:16-20` nhưng `lib/tarot/` không gọi add; thẻ lịch sử chỉ tách tuvi, tarot sẽ rơi nhánh Kinh Dịch báo không đọc được | Khép vòng ngang 2 module; nền cho trải bài/AI; chốt lưu khi lật tránh lượt thử | TB / 1 | Controller lưu đúng JSON {cardId, deckId, vị trí}; thẻ mở lại đúng lá/bộ; bản ghi hỏng không crash | Lưu khi lật hay rút; phụ thuộc deckId đợt 1 (đã có) |
| S2 Ảnh chi tiết decode nhỏ → mờ | `la_chi_tiet_page.dart:39` không truyền width, mặc định 120, khung tới 320dp; cacheWidth tính từ 120 | Ảnh chi tiết sắc nét | Thấp / <0,5 | cacheWidth ≥ bề rộng × dpr | Không |
| S3 Bộ tự thêm hỏng bị bỏ im lặng | `tarot_deck_repository.dart:76-102` nuốt lỗi; ≥1 lá là nhận; không kiểm mặt lưng; trùng id lá/id bộ không loại → rút trùng lá, select khớp bộ đầu | Tự thêm bộ dùng được thật, chẩn đoán rõ; đổi kiểu trả repository | TB / 1, sau mục đường dẫn đợt 1 | Manifest trùng/thiếu → chẩn đoán đúng; bộ hợp lệ không đổi | Không |
| S4 Trạng thái lật không nhất quán | `_daLat` state cục bộ `tarot_home_page.dart:20`; trộn sau lật vẫn ngửa; rời tab quay lại úp xuống | Nghi thức nhất quán | Thấp / 0,5 | Trộn sau lật → úp; dựng lại màn giữ trạng thái | Trộn có úp lá (đề xuất có) |

### Cải tiến trải nghiệm / nội dung
| Mục | Bằng chứng | Lợi ích / rủi ro | Khó / chi phí | Test | Quyết chủ nhân |
|---|---|---|---|---|---|
| U1 Chuẩn hoá thuật ngữ nghĩa chung ⭐ | tarot.md 1.4–1.5: Page="Bà", "Nhà Ảo Ranh", "Xe Xa", "Trọng" thay Ẩn chính; bộ mặc định Waite–Smith 1910 | Tin cậy nội dung, rẻ; test khoá tên phải cập nhật; nguồn đối chiếu CC BY phải ghi công | Thấp kỹ thuật / 0,5–1 biên tập | Test nội dung + danh sách tên đã chốt | **Có: tên lạ là chủ ý hay lỗi; chốt hệ thuật ngữ** |
| U2 Lật từng lá + accessibility | Chỉ lật tất cả; mặt lưng không Semantics; Semantics lá không khai onTap | Đúng nghi thức, dùng TalkBack; gộp state S4 | Thấp-TB / 0,5–1 | Lật từng lá nghĩa hiện dần; ensureSemantics | Không |
| U3 Ô số lá phản hồi nhất quán | >10 có SnackBar, 0/âm kẹp im lặng, trống thành 3; không formatter | Chip 1/3/5/7/10, hết nhập sai lặng lẽ; gắn trải bài sau | Thấp / 0,5 | Chip rút đúng số; nhập sai có phản hồi | Bỏ nhập tay thì hỏi |
| U4 Nén ảnh Thái Dương 11 MB | Tổng Tarot 17 MB APK; hiển thị tối đa ~320dp | APK nhẹ vài MB; rủi ro chất lượng | Thấp / 0,5 | Đủ 78 file; xem trực quan vài lá | Duyệt mức nén sau xem mẫu |

### Thêm tính năng
| Mục | Bằng chứng | Lợi ích / rủi ro | Khó / chi phí | Test | Quyết chủ nhân |
|---|---|---|---|---|---|
| F1 Trải 1 lá + 3 lá + câu hỏi ⭐ | Rút tự do không vị trí/câu hỏi (tarot.md 3.4, 6, 7.2); nghĩa liệt kê rời | Giá trị cốt lõi Tarot; chạm model/UI/lịch sử, gán vị trí trước khi rút | TB-cao / 2–3 | Đúng số lá/vị trí không đổi khi trộn/đổi bộ; lịch sử mở lại đúng | **Có: danh sách trải đợt đầu + tên vị trí** |
| F2 Thư viện 78 lá | Chỉ xem chi tiết lá đã rút; nhóm/số lá không hiện UI | Học/tra cứu, tận dụng nghĩa đủ | Thấp-TB / 1 | Lưới đủ 78, lọc/tìm đúng, chi tiết đúng bộ | Không |
| F3 AI luận giải Tarot | Kinh Dịch có AI, Tarot không; chưa historyId (S1) | Đồng bộ 3 module, tổng hợp quan hệ lá; chi phí/độ trễ API | TB / 1–2 sau S1, tốt sau F1 | Mock AI lưu/đọc lịch sử; lỗi mạng không mất lượt | **Có: duyệt phạm vi AI Tarot** |
| F4 Hồ sơ giấy phép bộ bài | Thái Dương "Tự thiết kế" cần xác nhận quyền; mặt lưng Waite–Smith 1910 tác phẩm riêng; tên hiển thị Waite–Smith 1910 (tên cũ Rider–Waite 1910) | Gỡ nghẽn phát hành | Thấp / 0,5 + xác nhận | Đối chiếu manifest ↔ hồ sơ | **Có: xác nhận quyền Thái Dương** |

Ghi chú lá ngược: giữ tắt; Thái Dương có `tuKhoaNguoc` đủ 78 nhưng model
không nạp — nếu sau này bật thì nạp cùng lúc, chốt tỉ lệ/mô hình nghĩa ngược.

Thứ tự module: S1 → F1 → U1 → S2 → S4+U2 → S3 → F2 → F3 → U3 → F4 → U4.

---

## 3. Tử Vi

Đúng khung lối Việt (GMT+7, Tý 23h mở ngày mới, tháng nhuận như tháng
trước, tứ hóa Canh Đồng Khoa–Âm Kỵ). Khoảng trống lớn: diễn giải phụ tinh,
vận hạn, đọc lá trên điện thoại.

### Sửa lỗi / rủi ro đúng–sai
| Mục | Bằng chứng | Lợi ích / rủi ro | Khó / chi phí | Test | Quyết chủ nhân |
|---|---|---|---|---|---|
| B1 Năm xem mốc Tết âm | `namXem` mặc định năm dương `tuvi_input.dart:22`; tuổi/lưu hóa theo năm dương `tuvi_engine.dart:156,210-212`; tháng 1–2 trước Tết lệch 1 năm | Đúng quy ước năm âm; đổi nghĩa bản ghi cũ, ghi ledger Q8 | TB / 1 | Sinh trước Tết xem trước/sau Tết tuổi + can lưu hóa | **Có: mốc Tết (đề xuất) hay 1/1; lịch sử cũ** |
| B2 Validation đầu vào | Chỉ kiểm dương 1900–2199 `tuvi_input.dart:81-91`; âm ngoài dải, namXem 9999, sinh tương lai lọt; cờ nhuận dính khi đổi lịch; lỗi hiện nguyên văn tiếng Anh | Chặn lá vô nghĩa, lỗi tiếng Việt | Dễ / 0,5 | Âm ngoài dải, namXem trần, sinh tương lai, đổi lịch xóa nhuận | Trần năm xem/tuổi |
| B3 Sao lạ bỏ lặng lẽ | Sao không map bị continue `tuvi_engine.dart:186-187`; Chủ Mệnh/Thân rỗng `''`; nâng ziwei_core đổi key sẽ mất sao âm thầm | Lỗi lộ ở test; runtime bỏ qua có kiểm soát, không ném cứng | Dễ / 0,5 | Quét 60 can-chi × nam/nữ × giờ: đủ 14 chính tinh, không key lạ | Không |
| B4 Credits MPL-2.0 | Thiếu ziwei_core/ephemeris_lite `data_credits_page.dart:85-98`; URL/mô tả nguồn chưa khớp; test ghim 9 mục | Tuân thủ ghi công, hồ sơ phát hành sạch; đối chiếu dọn nhãn đợt 1 | Dễ / 0,5 | Credits đủ MPL, URL đúng, credit line đúng | **Có: mô hình phát hành/CC BY-NC** |
| B5 Pipeline diễn giải không tái lập/độ phủ | `tools/build_tuvi_dien_giai.py:12` đường Windows cứng, trùng khóa ghi đè lặng lẽ, thiếu nửa dataset vẫn "thành công"; test loader spot-check 1 mục; asset 2.016 mục không test ghim | Nhập thêm dữ liệu an toàn | Dễ / 0,5 | Độ phủ 14×12×12 khóa không rỗng; script assert + báo trùng | Không |
| B6 Lịch sử trùng + lỗi lưu nuốt | Mỗi lần lập thêm bản ghi kể cả y hệt; `unawaited` không try/catch; mở lại lập lại từ input nên quy tắc đổi lá cũ đổi theo, không phiên bản quy tắc | Lịch sử gọn, biết quy ước lúc lập | TB / 1, sau đợt 1 historyId | Lập 2 lần cùng input → 1 bản ghi; repo lỗi UI báo nhẹ; có phienBanQuyTac | Gộp trùng hay giữ mọi lượt; đóng băng lá hay cập nhật |

### Cải tiến trải nghiệm
| Mục | Bằng chứng | Lợi ích / rủi ro | Khó / chi phí | Test | Quyết chủ nhân |
|---|---|---|---|---|---|
| U1 Chú giải ký hiệu + trợ năng lưới | Lưới 720 thu FittedBox `la_so_page.dart:305-314`, chữ 9pt → ~4,5pt hiệu dụng; không chú giải M/V/Đ/B/H, [L]/[Q]/[K]/[Kỵ], Tuần/Triệt; không Semantics | Người mới đọc được lá; giữ bố cục 4×4, chú giải dưới lưới | TB / 1–1,5 gồm máy thật | Có chú giải + semantics 12 cung; 360dp/chữ lớn không mất sao | Đổi bố cục truyền thống cần duyệt mẫu |
| U2 Chi tiết cung nhóm sao + lưu hóa | Liệt kê thứ tự engine quét; subtitle chỉ tứ hóa sinh năm, không lưu hóa; 91/105 sao mở ra "Chưa có diễn giải" | Đọc theo chính→phụ→tạp→vòng, đủ hóa | Dễ-TB / 0,5–1 | Thứ tự nhóm; lưu hóa hiện nhãn; sao chưa nghĩa không cửa chết | Không |
| U3 Đổi năm xem trên lá | Đổi năm phải về form lập lại + sinh lịch sử mới; đại vận chỉ chữ | Xem vận 1 chạm; chốt B1 trước | TB / 1 | Đổi năm cập nhật tuổi/vận/lưu hóa, không thêm lịch sử | Phụ thuộc B1; lưu năm cuối không |
| U4 Cảnh báo bối cảnh sinh | Cố định GMT+7 không hỏi nơi sinh; sinh ngoài VN/miền Nam trước 1975, sát ranh giờ chi, không rõ giờ sinh không gợi ý | Tránh lá sai âm thầm; cảnh báo lịch sử cần nguồn chắc | Dễ 0,5 cảnh báo; đầy đủ 1,5–2 | Cảnh báo năm <1975/sinh ngoài VN; lá giờ kề | Phạm vi cảnh báo hay nhập múi giờ |
| U5 Form nhập nhanh, giữ nháp | 7 ô số gõ tay, không formatter, rời màn mất nhập, tên không giới hạn | Nhập nhanh ít sai; nháp ngày sinh là dữ liệu cá nhân | TB / 1 | Picker dương lịch, giới hạn tên, khôi phục nháp | Lưu nháp ngày sinh không |

### Thêm tính năng
| Mục | Bằng chứng | Lợi ích / rủi ro | Khó / chi phí | Test | Quyết chủ nhân |
|---|---|---|---|---|---|
| F1 Diễn giải phụ tinh/tạp diệu + vô chính diệu ⭐ | 91/105 sao chưa nghĩa; nghĩa nền rỗng; 19% cung vô chính diệu; spec dự định minor-star 662 mục chưa nhập; sao vòng 36/105 có thể vẫn thiếu | Khoảng trống lớn nhất; **CC BY-NC**, chất lượng text chưa kiểm, mượn sao là quy ước trường phái | TB / 2–3 sau B5 | Độ phủ % sao có nghĩa đo được; vô chính diệu hiện sao mượn + nhãn; asset đủ khóa | **Bắt buộc: mô hình phát hành, quy ước mượn sao, tự viết nghĩa thiếu** |
| F2 Tam phương tứ chính | Phái Tam Hợp nhưng app không gom tam hợp/xung chiếu/giáp | Đúng cách đọc đã chọn, không nội dung mới; màu phải kèm viền/nhãn | TB / 1–1,5 | Ánh xạ đủ 12 cung; chọn Mệnh đánh dấu Tài/Quan/Di | Không |
| F3 Cách cục 37 pattern + nghĩa tứ hóa/12 cung | Dataset có pattern/four-transformations, app chưa; nghĩa 12 cung phải tự viết | Lớp tổng hợp người dùng muốn đọc; khớp sai luận sai tự tin; CC BY-NC | Khó / 2–4 | Mỗi cách cục ca dương + ca âm; rà 14 fixture | **Bắt buộc: CC BY-NC, duyệt text, danh sách cách cục** |
| F4 Vận hạn đầy đủ sao lưu/tiểu vận | Chỉ tứ hóa lưu can năm; chưa sao lưu/cung lưu niên/đại vận tứ hóa/tiểu vận; bẫy tên sao lưu trùng sao gốc, model chỉ có `ten` → cần `key` ổn định trước | Xem năm tới là nhu cầu lõi; tranh cãi tiểu hạn vs lưu Thái Tuế; ô cung chật thêm | Khó / 3–4 | Fixture sao lưu nguồn đối chiếu; không trùng khóa natal/lưu; điệp hóa đúng nhãn | **Bắt buộc: tiểu vận hay lưu Thái Tuế, phạm vi sao lưu; phụ thuộc B1** |
| F5 AI luận giải Tử Vi | Spec dự định prompt riêng chưa có; màn chào hứa "kèm luận giải sâu bằng AI" hơn tính năng thật | Tổng hợp tam hợp/tứ hóa/vận; gửi ngày giờ sinh ra ngoài, AI bịa sao nếu prompt không khóa | TB-khó / 2–3 sau historyId đợt 1 | Prompt đủ dữ kiện khóa, ẩn họ tên nếu chọn; parse lỗi có đường lui | **Bắt buộc: làm AI không, dữ kiện gửi, ẩn danh** |
| F6 Xuất/chia sẻ lá số | Không share/clipboard/xuất ảnh; chụp màn hình chữ nhỏ | Gửi lá cho người khác; chứa họ tên/ngày sinh cần cảnh báo | TB / 1–1,5 | Ảnh 12 cung nét; text ẩn tên nếu chọn | Phạm vi ảnh/text, mặc định ẩn tên |

Thứ tự module: B4+B2+B3/B5 (~2 buổi) → B1 → U3 → U1+U2 → F2 → F1 (sau chốt
CC BY-NC) → F4/F5/F3/F6/U4/U5/B6.

---

## 4. Core dùng chung

### Sửa lỗi / rủi ro
| Mục | Bằng chứng | Lợi ích / rủi ro | Khó / chi phí | Test | Quyết chủ nhân |
|---|---|---|---|---|---|
| L1 Credits khớp thực tế ⭐ | 9 mục thiếu ziwei_core/ephemeris_lite + hai bộ bài, vẫn khai tinix/Wilhelm đã gỡ `data_credits_page.dart:36-99`; URL không bấm được; chưa showLicensePage | Hết rủi ro ghi nguồn; ghi sai giấy phép nếu chưa xác minh | Thấp / 0,5 | Credits đủ bắt buộc, không mục đã gỡ; mắt máy thật | Quyền Thái Dương; phạm vi phát hành; gộp dọn nhãn đợt 1 |
| L2 Đường phát hành Android ⭐ | Release ký debug key `build.gradle.kts:34-36`; version 1.0.0+1 đứng yên; không flavor nên bản Test không tái lập từ repo; chưa minify/shrink; chưa adaptive icon; heap gradle 8G trên máy 7,8GB | Cập nhật đè lâu dài, Test/thật tách bạch; mất keystore mất cập nhật, minify có thể hỏng plugin | TB / 1 + cất khóa | Release + Test cài song song; cài đè giữ lịch sử; apksigner | **Tạo/cất khóa ký, chốt applicationId, phạm vi phát hành** |
| L3 Bản ghi hỏng sập danh sách lịch sử ⭐ | `_fromRow` ép kiểu/jsonDecode không bọc lỗi `history_repository.dart:133-141`; một dòng hỏng cả tab báo lỗi thô | Bản ghi lành vẫn xem/xóa được | Thấp / 0,5 | Chèn JSON hỏng → danh sách hiện + thẻ lỗi | Không |
| L4 Xóa lịch sử sai phạm vi | Xóa toàn bộ cả 3 loại dù đang lọc; `delete(id)` có mà UI không dùng; chip Tarot luôn trống, thẻ Tarot tương lai rơi nhánh Kinh Dịch | Hết mất toàn bộ do 1 bấm | Thấp-TB / 0,5–1 | Xóa 1 không đụng khác; xóa theo loại chỉ mất loại đó | Hợp đồng thẻ theo phanLoai trước lịch sử Tarot |
| L5 Luồng AI bấm đúp/không hủy/mất kết quả | Nút khóa sau await nạp setting → gọi 2 lần; không hủy; thoát màn kết quả không lưu dù tốn quota; close chỉ đường thành công | Không tốn quota oan, kết quả luôn lưu | TB / 1, nối tiếp historyId đợt 1 | Bấm đúp gọi 1 lần; rời màn vẫn ghi; hủy không ghi | Không |
| L6 Lỗi AI chưa phân biệt nguyên nhân | 404/429/5xx gộp "API trả lỗi", bỏ thân lỗi; content mảng/reasoning coi rỗng; không xét finish_reason; timeout 60s; lỗi mạng hiện nguyên `$e` | Tự sửa cấu hình; hiện thông điệp nhà cung cấp phải lọc key; không tự retry POST tính tiền | Thấp-TB / 0,5–1 | Client giả 404/429/500 đúng thông điệp; content mảng đọc được; length có cảnh báo | Không |
| L7 Cài đặt lưu sai vẫn báo thành công | Lưu không kiểm tra URL/model `settings_page.dart:59-72`; nạp hỏng quay vô hạn; ô key chưa tắt tự sửa chữ; thoát chưa lưu không cảnh báo | Biết sai tại chỗ nhập | Thấp / 0,5 | URL http ngoài localhost báo lỗi không lưu; lỗi nạp có thử lại | Không |
| L8 Cổng chào + lỗi toàn cục mỏng | first_launch_gate không bọc lỗi prefs → kẹt splash; chưa nhắc Tarot; không FlutterError.onError; lỗi thô `$e` nhiều nơi; chưa đọc lại miễn trừ trong Cài đặt | Không kẹt app, lỗi thân thiện | Thấp / 0,5 | Prefs ném lỗi vẫn vào app/thử lại; mục miễn trừ trong Cài đặt | Chữ giới thiệu thuộc dọn nhãn đợt 1 |

### Cải tiến trải nghiệm / chất lượng
| Mục | Bằng chứng | Lợi ích / rủi ro | Khó / chi phí | Test | Quyết chủ nhân |
|---|---|---|---|---|---|
| C1 API key secure storage | Key chữ thường SharedPreferences `settings_repository.dart:54,69,78`; allowBackup=false giảm rủi ro; chưa nói dữ liệu nào gửi AI | Key mã hóa Keystore; thêm phụ thuộc native, di trú phải giữ key cũ | TB / 1 gồm máy thật | Nâng cấp key còn nguyên | Phạm vi phát hành; duyệt phụ thuộc mới |
| C2 Phân trang lịch sử, thẻ Tử Vi lập lại mỗi vẽ | Nạp toàn bộ không limit; thẻ Tử Vi `TuViEngine.lap` trong build dù tóm tắt đã lưu | Cuộn mượt lịch sử lớn | Thấp-TB / 0,5–1 | DB 500 bản ghi đo mở tab; tải thêm không trùng/thiếu | Không |
| C3 Cài đặt mọi tab + điều hướng nhất quán | Bánh răng chỉ tab Kinh Dịch; router 4 tab + settings không errorBuilder; chi tiết Navigator.push thủ công, không restoration | Tìm cài đặt mọi tab; nền cho deep link | TB / 1 phần nút+errorBuilder; go_router chi tiết 1–2 riêng | Vào Cài đặt 4 tab; đường lạ màn lỗi thân thiện | Không |
| C4 Theme gộp + chọn giao diện | dark/light lặp ~95 dòng mỗi bên; ColorScheme thiếu trường đang dùng; thiếu theme chip/switch/dialog; themeMode system cố định; test theme 1 test 4 màu | Nhất quán hai chế độ, chọn nền tối; đổi màu ngoài ý muốn cần ảnh đối chiếu | Thấp-TB / 1 | Tương phản cặp chữ/nền; chụp sáng/tối máy thật; chữ 1,3× không vỡ | Mặc định hệ thống hay tối |
| C5 Khung migration + phiên bản payload | DB version 1 chỉ onCreate; JSON không schemaVersion; ngay_gio ISO không múi giờ | Nâng cấp không mất lịch sử; làm trước đổi schema đầu | Thấp-TB / 0,5 | DB fixture v1 mở bằng code mới nguyên vẹn | Trước T1/T3/lịch sử Tarot |
| C6 Tách AI Kinh Dịch khỏi Core | `core/ai/prompts.dart` import model Kinh Dịch; cài đặt phân mảnh 3 nơi mở prefs | Thêm AI module mới không chép code; chỉ làm khi module 2 cần AI | TB / 1–2 gắn đợt AI Tarot/Tử Vi | Test xanh sau di chuyển; parser dùng chung | Lộ trình AI; ghim ziwei_core 1.1.0 làm kèm đợt nào cũng được |

### Thêm tính năng
| Mục | Bằng chứng | Lợi ích / rủi ro | Khó / chi phí | Test | Quyết chủ nhân |
|---|---|---|---|---|---|
| T1 Ghi chú + tìm kiếm lịch sử | Cột ghi_chu + updateGhiChu có, UI không dùng; thẻ không hiện câu hỏi/huy hiệu AI | Lịch sử thành nhật ký tra cứu | Thấp-TB / 1 | Ghi-sửa-xóa ghi chú; tìm lọc đúng | Không |
| T2 Mẫu nhà cung cấp AI + kiểm tra kết nối | Người dùng tự biết Base URL/model chính xác, sai chỉ biết khi gọi thật | Ít cấu hình sai; mẫu phải bảo trì | TB / 1–1,5 | Kiểm tra kết nối giả thành/thất bại; thật với nhà cung cấp đang dùng | Danh sách nhà cung cấp hỗ trợ sẵn |
| T3 Xuất/nhập lịch sử + cài đặt | allowBackup=false + không xuất file → đổi máy mất hết | Sao lưu thủ công; file chứa dữ kiện cá nhân, mặc định không xuất key | TB / 1,5–2 sau C5 | Xuất→xóa→nhập khớp; file hỏng từ chối êm | Xuất key không, định dạng |
| T4 AI streaming + hủy thật | stream:false, chờ trọn 60s không tiến triển | Cảm giác nhanh, hủy tiết kiệm quota; parse SSE, JSON chỉ hoàn chỉnh cuối | TB-cao / 2 sau L5 | Luồng giả từng đoạn, hủy/lỗi giữa luồng | Chỉ khi chờ AI là vấn đề thật |

---

## Lộ trình chung đề xuất theo đợt

### Đợt 2 — sửa lỗi thật + độ bền (ngay sau đợt 1, ~5–6 buổi)
- Core: L1 credits + L3 bản ghi hỏng + L4 xóa đúng phạm vi + L7 kiểm tra
  cài đặt + ghim ziwei_core (~2 buổi).
- Tử Vi: B2 validation + B3 test quét sao + B5 độ phủ asset (~1,5 buổi;
  B4 credits gộp L1).
- Kinh Dịch: A1 hiện thoanTuProse + A3 màn gieo + A6 test 384 tổ hợp
  (~1,5 buổi).
- Tarot: S2 ảnh chi tiết + S4 trạng thái lật (~1 buổi).
Lý do: toàn lỗi người dùng chạm được, rẻ, không cần quyết nội dung lớn.

### Đợt 3 — giá trị cốt lõi từng module (~8–11 buổi, cần vài quyết định)
- Kinh Dịch C1 Thể–Dụng/quẻ hỗ + B1 màn kết quả + B4 dữ kiện AI.
- Tarot S1 lịch sử + U1 thuật ngữ + U2 lật từng lá; F1 trải 1/3 lá nếu
  chủ nhân chốt danh sách trải.
- Tử Vi B1 năm xem Tết (chốt trước) + U1/U2 đọc lá + F2 tam phương tứ chính.
- Core L5/L6 luồng + lỗi AI, C5 khung migration trước lịch sử Tarot.

### Đợt 4 — nội dung/tính năng lớn (chờ quyết định chủ nhân)
- Tử Vi F1 diễn giải phụ tinh, F3 cách cục, F4 vận hạn, F5 AI — chặn bởi
  mô hình phát hành/CC BY-NC, quy ước trường phái, dữ kiện gửi AI.
- Tarot F3 AI, F2 thư viện; Kinh Dịch C2 tóm tắt offline, B2 tra cứu 64 quẻ.
- Core T1 ghi chú/tìm kiếm, T2 mẫu AI, T3 xuất/nhập, C3/C4 điều hướng/theme.

### Đợt phát hành — khi chốt hướng công khai/thương mại
- Core L2 khóa ký/flavor/version/icon + C1 key an toàn + L1/F4 hồ sơ quyền.
- Kinh Dịch A4 dọn script/Credits/nguồn; quyết giaiThuong/luanGiai.
- Điều kiện tiên quyết: chốt mô hình phi thương mại hay thương mại
  (CC BY-NC Tử Vi), quyền bộ Thái Dương, applicationId cuối cùng.

## Quyết định cần chủ nhân chốt (gộp)
1. Mô hình phát hành: cá nhân / công khai miễn phí / thương mại — quyết
   mức gấp credits, key an toàn, xử lý CC BY-NC và nội dung Kinh Dịch.
2. Khóa ký release + applicationId cuối cùng.
3. Quyền bộ bài Thái Dương; thuật ngữ Tarot tên lạ chủ ý hay lỗi.
4. Kinh Dịch: mức khẳng định luận Thể–Dụng, giờ Việt Nam hay địa phương,
   mức trích văn bản gửi AI.
5. Tarot: danh sách trải bài đợt đầu, lưu lịch sử khi lật hay rút, AI Tarot.
6. Tử Vi: năm xem mốc Tết, tiểu vận hay lưu Thái Tuế, AI + dữ kiện gửi ra.
7. Core: giao diện mặc định, xuất sao lưu kèm key hay không, nhà cung cấp
   AI hỗ trợ sẵn.
