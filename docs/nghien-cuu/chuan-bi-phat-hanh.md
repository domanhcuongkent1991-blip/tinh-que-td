# Chuẩn bị phát hành app Tinh Quẻ — rà soát + đề xuất

> Ngày rà soát: 12/12/2026. Mốc code: master `245e5af`.
> Phạm vi: CHỈ nghiên cứu + đề xuất, chưa chốt thay chủ nhân, không sửa code.
> Tài liệu đã đọc để không lặp việc đã xong: `docs/nghien-cuu/giai-quyet-ban-quyen.md`,
> `ke-hoach-giai-quyet-ban-quyen.md`, `ho-so-bo-bai-viet.md`, `ho-so-rws-1910.md`,
> `BUILD-NOTES.md`, `NOTICE.md`, `README.md`.
> Nền đã chốt: phát hành **miễn phí, phi thương mại** (diễn giải Tử Vi chính tinh
> CC BY-NC 4.0 — không bán app, không quảng cáo, không thu phí tính năng).

Mức ưu tiên dùng trong file: **P0** = chặn phát hành (không làm thì không đưa ra
ngoài được hoặc rủi ro lớn), **P1** = nên làm trước bản công khai đầu tiên,
**P2** = làm sau cũng được.

## Tóm tắt nhanh

- Phần bản quyền/ghi công đã làm xong phần lớn ngày 12/12/2026 (Credits 14 mục,
  NOTICE, trang giấy phép thư viện, đổi tên Waite–Smith, dịch lại `giaiThuong`).
- Ba việc chặn phát hành còn lại nằm ở **kỹ thuật đóng gói**: (1) app vẫn ký bằng
  khóa debug, chưa có khóa riêng; (2) biểu tượng vẫn là logo Flutter mặc định,
  chưa có adaptive icon; (3) chưa có kênh phân phối + hồ sơ đi kèm (chính sách
  riêng tư, mô tả, ảnh chụp màn hình nếu lên kho ứng dụng).
- `applicationId` hiện tại dùng được, nên giữ nguyên và chốt trước bản công khai
  đầu tiên vì sau đó không đổi được nữa (trên Google Play là vĩnh viễn).

---

## 1. Khóa ký riêng cho bản phát hành — P0

### Hiện trạng (bằng chứng)

- `android/app/build.gradle.kts` dòng 33–37: bản release ký bằng khóa debug,
  còn nguyên TODO của Flutter template:
  `signingConfig = signingConfigs.getByName("debug")`.
- Không tồn tại `android/key.properties`, không có file `.jks`/`.keystore` nào
  trong repo (kiểm 12/12/2026; không đọc/in giá trị bí mật nào).
- Khóa debug nằm ở `~/.android/debug.keystore` trên máy build hiện tại — máy ảo
  Muse bị thay định kỳ nên khóa này **không bền**: máy mới sinh khóa debug mới,
  bản APK ký sau đó sẽ khác chữ ký với bản trước.
- `.gitignore` hiện **chưa có** dòng chặn `*.jks`, `*.keystore`,
  `android/key.properties` — nếu tạo khóa rồi lỡ `git add` toàn bộ là khóa bí mật
  lên GitHub công khai. Đây là lỗ hổng cần vá trước khi tạo khóa.
- `README.md` mục "Build APK" đã tự ghi nhận: "Bản release hiện ký bằng debug
  key — cần tạo keystore riêng trước khi phát hành."

### Rủi ro nếu phát hành bằng khóa debug

1. **Google Play từ chối**: Play không nhận bản ký debug (chứng chỉ debug có
   mật khẩu công khai ai cũng biết). Muốn lên Play bắt buộc có khóa riêng.
2. **Không cập nhật đè được**: Android chỉ cho cài đè (giữ nguyên lịch sử/cài
   đặt) khi bản mới cùng `applicationId` **và cùng khóa ký**. Đổi khóa sau này
   = người dùng phải gỡ app cũ, mất toàn bộ lịch sử gieo quẻ/lá số, mới cài
   được bản mới. Phát hành debug trước rồi đổi khóa sau là tự gây mất dữ liệu
   cho người dùng đầu tiên.
