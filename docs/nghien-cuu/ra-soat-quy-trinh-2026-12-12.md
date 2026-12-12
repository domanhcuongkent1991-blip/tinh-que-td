# Rà soát quy trình làm việc Tinh Quẻ — 12/12/2026

> Chỉ nghiên cứu + đề xuất. Không sửa code/tài liệu/quy trình, không cài
> thêm skill/plugin, không push. Căn cứ: `~/AGENTS.md`,
> `docs/nghien-cuu/` (27 file, ~6.420 dòng), `BUILD-NOTES.md`,
> `~/workspace/custom-skills/` (46 skill), `~/workspace/skill-log/`,
> `~/MEMORY.md`, báo cáo đối chiếu/bug/bản quyền 12/12/2026 và lịch sử
> sự cố trong phiên làm app.

**Phân tầng bằng chứng:** mục ghi **[Bằng chứng]** là sự kiện/số đo kiểm
được trên đĩa hoặc trong báo cáo; **[Nhận định]** là suy luận của người
rà soát; **[Giới hạn]** ghi ở cuối.

---

## 1. Rà soát từng khâu quy trình

| Khâu | Đang làm thế nào | Bằng chứng hiệu quả / vấn đề | Điểm nghẽn |
|---|---|---|---|
| Phỏng vấn chốt quyết | Hỏi từng câu kèm đề xuất + nút bấm (`decision_interview`); Kỳ Môn chốt 12/12 quyết trước khi code | **[Bằng chứng]** 12 quyết Kỳ Môn ghi biên bản, code đợt 1 không phải quay lại hỏi các điểm đã chốt. Sáng 12/12 phỏng vấn tiếp 5 câu, quyết nhanh trong ~4 phút | Quyết mới phát sinh giữa chuyến (diễn giải, gỡ nhãn, Phản Ngâm) không có mẫu ghi quyết bổ sung vào brief |
| Nghiên cứu dữ liệu | Giao đội nghiên cứu riêng, ghi `docs/nghien-cuu/`, phân tầng xác minh/tổng hợp/tranh cãi | **[Bằng chứng]** Nghiên cứu Tử Vi/Tarot/Kinh Dịch/Kỳ Môn đều có tài liệu; nhưng Phản Ngâm bị **tự suy định nghĩa** (can khắc can) không nguồn ủng hộ, chỉ phát hiện khi đối chiếu MIT + tra cứu lại 12/12. Độ sáng tứ hóa còn 40/48 ô chưa biết, chi chân ô nghiên cứu sau khi đã code | Tra cứu dữ liệu đặc thù làm **sau** khi đề xuất/code ở một số điểm, chưa thành cổng bắt buộc trước thiết kế |
| Thiết kế / mẫu duyệt | Vẽ mẫu ảnh, chủ nhân duyệt rồi mới code (lá số, bàn Kỳ Môn) | **[Bằng chứng]** Mẫu bàn Kỳ Môn duyệt 21:57 11/12, code theo mẫu, hết cắt chữ "...". Mẫu lá số tương tự | Script vẽ mẫu viết lại từng lần (`ve_mau.py`, `ve_mau_4.py`, `ve_mau_ban_ky_mon.py`), chưa có khuôn chung; mẫu tĩnh không kiểm cỡ chữ hệ thống 1,3× nên bàn vẫn gãy dòng trên điện thoại thật |
| Chia làn code | Quy trình nhanh 09/12: đóng băng brief, 2–3 làn theo vùng file, test hẹp, 1 người tích hợp | **[Bằng chứng]** Chuyến Kỳ Môn "làm luôn 1 thể" 5 làn + tích hợp xong trong đêm, test 468/0. Nhưng chuyến P0+P1 sáng 12/12 bị **bổ sung phạm vi 4 lần giữa chừng** (diễn giải, gỡ nhãn, Phản Ngâm, cổng web) — trái quy tắc đóng băng brief của chính quy trình nhanh | Brief không được đóng băng lại/phiên bản hóa khi phạm vi đổi; đội tích hợp gánh rủi ro phạm vi phình |
| Test | Test hẹp từng làn + test toàn bộ 1 lần lúc tích hợp; golden ảnh glyph/ngựa | **[Bằng chứng]** Test tăng 446 → 468 → 471 → 493, toàn bộ xanh. Nhưng soát bug vẫn tìm **45 nhóm bug, 3 chặn phát hành**; 1 test drag trượt mục tiêu mà vẫn đạt (báo cáo bug S1); golden glyph rớt nhiều ngày chỉ vì ảnh chuẩn cũ theo phiên bản Flutter | Test xanh đo được "không hồi quy cái đã ghim", không đo được race AI/lịch sử, JSON hỏng, cỡ chữ lớn — các lớp lỗi chưa có test |
| Soát bug | Mới thành quy tắc 12/12 sau lượt soát đầu tiên | **[Bằng chứng]** Lượt đầu tìm 45 nhóm bug dù test 493/0. Nhưng soát chạy **song song** lúc cây code đang bị sửa cho cổng đối chiếu/build: version đổi 2004→2005 giữa lượt soát, file dump tạm xuất hiện rồi biến mất, số liệu phải ghi "mốc lúc soát, cần chạy lại" | Chưa có mốc đóng băng cây code (snapshot/commit) cho đội soát; kết quả soát không gắn được với một bản code cố định |
| Đối chiếu web | Lập quẻ/lá số trên tuvivietnam.vn/phongthuythanglong.vn cùng khung giờ, lấy web làm chuẩn; mới thành cổng nghiệm thu 12/12 | **[Bằng chứng]** Đối chiếu 07:15 12/12 phát hiện: thiếu 9 sao lưu, độ sáng tứ hóa lệch 4/4, chi chân ô lệch 12/12, chữ bàn gãy dòng. Trước đó đối chiếu lá mẫu/B7 cũng bắt được lệch thật | Cổng này thêm **sau** khi đã build/giao nhiều bản; trang web dùng form JS, đội code không tự lập được, phải chờ phiên chính chạy trình duyệt — điểm nghẽn phối hợp |
| Build | Gradle trực tiếp offline, kho local-maven, 1 APK cuối, báo versionName+versionCode+giờ build | **[Bằng chứng]** Build thành công lặp lại (2002→2005). Nhưng 2 sự cố build 2003 + 4 sự cố build 2004: VM thay mới mất cache, settings thiếu local-maven, launcher chèn `-Xmx64m`, thiếu javaagent, thiếu engine jar, quên cờ split suýt giao nhầm APK cũ. Cấu hình tạm phải sửa tay rồi khôi phục tay; version phải sửa tay cả `pubspec.yaml` lẫn `android/local.properties` | Đường build phụ thuộc trí nhớ/bài học ghi tay, chưa có script build một lệnh tự kiểm tra các điều kiện đã biết |
| Bàn giao | Gửi APK kèm phiên bản, chủ nhân test điện thoại thật kèm ảnh | **[Bằng chứng]** Quy tắc đánh số versionName theo mã bản (1.0.0-2004) chốt sau khi chủ nhân chỉ ra versionCode không hiện trên điện thoại. Tin giao APK 2002 bị hệ thống an toàn gỡ 2 lần, phải gửi lại bản gọn | Chưa có checklist bàn giao cố định (phiên bản, mã băm, bảng đối chiếu, bug chặn còn mở, ghi công) — mỗi lần soạn tay |
| Ghi nhớ / báo cáo | MEMORY.md mục trạng thái + bullet sự kiện, bản sao TRANG-THAI-HIEN-TAI.md, MOC-KHOA.md, docs nghiên cứu | **[Bằng chứng]** Job nền cắt/ghi đè MEMORY.md nhiều lần (7 lần trong 21/11, mất bullet ngay 11–12/12 phải khôi phục tay). Tài liệu nghiên cứu 27 file ~6.420 dòng, có chỗ trôi: thiết kế §4.2 lệch mẫu đã duyệt, spec gốc còn 2 chỗ cũ, Credits ghi sai mức dùng dữ liệu | Nhiều nơi ghi cùng một sự thật (chat, MEMORY, docs, spec) không có nguồn chuẩn duy nhất cho từng loại; khôi phục vẫn thủ công |

