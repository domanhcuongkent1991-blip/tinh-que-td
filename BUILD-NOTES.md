# BUILD-NOTES.md — repo Tinh Quẻ

Ghi chú các chuyến build APK của repo này: lệnh đã chạy được, sự cố gặp
phải và cách xử lý. Chỉ ghi sự thật đã đo/kiểm; mục chưa kiểm ghi
CHƯA KIỂM. Quy trình build offline đầy đủ xem skill
`android_offline_build` (`~/workspace/custom-skills/android_offline_build/SKILL.md`).

## Script build một lệnh — tools/build_release.py (12/12/2026)

Từ nay build APK bằng một lệnh, script tự kiểm các bẫy ở các bài
học dưới (cache Gradle, local-maven cả 3 chỗ, -Xmx64m của script
launcher, javaagent, split arm64 tránh APK fat, đối chiếu
SHA/version/mtime):

```bash
python3 tools/build_release.py            # tăng version + analyze + test + build + kiểm APK
python3 tools/build_release.py --check    # chỉ kiểm tra bẫy, không sửa/build
python3 tools/build_release.py --dry-run  # kiểm tra + in kế hoạch, không sửa/build
python3 tools/build_release.py --no-bump  # giữ version hiện tại
python3 tools/build_release.py --version 2006   # ép mã bản
```

- Tự tăng versionName/versionCode theo quy ước `1.0.0-XXXX`
  (pubspec.yaml + `android/local.properties` đồng bộ).
- Chạy GradleMain trực tiếp bằng JDK 21 + javaagent, heap
  `-Xmx1536m` (ghi đè `TQ_XMX`), offline, `-Psplit-per-abi=true
  -Pforce-version-code-ignoring-abi=true`.
- Chèn tạm local-maven vào `settings.gradle.kts`
  (pluginManagement + dependencyResolutionManagement) và
  `build.gradle.kts` (allprojects), khôi phục nguyên trạng sau
  build kể cả khi lỗi — không commit cấu hình tạm.
- Sau build kiểm APK arm64: mtime mới hơn lúc bắt đầu (chống giao
  nhầm bản cũ), aapt2 package/version khớp mã bản, apksigner
  verify, in dung lượng + SHA-256.
- Đường dẫn công cụ ghi đè bằng biến môi trường `FLUTTER`,
  `JAVA_HOME`, `GRADLE_HOME`, `LOCAL_MAVEN`, `ANDROID_SDK_ROOT`.
- Đã chạy khô `--dry-run` 12/12/2026: kiểm tra đạt (2 cảnh báo:
  cache Gradle trống sau thay máy, cây git chưa sạch); chưa build
  APK thật bằng script trong chuyến viết script.

## Build mã 2004 — Kỳ Môn "làm luôn 1 thể" (11/12/2026)

- Kết quả: `assembleRelease` **BUILD SUCCESSFUL trong 3m 34s**
  (230 task: 30 executed, 200 up-to-date) với `-Psplit-per-abi=true
  -Pforce-version-code-ignoring-abi=true`. Log:
  `~/workspace/android-infra/build-tinhque-2004.log`.
- APK Test arm64: `~/workspace/tinh-que-test-arm64.apk`,
  46.766.498 byte, SHA-256
  `1e10c01796477cc4e224fc0c80fa6a86c5aaccca478a7709fa77dfa30b0e563e`,
  package `com.tinhque.tinhque.test`, versionName `1.0.0-2004`,
  versionCode `2004`, nhãn "Tinh Quẻ Test", aapt2 + apksigner v2 OK.
  Giờ build 23:21 ngày 11/12/2026. `flutter analyze` 0 issue;
  `flutter test` toàn bộ **468 đạt / 0 rớt** (kỳ vọng 459 — nhiều hơn
  do các làn thêm test, tất cả đạt). Không push GitHub.
- Version: `pubspec.yaml` đặt `1.0.0-2004+2004` (giữ lại làm bản
  ghi version); lưu ý plugin Gradle đọc version từ
  `android/local.properties` (`flutter.versionName/Code`), `flutter
  pub get` không tự cập nhật 2 trường đó — phải sửa tay cho khớp
  pubspec khi build trực tiếp bằng Gradle.

### Bài học 4 — Chạy GradleMain phải kèm javaagent thì mới in-process