3. **Giả mạo**: mật khẩu khóa debug là công khai, ai cũng ký được một APK mang
   cùng danh tính debug; người dùng không phân biệt được bản thật/giả.
4. **Mất khóa debug hiện tại gần như chắc chắn** khi máy ảo bị thay — lúc đó
   không còn đường cập nhật đè cho bất kỳ ai đã cài bản debug.

### Đề xuất quy trình tạo/lưu khóa riêng

- **Ai giữ**: chủ nhân là người giữ khóa gốc + mật khẩu. Đội code chỉ nhận
  đường dẫn file khóa + mật khẩu qua kênh an toàn khi build bản phát hành,
  không ghi mật khẩu vào chat/repo/log. Mật khẩu do chủ nhân tự đặt (qua trang
  nhập an toàn nếu cần chuyển giao), đội code không tự nghĩ mật khẩu thay.
- **Cách tạo** (làm một lần, ~15 phút): dùng `keytool` của JDK sẵn có tạo
  keystore RSA 4096 bit, hạn hiệu lực thật dài (vd 10.000 ngày ≈ 27 năm; Play
  yêu cầu chứng chỉ còn hiệu lực qua mốc 22/10/2033). Thông tin chủ thể (tên,
  tổ chức) ghi theo tên chủ nhân muốn công khai — thông tin này hiện trong
  chứng chỉ, ai cũng xem được.
- **Cấu hình build**: tạo `android/key.properties` (chứa đường dẫn khóa + mật
  khẩu, file này KHÔNG commit) và sửa `build.gradle.kts` đọc file đó cho bản
  release; thêm `*.jks`, `*.keystore`, `key.properties` vào `.gitignore`
  **trước** khi tạo khóa. Script `tools/build_release.py` nên kiểm tra và
  **dừng build bản phát hành** nếu vẫn đang ký debug (chỉ cảnh báo với bản test).
- **Sao lưu (quan trọng nhất)**: ít nhất 3 bản ở 3 nơi khác nhau — máy tính cá
  nhân của chủ nhân, USB/ổ cứng rời cất riêng, và một bản mã hóa trên lưu trữ
  đám mây hoặc trình quản lý mật khẩu. Mật khẩu lưu trong trình quản lý mật
  khẩu, không lưu cùng chỗ duy nhất với file khóa. Kiểm tra khôi phục thử một
  lần ngay sau khi tạo (ký thử một APK từ bản sao lưu).
- **Mất khóa thì sao**:
  - Kênh APK trực tiếp: mất khóa = không bao giờ cập nhật đè được nữa; người
    dùng phải gỡ cài lại (mất lịch sử) hoặc đổi `applicationId` thành app mới.
  - Kênh Google Play có **Play App Signing**: Google giữ khóa ký cuối, mình giữ
    "khóa tải lên" (upload key); mất khóa tải lên thì xin Google cấp lại được.
    Đây là một lợi thế lớn của kênh Play về an toàn khóa — nhưng vẫn phải sao
    lưu khóa tải lên cẩn thận.
- **Chi phí/độ khó**: 0 đồng (công cụ có sẵn), độ khó thấp về kỹ thuật; phần
  khó là kỷ luật sao lưu của chủ nhân. Ước lượng: 0,5 buổi gồm tạo khóa, cấu
  hình build, ký thử, kiểm chứng cài đè trên điện thoại thật.

---

## 2. applicationId cuối — P0 (chốt trước bản công khai đầu tiên)

### Hiện trạng (bằng chứng)

- `android/app/build.gradle.kts` dòng 8 và 19: `namespace` và `applicationId`
  đều là `com.tinhque.tinhque`. Chỉ xuất hiện ở đúng 2 chỗ này trong repo.