### Nhận định tổng

- **[Nhận định]** Quy trình hiện tại mạnh ở **phản ứng sau sự cố**: gần
  như mọi cổng chất lượng đều sinh ra từ một sự cố thật (soát bug sau
  khi test xanh mà còn bug chặn; tra cứu trước khi đề xuất sau Phản
  Ngâm; cổng đối chiếu web sau khi giao bản lệch; đánh số versionName
  sau khi chủ nhân không phân biệt được bản). Tốc độ học nhanh, nhưng
  cổng luôn đến sau lỗi một nhịp.
- **[Nhận định]** Tài liệu quy trình chính thức (`quy-trinh-nhanh.md`,
  duyệt 09/12) đã **lạc hậu so với thực tế** chỉ sau 3 ngày: chưa có
  soát bug, cổng đối chiếu web, cổng tra cứu dữ liệu, mẫu duyệt,
  kiểm ghi công/bản quyền, log đo thời gian (bước 5 của chính nó —
  không tìm thấy log đo nào trên đĩa).
- **[Bằng chứng]** Cây code hiện có **39 thay đổi chưa commit**; commit
  gần nhất vẫn ở mốc trước Kỳ Môn. Code mới chỉ nằm ở cây làm việc +
  APK, rủi ro mất việc khi VM thay máy và khó gắn báo cáo bug/đối
  chiếu với một mốc code cố định. (Push GitHub vẫn theo cổng duyệt
  riêng; đây là chuyện commit nội bộ.)