- **Triệu chứng:** `Could not dispatch a message to the daemon` dù
  đã `--no-daemon` và `org.gradle.jvmargs` khớp đúng args của lệnh
  `java` — Gradle vẫn fork single-use daemon (socket daemon bị chặn
  trên máy này nên dispatch thất bại).
- **Nguyên nhân:** `--info` cho thấy daemon muốn
  `applyInstrumentationAgent=true` trong khi JVM khởi động không có
  agent → context lệch → fork. Thêm
  `-javaagent:~/gradle-9.5.0/lib/agents/gradle-instrumentation-agent-9.5.0.jar`
  vào lệnh `java` thì chạy in-process, không fork nữa.
- **Phòng lần sau:** lệnh GradleMain trực tiếp LUÔN kèm javaagent
  trên (cùng các args trong BUILD-NOTES bài học 3).

### Bài học 5 — Cache Gradle sau thay máy mất artifact: local-maven phải vào allprojects

- **Triệu chứng:** `:jni:compileReleaseJavaWithJavac` lỗi `No cached
  version of org.jetbrains.kotlin:kotlin-stdlib:2.4.20 available for
  offline mode` (kèm `flutter_embedding_release`); build 2003 từng
  đạt nhờ cache, sau thay máy cache mất các artifact này.
- **Nguyên nhân:** thêm `dependencyResolutionManagement` vào
  `settings.gradle.kts` KHÔNG có tác dụng với project tự khai
  `repositories` (mặc định `PREFER_PROJECT` — settings repos bị bỏ
  qua khi project đã khai repos riêng, như `:jni` khai
  google()/mavenCentral()).
- **Cách xử lý:** chèn tạm local-maven vào `allprojects.repositories`
  trong `android/build.gradle.kts` (đứng trước kho từ xa) — lúc đó
  `:jni` resolve được ngay; build xong khôi phục file. Giữ luôn khối
  `dependencyResolutionManagement` tạm trong settings theo bài học 2
  (vô hại) rồi khôi phục cùng lúc.
- **Phòng lần sau:** sau thay máy, coi như cache Gradle trống: kiểm
  tra `dependencyResolutionManagement` + `allprojects` có local-maven
  không trước khi build; thiếu thì thêm tạm cả hai chỗ.

### Bài học 6 — Thiếu engine jar armeabi_v7a/x86_64 trong local-maven

- **Triệu chứng:** `:app:checkReleaseDuplicateClasses` lỗi thiếu
  `io.flutter:armeabi_v7a_release` và `io.flutter:x86_64_release`
  (build 2003 chỉ nạp `arm64_v8a_release` + embedding; 2 jar kia từng
  có trong cache).
- **Cách xử lý:** tải `.jar` + `.pom` từ
  `https://storage.googleapis.com/download.flutter.io/io/flutter/<art>/<ver>/`
  (packaging `jar`, KHÔNG phải `.aar` — tải `.aar` sẽ 404) vào
  local-maven: `armeabi_v7a_release` 41.711.533 byte,
  `x86_64_release` 42.920.006 byte, cùng version engine
  `1.0.0-243fd893673d44defeb76ee3f6d310a5f386b419`. Kho local-maven
  nằm trong `~/workspace` nên còn nguyên sau thay máy.

### Bài học 7 — Quên cờ split-per-abi thì chỉ ra APK fat, không có bản arm64

- **Triệu chứng:** build thành công nhưng chỉ có `app-release.apk`
  fat 85 MB; `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`
  vẫn là file cũ mã 2003 (đã kiểm bằng SHA-256 — suýt giao nhầm).
- **Nguyên nhân:** split APK cần cờ `-Psplit-per-abi=true`; muốn
  versionCode giữ đúng mã bản (không cộng offset theo ABI) thì thêm
  `-Pforce-version-code-ignoring-abi=true`.
- **Phòng lần sau:** sau build, kiểm ngay `ls -l` + SHA-256 của file
  arm64 trong `flutter-apk/` — mtime phải mới và SHA khác bản trước;
  không copy file khi chưa đối chiếu.

## Build mã 2003 — Kỳ Môn đợt 1 (11/12/2026)