- Nhãn hiển thị: `android:label="Tinh Quẻ"` trong `AndroidManifest.xml`.
- Bản test 2004 từng build với package `com.tinhque.tinhque.test` + nhãn
  "Tinh Quẻ Test" (`BUILD-NOTES.md` dòng 50–51), nhưng **không có cấu hình
  flavor/suffix nào trong repo** để tạo bản test đó — tức là đã sửa tay tạm lúc
  build rồi khôi phục. Cách này dễ nhầm: build nhầm bản test thành bản thật
  hoặc ngược lại.

### Đánh giá + đề xuất

- `com.tinhque.tinhque` **phù hợp để phát hành**: đúng quy ước tên miền đảo
  ngược, ngắn, không chứa chữ "test"/"example", khả năng trùng với app khác
  trên Play là thấp (chưa kiểm chứng trực tiếp trên Play — nên kiểm tra khi tạo
  tài khoản nhà phát triển, trước khi chốt).
- Không bắt buộc phải sở hữu tên miền `tinhque.com` mới được dùng tiền tố này,
  nhưng nếu sau này chủ nhân có tên miền riêng thì đổi tiền tố theo tên miền là
  đẹp hơn về lâu dài. Đổi chỉ nên làm **trước** bản công khai đầu tiên.
- **Ảnh hưởng nếu đổi**: Android coi `applicationId` khác = app khác hẳn. Bản
  mới cài song song với bản cũ, không kế thừa lịch sử/cài đặt/API key đã nhập;
  trên Google Play, `applicationId` đã đăng ký là **không đổi được vĩnh viễn**
  cho app đó (muốn đổi phải tạo app mới, mất lượt tải/đánh giá).
- **Đề xuất**: giữ nguyên `com.tinhque.tinhque` cho bản phát hành; đồng thời
  chính thức hóa bản test bằng flavor `test` với `applicationIdSuffix=".test"`
  + nhãn "Tinh Quẻ Test" trong cấu hình build, để bản test và bản thật cài
  song song trên điện thoại chủ nhân mà không sửa tay mỗi lần build. Chi phí:
  ~0,5 buổi, rủi ro thấp.

---

## 3. Biểu tượng app — P0 (hiện là logo Flutter mặc định)

### Hiện trạng (bằng chứng)

- Đủ 5 kích thước mipmap chuẩn (mdpi 48, hdpi 72, xhdpi 96, xxhdpi 144,
  xxxhdpi 192 px) tại `android/app/src/main/res/mipmap-*/ic_launcher.png`,
  nhưng nội dung là **logo Flutter mặc định** (đã mở xem trực tiếp file
  xxxhdpi 12/12/2026) — chưa hề thay biểu tượng riêng.
- **Không có adaptive icon**: không có thư mục `mipmap-anydpi-v26`, không có
  `ic_launcher.xml` khai báo foreground/background, manifest không khai
  `android:roundIcon`. Trên máy Android mới, biểu tượng sẽ bị đặt trong khung
  mặc định của hãng máy, trông không đồng nhất.
- Không có ảnh biểu tượng 512×512 cho trang giới thiệu trên kho ứng dụng,
  không có ảnh bìa (feature graphic 1024×500) nếu lên Play.
- Màn chờ (splash) dùng `launch_background.xml` mặc định; màn chào trong app
  dùng icon `Icons.auto_awesome` chung chung (`first_launch_gate.dart`).

### Đề xuất (theo quy trình v2: mẫu duyệt trước khi code)

1. Vẽ **2–3 mẫu biểu tượng** để chủ nhân duyệt trước khi đưa vào code, theo
   bảng màu sẵn có của app (`lib/core/theme/app_theme.dart`): nền tím đêm
   `#1E1B4B`/`#0F0F23`, điểm nhấn vàng kim `#CA8A04`. Hướng hình tượng gợi ý:
   hào quẻ (vạch liền/vạch đứt) xếp thành quẻ, hoặc vòng âm dương tối giản,
   hoặc chữ "Quẻ" cách điệu — tránh chi tiết nhỏ vì biểu tượng hiển thị rất bé
   trên màn hình chính.