## 2. Đánh giá skill/plugin đã dùng

Log kích hoạt skill (`~/workspace/skill-log/activation.jsonl`) chỉ có
**2 dòng, đều ngày 09/12, cùng một chuyến** — từ đó không ghi thêm.
**[Bằng chứng]** Vì vậy hiệu quả skill hiện **không đo được bằng số**;
bảng dưới dựa trên dấu vết trong tài liệu/báo cáo và sự cố thật.

### Skill có dấu vết dùng thật và hiệu quả thấy được

| Skill | Dùng ở đâu | Hiệu quả |
|---|---|---|
| `decision_interview` | Phỏng vấn 12 quyết Kỳ Môn; phỏng vấn 5 câu sáng 12/12 | Chốt quyết nhanh, có biên bản, ít vòng hỏi lại. Hiệu quả rõ |
| `uxui-pro-max` | Phân tích mẫu lá số, mẫu bàn Kỳ Môn | Mẫu duyệt trước khi code, hết lỗi cắt chữ. Nhưng mẫu tĩnh không bắt được lỗi cỡ chữ 1,3× — giới hạn của cách dùng, không hẳn của skill |
| `android_offline_build` | Mọi chuyến build APK trên máy này | Build offline thành công lặp lại; bài học 2003 đã ghi vào skill. Nhưng 4 sự cố mới ở build 2004 cho thấy skill ghi bài học **sau** sự cố, chưa thành script tự kiểm |
| `verify_handoff` / `verification-before-completion` | Đối chiếu mã băm, kiểm APK trên đĩa | Bắt được suýt giao nhầm APK fat/cũ nhờ đối chiếu SHA-256. Hiệu quả rõ |
| `repo_security_audit` / `audit-file-an-toan` | Audit OmniChat, HAP; rà giấy phép dữ liệu | Kết luận thận trọng có bằng chứng. Nhưng ghi công Font Awesome cho hình ngựa vẫn sót (bug chặn P0-1) — cổng ghi công chưa gắn vào chuyến code thường |
| `systematic-debugging` | Chẩn đoán lỗi hiển thị/build | Có dấu vết qua cách báo cáo nguyên nhân gốc (đo số trước khi sửa). Không có log để đo riêng |

### Skill đã nạp nhưng chưa thấy hiệu quả / lệch nhu cầu Tinh Quẻ

- **`accessibility-testing`** (WCAG/axe/Playwright cho web): app là
  Flutter; bug tương phản huy hiệu theme sáng (S7) và dialog không
  cuộn được (S6) vẫn lọt. Skill không khớp nền tảng, chưa được áp
  dụng thành checklist Flutter (semantics, tương phản, cỡ chữ 1,3×).
- **`android-testing-setup`, `android-edge-to-edge`**: hướng Jetpack
  Compose/native, trong khi app là Flutter. Chưa thấy dấu vết dùng
  trong chuyến Tinh Quẻ nào.