- Kết quả: `assembleRelease` **BUILD SUCCESSFUL trong 8m 37s**
  (226 task: 39 executed, 187 up-to-date). Log:
  `~/workspace/android-infra/build-tinhque-2003.log`.
- Lệnh chạy được: Gradle trực tiếp (không qua `flutter build apk`,
  daemon dispatch bị chặn), `--offline --no-daemon`, JDK 21.

### Bài học 1 — VM bị thay mới làm mất cache Gradle

- **Triệu chứng:** sau khi runtime thay máy ảo, Gradle cache
  (`~/.gradle`) biến mất; build phải tải/giải lại từ đầu, các task
  trước đó UP-TO-DATE trở lại thành executed, thời gian build tăng vọt.
- **Cách xử lý:** build lại từ đầu bằng kho offline
  (`~/workspace/android-infra/local-maven` nằm trong `~/workspace`
  nên còn nguyên sau khi thay máy); chỉ cache trong `~/.gradle` là mất.
- **Phòng lần sau:** mọi thứ cần cho build offline (kho local-maven,
  SDK, JDK, Gradle dist, script fetch) phải nằm trong `~/workspace`
  (bền vững qua các lần thay máy), không để riêng trong `~` hay
  `/tmp`. Sau mỗi lần thay máy, coi như cache Gradle trống và dự trù
  thời gian build lại từ đầu.

### Bài học 2 — Plugin AGP không resolve offline vì settings thiếu kho local-maven

- **Triệu chứng:** build `--offline` báo không resolve được plugin
  `com.android.application` (9.3.1) dù artifact đã có trong kho
  local-maven.
- **Nguyên nhân:** `android/settings.gradle.kts` — khối
  `pluginManagement.repositories` chỉ có `google()` /
  `mavenCentral()` / `gradlePluginPortal()`, không có kho local-maven.
  Init script `offline-init.gradle` chỉ chèn local-maven cho
  `buildscript` trong `allprojects`, không chạm tới
  `pluginManagement` (plugin resolve trước khi init script chạy tới
  đó) nên plugin vẫn tìm ở kho từ xa và thất bại offline.
- **Cách xử lý:** thêm tạm kho local-maven vào
  `pluginManagement.repositories` trong `settings.gradle.kts`
  (đặt trước kho từ xa), build xong khôi phục file về nguyên trạng.
- **Phòng lần sau:** trước mỗi chuyến build offline, kiểm tra
  `settings.gradle.kts` có kho local-maven ở **cả hai chỗ**
  `pluginManagement` và `dependencyResolutionManagement` không;
  nếu thiếu thì thêm tạm + ghi rõ vào hồ sơ chuyến và khôi phục sau
  build. Không commit cấu hình tạm vào repo.

### Bài học 3 — Gradle script launcher chèn `-Xmx64m` làm lệch JVM args

- **Triệu chứng:** JVM args thực tế khi chạy qua script
  `~/gradle-9.5.0/bin/gradle` không khớp `org.gradle.jvmargs` trong
  `gradle.properties` (heap bị thu hẹp), build chậm/lỗi thiếu bộ nhớ
  dù đã đặt heap lớn.
- **Nguyên nhân:** script launcher Gradle 9.5.0 tự chèn
  `DEFAULT_JVM_OPTS='"-Xmx64m" "-Xms64m"'` (dòng 203) cùng
  javaagent, đè/lệch các JVM args truyền vào.
- **Cách xử lý:** bỏ qua script launcher, chạy trực tiếp
  `org.gradle.launcher.GradleMain` bằng `java` với đúng JVM args
  trong `gradle.properties` (heap, metaspace, encoding, proxy nội bộ
  nếu dùng), ví dụ:
  `java -Xms256m -Xmx1024m -XX:MaxMetaspaceSize=384m
  -XX:+HeapDumpOnOutOfMemoryError -Dfile.encoding=UTF-8
  -cp ~/gradle-9.5.0/lib/gradle-launcher-9.5.0.jar
  org.gradle.launcher.GradleMain
  assembleRelease --offline --no-daemon`.
- **Phòng lần sau:** khi build có dấu hiệu heap/JVM args không như đã
  đặt, kiểm tra `DEFAULT_JVM_OPTS` trong script `bin/gradle` trước;
  mặc định chạy GradleMain trực tiếp bằng `java` trên máy này thay vì
  qua script launcher.