2. Mẫu được duyệt thì xuất đủ bộ: adaptive icon (lớp nền + lớp hình, kèm lớp
   đơn sắc cho biểu tượng theo chủ đề Android 13+), 5 kích thước mipmap dự
   phòng cho máy cũ, bản tròn, ảnh 512×512 cho kho ứng dụng. Sinh bằng script
   từ một file gốc độ phân giải cao để sau này sửa một chỗ ra đủ bộ; cân nhắc
   không thêm thư viện mới (script Python/Pillow đã có sẵn trên máy).
3. Đồng bộ splash + icon màn chào theo biểu tượng mới.
- Chi phí: 0 đồng nếu tự vẽ bằng code/AI tạo ảnh theo lệnh chủ nhân (cần ghi
  hồ sơ nguồn gốc như 2 bộ bài Việt); độ khó trung bình, chủ yếu ở khâu duyệt
  mẫu. Ước lượng 1 buổi gồm duyệt mẫu + xuất bộ icon + kiểm trên điện thoại thật.

---

## 4. Quy ước đánh số bản — P1

### Hiện trạng (bằng chứng)

- `pubspec.yaml` dòng 19: `version: 1.0.0-2005+2005` → versionName
  `1.0.0-2005`, versionCode `2005`.
- `tools/build_release.py` tự tăng mã XXXX thêm 1 mỗi lần build (cả bản test),
  đồng bộ `pubspec.yaml` + `android/local.properties`, và regex trong script
  **khóa cứng** dạng `X.Y.Z-XXXX+XXXX` — chưa có cách tăng phần `1.0.0`.
- `lib/core/settings/settings_page.dart` dòng ~178 ghi cứng
  `applicationVersion: '1.0.0-2005'` cho trang giấy phép — mỗi lần tăng bản mà
  quên sửa tay là trang giấy phép hiện sai phiên bản (đã là rủi ro lệch số).

### Đề xuất quy ước cho bản phát hành chính thức

- **versionCode (XXXX)**: giữ nguyên cơ chế tăng dần không bao giờ giảm/reset,
  kể cả qua các đời 1.1.0/2.0.0. Đây là số Android/Play dùng để quyết định
  "bản nào mới hơn"; trần của nó rất lớn (2,1 tỷ) nên không lo hết số.
- **versionName cho người dùng**: bản công khai đầu tiên là `1.0.0` (bỏ hậu tố
  `-XXXX` cho gọn trên kho ứng dụng), nhưng vẫn báo kèm mã bản trong ghi chú
  phát hành/bàn giao theo quy tắc đã chốt (vd "1.0.0, mã 2010"). Bản test nội
  bộ giữ dạng `1.0.0-XXXX` để phân biệt từng lần build như hiện nay.
- **Khi nào tăng số**:
  - `1.0.1`, `1.0.2`…: sửa lỗi, sửa chữ/dữ liệu nhỏ, không thêm tính năng.
  - `1.1.0`, `1.2.0`…: thêm tính năng/module mới (vd Lục Hào khi được duyệt
    triển khai), thêm bộ bài, thêm màn hình.
  - `2.0.0`: thay đổi lớn phá vỡ thói quen/dữ liệu cũ (thiết kế lại giao diện
    toàn bộ, đổi cấu trúc lịch sử phải chuyển đổi, bỏ tính năng cũ).
- Việc kỹ thuật đi kèm (0,5 buổi): mở rộng `build_release.py` nhận tham số tăng
  patch/minor/major và chế độ bản phát hành (versionName không hậu tố); bỏ ghi
  cứng phiên bản trong `settings_page.dart`, lấy từ một hằng số duy nhất do
  script cập nhật hoặc đọc từ thông tin gói lúc chạy.

---

## 5. Những gì còn thiếu để đưa app ra ngoài

### 5.1 Đã xong (không làm lại)

- **Trang giấy phép thư viện**: đã bật — Cài đặt → "Giấy phép mã nguồn mở" gọi
  `showLicensePage` (`settings_page.dart` dòng ~175), phủ nghĩa vụ ghi công
  MPL-2.0/BSD của thư viện (điểm R13 trong `giai-quyet-ban-quyen.md` đã khép).
  Còn điểm nhỏ: số phiên bản ghi cứng (mục 4 ở trên).