- **`playwright-skill`, `webapp-testing`**: cần Playwright trên PC;
  việc lập quẻ trên tuvivietnam.vn thực tế đi qua trình duyệt của
  phiên chính, không qua 2 skill này.
- **Trùng lặp:** `mattpocock-tdd` ↔ `test-driven-development`,
  `mattpocock-diagnosing-bugs` ↔ `systematic-debugging`,
  `mattpocock-code-review` chưa có vai trò rõ trong quy trình hiện
  tại (soát bug đang làm thay). Thứ bậc chính/hỗ trợ đã ghi trong
  file từ 21/11 nhưng cả hai bản vẫn nằm trong kho — tăng chi phí
  chọn skill mỗi chuyến.
- **Không thuộc Tinh Quẻ:** trong 46 skill có ~12 skill Remotion,
  nhóm multibot/toà soạn/xưởng phim — phục vụ dự án khác, không tính
  là thừa của hệ thống, nhưng làm kho skill khó rà soát khi chỉ nhìn
  dự án này.

### Việc lặp lại ≥3 lần chưa đóng gói thành skill (luật 3 lần)

1. **Đối chiếu web + vector kiểm chứng**: lá mẫu Tử Vi, bàn B7, đối
   chiếu 07:15 12/12, đối chiếu engine MIT, vector V6–V10 — cùng một
   mẫu việc (lập chuẩn ngoài → ghim test → bảng lệch) lặp ≥5 lần,
   chưa có skill/checklist riêng.
2. **Vẽ mẫu UI duyệt trước**: lá số (2 bản script), bàn Kỳ Môn — lặp
   3 lần, script viết lại từng lần, chưa có khuôn (canvas, cỡ chữ
   1,3×, màn 320dp).
3. **Mẫu AI JSON + lịch sử**: Tarot/Kỳ Môn đã có parser cứu hộ, Kinh
   Dịch chưa theo; race bấm đúp/đổi dữ liệu lặp ở cả 3 module — đây
   là mẫu code + checklist kiểm, chưa đóng gói nên mỗi module tự làm
   một kiểu.
4. **Kiểm ghi công/giấy phép khi thêm tài sản**: Credits sửa nhiều
   đợt, vẫn sót Font Awesome; việc lặp lại mỗi khi thêm icon/font/
   dữ liệu.

## 3. Đề xuất cải tiến theo thứ tự ưu tiên

### P0 — làm trước, chi phí thấp

1. **Cập nhật quy trình nhanh thành v2** gộp các cổng đã chốt sau
   09/12 vào một trang duy nhất: tra cứu dữ liệu trước khi đề xuất →
   phỏng vấn → mẫu duyệt (kèm kiểm 320dp + cỡ chữ 1,3×) → đóng băng
   brief → chia làn → test hẹp → tích hợp → **soát bug** → **đối
   chiếu web** → build 1 APK → checklist bàn giao. Kèm quy tắc: phạm
   vi bổ sung giữa chuyến phải ghi thành brief bổ sung có phiên bản,
   không chỉ gửi tin nhắn nối.
2. **Đóng băng mốc code cho soát bug/đối chiếu**: commit nội bộ (chưa
   push) tại mốc tích hợp xong; đội soát/đối chiếu làm trên mốc đó,
   không soát trên cây đang chạy. Giải quyết luôn rủi ro 39 thay đổi
   chưa commit.
3. **Bắt buộc log đo**: mỗi chuyến ghi 1 dòng thời gian từng công
   đoạn + skill đã kích hoạt (nối lại `skill-log`, đã bỏ từ 09/12).
   Không có log thì mọi đánh giá hiệu quả skill/quy trình đều là cảm
   tính — như chính báo cáo này phải thừa nhận.
4. **Checklist bàn giao cố định**: versionName/versionCode, mã băm,
   bảng đối chiếu web, bug chặn còn mở, ghi công tài sản mới, mục
   chưa kiểm trên điện thoại thật.

### P1 — đóng gói việc lặp lại, tự động hóa điểm mong manh