- **Màn Credits 14 mục**: đã có (`lib/core/data_credits/data_credits_page.dart`,
  danh sách `credits` đúng 14 mục, test ghim số mục), ghi đúng giấy phép thực
  tế từng nguồn gồm CC BY-NC của diễn giải Tử Vi, Waite–Smith 1910, Font
  Awesome, 2 bộ bài Việt ghi "ảnh do AI tạo".
- **`NOTICE.md`**: đã có ở gốc repo, bảng giấy phép từng khối dữ liệu + tuyên
  bố phát hành miễn phí phi thương mại + lưu ý nhãn hiệu "Rider-Waite".
- **Miễn trừ trách nhiệm**: màn chào lần đầu bắt bấm đồng ý
  (`lib/core/disclaimer/first_launch_gate.dart`), nội dung nêu rõ tham khảo
  tinh thần, không phải lời khuyên y tế/tài chính/pháp lý, AI có thể sai.
- **Quyền truy cập tối thiểu**: manifest chỉ xin `INTERNET` (cho AI do người
  dùng tự cấu hình), `allowBackup="false"`, không SDK quảng cáo/phân tích/theo
  dõi nào trong `pubspec.yaml`. Lịch sử lưu SQLite trên máy, có xóa từng mục/
  xóa tất cả trong màn Lịch sử. Đây là nền rất sạch cho khai báo riêng tư.
- **Mức Android**: `minSdk` 24 (Android 7.0), `targetSdk`/`compileSdk` 36 theo
  mặc định Flutter hiện tại — đạt yêu cầu Google Play hiện hành (từ 31/08/2026
  app mới phải target API 36; nguồn: Play Console Help, kiểm 12/12/2026).

### 5.2 Hồ sơ nguồn gốc 2 bộ bài Việt — P1, chờ chủ nhân bổ sung

Theo `ho-so-bo-bai-viet.md` (12/12/2026), đã xác minh: ảnh Sơ Khai + Hàng Trống
Thăng Long do AI tạo theo lệnh chủ nhân; manifest trong app đã ghi "Ảnh do AI
tạo". **Còn thiếu, chờ chủ nhân bổ sung, không tự bịa**:

1. Công cụ/dịch vụ AI tạo ảnh (tên, phiên bản/mô hình, gói miễn phí hay trả
   phí) cho từng bộ; hai bộ có cùng công cụ không.
2. Điều khoản dịch vụ của công cụ tại thời điểm tạo: quyền phân phối/sửa đổi,
   điều kiện ghi công, có phải khai báo "nội dung do AI tạo" không.
3. Ngày tạo ảnh (khoảng thời gian) của mỗi bộ.
4. File gốc độ phân giải đầy đủ + prompt còn không, lưu ở đâu; 2 gói zip trong
   `kho-tarot/` có phải bản gốc không, có được giải nén đối chiếu không.
5. Có chỉnh sửa hậu kỳ sau khi AI tạo không, ai làm.
6. Prompt có yêu cầu bắt chước phong cách/bố cục bộ bài hay nghệ sĩ cụ thể
   không; có lá nào giống bộ bài hiện đại cụ thể không.
7. Nghĩa lá trong `meanings.json` của mỗi bộ do ai viết, có tham khảo sách/trang
   nào không.

Rủi ro chính: chưa biết điều khoản công cụ AI thì chưa kết luận được quyền phân
phối; nếu điều khoản không cho phép thì phải tạo lại hoặc gỡ bộ khỏi bản phát
hành. Việc này không chặn bản test nội bộ, nhưng nên khép trước bản công khai.

### 5.3 Chính sách riêng tư + khai báo dữ liệu — P0 nếu lên Play, P1 nếu APK trực tiếp

- Hiện **chưa có** văn bản chính sách riêng tư nào trong repo (kiểm 12/12/2026).
- Nội dung cần khai trung thực theo thực tế code:
  - App không thu thập/gửi dữ liệu về máy chủ của dự án; lịch sử, cài đặt, bộ
    bài tự thêm nằm trên máy người dùng.
  - Tính năng AI luận giải: khi người dùng tự nhập địa chỉ API + khóa API của
    họ và bấm luận giải, nội dung quẻ/câu hỏi + khóa API được gửi tới **dịch vụ
    AI do chính người dùng chọn** (bắt buộc HTTPS trừ localhost,
    `lib/core/ai/ai_service.dart`). Đây là điểm phải ghi rõ nhất.
  - Khóa API người dùng nhập hiện lưu dạng chữ thường trong SharedPreferences
    (`settings_repository.dart`) — trên máy cá nhân là chấp nhận được ở mức
    hiện tại, nhưng nên cân nhắc chuyển sang kho lưu trữ an toàn của Android
    (Keystore) trước khi phát hành rộng; ít nhất chính sách riêng tư phải nói
    rõ khóa chỉ nằm trên máy.
- Nếu lên Google Play: bắt buộc có **đường link chính sách riêng tư công khai**
  (vd trang GitHub Pages/repo) + điền biểu mẫu An toàn dữ liệu (Data safety) +
  bảng câu hỏi phân loại nội dung (app bói toán/tâm linh: khai đúng thể loại,
  giữ giọng "tham khảo/giải trí", tránh hứa hẹn kết quả, tránh lời khuyên
  y tế/tài chính trong mô tả).
- Chi phí: soạn văn bản 0,5 buổi; đăng link miễn phí qua GitHub.

### 5.4 Hồ sơ giới thiệu app (store listing) — P1 nếu lên Play

Chưa có bất kỳ tài sản nào trong repo: tên hiển thị trên kho (kiểm trùng tên
"Tinh Quẻ"), mô tả ngắn (80 ký tự) + mô tả đầy đủ, ảnh chụp màn hình điện thoại
(tối thiểu 2, nên 4–8 ảnh các module Kinh Dịch/Tarot/Tử Vi/Kỳ Môn), biểu tượng
512×512, ảnh bìa 1024×500, thể loại (Lối sống/Giải trí), email liên hệ công
khai của nhà phát triển. Ảnh chụp nên lấy từ điện thoại thật sau khi icon/giao
diện chốt, kèm khung chú thích tiếng Việt. Ước lượng 1 buổi sau khi có bản
phát hành ứng viên.

### 5.5 Kiểm điện thoại thật + đóng gói — P0/P1

- Bản 2005 chưa bàn giao/kiểm trên điện thoại thật; bản 2004 cũng chưa kiểm
  (theo trạng thái dự án 12/12/2026). Trước phát hành cần một vòng kiểm trên
  điện thoại thật của chủ nhân (realme 8 Pro) với **đúng bản ký khóa riêng +
  đúng applicationId phát hành**: cài mới, cài đè từ bản trước, mở lại lịch
  sử cũ, 4 module, AI luận giải, xóa lịch sử. Nếu có điều kiện, thêm 1–2 máy
  Android khác hãng/đời để bắt lỗi hiển thị.
- Script build hiện chỉ ra APK tách theo ABI; Google Play yêu cầu **AAB**
  (Android App Bundle) — cần bổ sung lệnh build AAB vào `build_release.py`
  khi chọn kênh Play (0,5 buổi).
- Bản release chưa bật thu gọn/mã hóa code (`isMinifyEnabled`/
  `isShrinkResources` không khai trong `build.gradle.kts`, không có
  `proguard-rules.pro`) — APK arm64 hiện ~47 MB. Bật thu gọn giúp nhẹ hơn
  nhưng phải kiểm lại toàn bộ trên điện thoại thật vì có thể cắt nhầm code;
  xếp P2, không chặn phát hành.
- Lưu ý tương lai gần: từ 01/02/2027 Play yêu cầu app target API 35+ hỗ trợ
  trang nhớ 16 KB trên máy 64-bit — cần kiểm chứng khi build AAB (Flutter bản
  mới thường đã đạt, nhưng phải đo, không suy đoán).