5. **Viết 2 skill mới từ việc đã lặp ≥3 lần** (theo luật 3 lần):
   `doi-chieu-web-vector` (lập chuẩn ngoài, ghim test, bảng lệch,
   phân loại lỗi tính toán/hiển thị/quy ước) và `ai-json-lich-su`
   (parser cứu hộ không lộ JSON thô, chống race bấm đúp, mở lại lịch
   sử hiện đủ). Khuôn vẽ mẫu UI gộp vào `uxui-pro-max` dạng phụ lục
   Tinh Quẻ thay vì skill riêng.
6. **Script build một lệnh** thay cho sửa tay cấu hình tạm: tự kiểm
   local-maven ở cả 3 chỗ, javaagent, engine jar đủ 3 ABI, cờ split,
   đồng bộ version pubspec ↔ local.properties, khôi phục file tạm kể
   cả khi build lỗi, đối chiếu mã băm APK ra với mã bản kỳ vọng.
   Đây là tự động hóa, không phải nạp skill mới.
7. **Cổng ghi công khi thêm tài sản**: thêm icon/font/ảnh/dữ liệu mới
   thì cùng chuyến phải thêm mục Credits + NOTICE; đội soát bug kiểm
   mục này như một dòng cố định.

### P2 — dọn kho skill, cân nhắc nạp thêm

8. **Không nạp thêm skill/plugin ngoài lúc này.** Lý do: kho đã có 46
   skill, hiệu quả chưa đo được, và các điểm nghẽn hiện tại (đóng
   băng mốc, log đo, script build, cổng ghi công) đều là quy trình/
   tự động hóa nội bộ, không phải thiếu kiến thức ngoài. Nạp thêm
   lúc này chỉ tăng chi phí chọn và rủi ro trùng lặp.
9. **Dọn trùng lặp có kiểm soát**: giữ bản chính của cặp TDD/chẩn
   đoán lỗi, chuyển bản hỗ trợ thành phụ lục hoặc lưu trữ ngoài kho
   kích hoạt; đánh dấu rõ skill lệch nền tảng (accessibility web,
   Compose) là "không dùng cho Tinh Quẻ" thay vì xóa. Nếu sau này
   cần accessibility cho Flutter, nạp chọn lẻ một skill Flutter
   semantics/tương phản sau rà soát an toàn — không cài nguyên kho,
   cấm `codec-review` như đã chốt.
10. **Một nguồn chuẩn cho từng loại sự thật**: quyết đã chốt ghi một
    nơi (biên bản phỏng vấn), trạng thái hiện tại một nơi (mục trạng
    thái MEMORY), bài học vận hành một nơi (AGENTS.md); docs nghiên
    cứu chỉ chứa bằng chứng, không chứa trạng thái. Giảm trôi tài
    liệu kiểu thiết kế §4.2/spec cũ.

## 4. Việc cần chủ nhân quyết

1. Duyệt cập nhật quy trình nhanh v2 (P0-1) và checklist bàn giao
   (P0-4) thành chuẩn cố định không?
2. Có cho commit nội bộ tại mốc tích hợp (chưa push) để đóng băng mốc
   soát bug/đối chiếu không? Push vẫn theo cổng duyệt riêng như cũ.
3. Duyệt viết 2 skill mới `doi-chieu-web-vector` và `ai-json-lich-su`
   theo luật 3 lần không?
4. Duyệt dọn trùng lặp kho skill (lưu trữ bản hỗ trợ, đánh dấu skill
   lệch nền tảng) hay giữ nguyên cả hai bản?
5. Xác nhận tạm thời không nạp thêm skill/plugin ngoài, chỉ tự động
   hóa nội bộ (script build) trước?

## 5. Giới hạn tra cứu

- Log kích hoạt skill chỉ có 2 dòng ngày 09/12 nên không đo được tần
  suất/hiệu quả từng skill bằng số; đánh giá dựa trên dấu vết tài
  liệu và sự cố.
- Không đọc toàn bộ 46 skill; chỉ rà nhóm liên quan Tinh Quẻ và các
  cặp trùng lặp rõ.
- Thời gian từng công đoạn các chuyến trước không có log, nên không
  kết luận được quy trình nhanh có đạt mục tiêu 56 → 25–35 phút hay
  không.
- Báo cáo dựa trên cây làm việc tại thời điểm rà soát 12/12/2026,
  trong lúc cổng đối chiếu/build 1.0.0-2005 vẫn đang chạy song song.