### 5.6 Kênh phân phối — cần chủ nhân quyết (xem mục cuối)

| Tiêu chí | A. APK trực tiếp (vd GitHub Releases) | B. Google Play | C. Cả hai (Play chính + APK dự phòng) |
|---|---|---|---|
| Chi phí tiền | 0 đồng | 25 USD một lần mở tài khoản nhà phát triển (không phí năm) | 25 USD một lần |
| Thời gian tới tay người dùng | Ngay khi đăng file | Tài khoản cá nhân mới: thử nghiệm kín tối thiểu 12 người dùng trong 14 ngày liên tục, rồi xét duyệt mở công khai (thường ≤7 ngày) + xác minh danh tính/thiết bị | Như B cho kênh chính |
| Cài đặt cho người dùng | Phải tự tải file, bật "cài từ nguồn không rõ", dễ bị cảnh báo Play Protect làm nản; nhiều máy/hãng chặn khó | Bấm cài như app thường, tin cậy cao | Người dùng chọn |
| Cập nhật bản mới | Thủ công: người dùng tự tải bản mới (có thể thêm nút kiểm tra bản mới trong app trỏ tới GitHub) | Tự động qua Play | Play tự động; APK thủ công |
| Khóa ký | Tự giữ 100%, mất khóa = mất đường cập nhật | Play App Signing giữ khóa cuối, mất khóa tải lên xin cấp lại được | Như B + vẫn phải giữ khóa APK |
| Kiểm duyệt/quy định | Không ai duyệt; tự chịu trách nhiệm nội dung/bản quyền | Phải qua duyệt: chính sách riêng tư, an toàn dữ liệu, phân loại nội dung, target API hằng năm | Như B |
| Tiếp cận người dùng | Chỉ người được gửi link mới biết | Tìm thấy trên Play, dễ chia sẻ | Tốt nhất |
| Rủi ro chính | File APK bị sao chép/sửa đổi phát tán lại khó kiểm soát; người dùng ngại cài ngoài | Bị từ chối/gỡ nếu khai báo sai (nhất là AI + dữ liệu); phải duy trì target API mỗi năm | Công sức duy trì 2 kênh, 2 quy trình build |

Gợi ý lộ trình (đề xuất, chờ chủ nhân chốt): **giai đoạn 1** phát hành APK trực
tiếp cho vòng người dùng quen (ký khóa riêng ngay từ bản này) để nhận phản hồi
thật với chi phí 0; **giai đoạn 2** khi nội dung/icon/hồ sơ đã ổn định thì mở
tài khoản Play, chạy thử nghiệm kín 12 người/14 ngày (chính vòng người dùng
giai đoạn 1 làm người thử), rồi lên công khai. Cách này tránh bị khóa 14 ngày
chờ đợi ngay từ đầu mà vẫn giữ đường lên Play. Lưu ý: bản trên Play và bản APK
trực tiếp nên cùng khóa ký/`applicationId` để người dùng chuyển kênh không mất
dữ liệu (khi dùng Play App Signing, chữ ký cuối do Google giữ sẽ khác khóa APK
trực tiếp — điểm này cần tính trước khi chốt lộ trình, vì chuyển kênh có thể
phải gỡ cài lại).

Ràng buộc phi thương mại áp cho mọi kênh: không quảng cáo, không mua trong
app, không thu phí; kể cả nút "ủng hộ/tài trợ" cũng là vùng xám với điều kiện
CC BY-NC — đề xuất không gắn bất kỳ hình thức nhận tiền nào vào app/trang giới
thiệu khi còn đóng gói diễn giải Tử Vi CC BY-NC.

---

## Việc cần chủ nhân quyết (gom một lần)

1. **Kênh phân phối**: A (APK trực tiếp), B (Google Play) hay C (cả hai theo
   lộ trình 2 giai đoạn)? — Đề xuất: C theo lộ trình mục 5.6 (APK vòng quen
   trước, Play sau). Nếu chọn có Play: đồng ý chi 25 USD mở tài khoản cá nhân
   và dành 14 ngày thử nghiệm kín 12 người không?
2. **Khóa ký riêng**: đồng ý tạo khóa riêng ngay (trước mọi bản đưa ra ngoài)?
   Chủ nhân tự đặt mật khẩu khóa + giữ bản sao lưu ở đâu (máy tính cá nhân /
   USB riêng / đám mây mã hóa)? Thông tin tên/tổ chức ghi trong chứng chỉ ký
   là gì? — Đề xuất: tạo ngay, sao lưu 3 nơi như mục 1, mật khẩu để trong
   trình quản lý mật khẩu.
3. **applicationId**: giữ `com.tinhque.tinhque` hay đổi theo tên miền riêng
   (nếu có)? — Đề xuất: giữ nguyên; đồng thời duyệt chính thức hóa flavor
   test `.test` để hết sửa tay khi build bản test.
4. **Biểu tượng app**: duyệt hướng hình tượng nào (hào quẻ / âm dương / chữ
   "Quẻ" cách điệu) trên nền tím đêm + vàng kim, để đội vẽ 2–3 mẫu trình duyệt
   trước khi code? — Đề xuất: hào quẻ vàng kim trên nền tím đêm (đặc trưng
   Kinh Dịch, đọc rõ ở kích thước nhỏ, khác hẳn app Tarot/Tử Vi cùng loại).
5. **Đánh số bản công khai**: bản đầu tiên là `1.0.0` (bỏ hậu tố mã build trên
   tên hiển thị, vẫn báo mã kèm theo) và quy ước tăng 1.0.x / 1.x.0 / 2.0.0 như
   mục 4? — Đề xuất: đồng ý như mục 4.
6. **Hồ sơ 2 bộ bài Việt**: bổ sung 7 thông tin ở mục 5.2 (công cụ AI, điều
   khoản, ngày tạo, file gốc/prompt, hậu kỳ, bắt chước phong cách, người viết
   nghĩa lá) khi tiện — đây là điều kiện nên khép trước bản công khai. Nếu
   điều khoản công cụ AI không cho phân phối: chấp nhận tạo lại/gỡ bộ khỏi bản
   phát hành không? — Đề xuất: bổ sung hồ sơ trước, quyết phương án dự phòng
   sau khi đọc điều khoản.
7. **Chính sách riêng tư + email liên hệ**: đồng ý soạn chính sách riêng tư
   theo thực tế mục 5.3 và đăng công khai (GitHub) không? Email liên hệ công
   khai của nhà phát triển dùng địa chỉ nào? — Đề xuất: soạn + đăng GitHub
   Pages/repo, dùng một email riêng cho app thay vì email cá nhân chính.
8. **Khóa API người dùng nhập**: có duyệt chuyển nơi lưu khóa API sang kho an
   toàn Android (Keystore) trước phát hành rộng không? — Đề xuất: làm, chi phí
   ~0,5–1 buổi gồm kiểm chuyển đổi dữ liệu cũ, giảm rủi ro lộ khóa của người dùng.
9. **Phạm vi bản công khai đầu tiên**: phát hành đủ 4 module (Kinh Dịch, Tarot,
   Tử Vi, Kỳ Môn) ngay, hay ra trước phần đã ổn định rồi bổ sung? Lục Hào vẫn
   dừng ở thiết kế theo quyết 12/12/2026, không nằm trong bản đầu. — Đề xuất:
   đủ 4 module sau khi vòng kiểm điện thoại thật + soát bug bản ứng viên đạt,
   vì cả 4 đã qua đối chiếu dữ liệu; không chờ Lục Hào.
10. **Tên hiển thị + mô tả trên kho ứng dụng** (nếu có Play): giữ tên "Tinh
    Quẻ" và giọng mô tả "tra cứu/tham khảo" như màn miễn trừ hiện tại? —
    Đề xuất: giữ tên, mô tả tránh mọi hứa hẹn kết quả bói toán, nêu rõ miễn
    phí phi thương mại + nguồn dữ liệu.
