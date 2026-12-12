#!/usr/bin/env python3
"""Build APK release arm64 một lệnh cho Tinh Quẻ — tự kiểm các bẫy
trong BUILD-NOTES.md (quy trình v2, 12/12/2026).

Một lệnh đầy đủ:
    python3 tools/build_release.py
    = tăng version (pubspec + android/local.properties; dạng test
      1.0.0-XXXX+XXXX hoặc dạng công khai 1.0.0+XXXX)
      -> flutter analyze -> flutter test toàn bộ
      -> GradleMain trực tiếp (javaagent, không script launcher
         chèn -Xmx64m) assembleRelease offline, split-per-abi
      -> kiểm APK arm64: aapt2 (package/version), apksigner,
         dung lượng + SHA-256, mtime mới (không giao nhầm APK cũ/fat),
         tên file bàn giao đúng quy tắc cứng (đuôi .apk, đúng một dấu
         chấm — xem ten_file_ban_giao).

Chạy khô / chỉ kiểm tra (KHÔNG sửa file, KHÔNG build):
    python3 tools/build_release.py --check
    python3 tools/build_release.py --dry-run

Tùy chọn: --no-bump (giữ version hiện tại), --version 2006 (ép mã,
phải lớn hơn mã hiện tại — không cho lùi/trùng),
--skip-test (chỉ khi đã chạy test ở mốc chốt — ghi rõ khi bàn giao),
--flavor thu|prod (mặc định thu: com.tinhque.tinhque.test, nhãn
"Tinh Quẻ Test"; prod: com.tinhque.tinhque, nhãn "Tinh Quẻ").

Ký số (12/12/2026): bản release ký khóa riêng qua android/key.properties
(file ngoài git, keystore ngoài repo). Thiếu khóa: flavor prod DỪNG
(không phát hành bản ký debug), flavor thu chỉ cảnh báo rồi build tiếp
bằng khóa debug fallback trong build.gradle.kts. Sau build, flavor prod
còn đối chiếu vân tay SHA-256 chứng chỉ ký với VAN_TAY_CHUNG_CHI_PROD
(ghi trong BUILD-NOTES.md) — lệch là dừng, không giao APK.

Đường dẫn công cụ mặc định theo máy muse-chinh, ghi đè bằng biến
môi trường: FLUTTER, JAVA_HOME, GRADLE_HOME, LOCAL_MAVEN,
ANDROID_SDK_ROOT, TQ_XMX (heap Gradle, mặc định 1536m — máy RAM
thấp, không dùng -Xmx8G trong gradle.properties).
"""

from __future__ import annotations

import argparse
import hashlib
import os
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
HOME = Path.home()


def env_path(name: str, default: Path) -> Path:
    v = os.environ.get(name)
    return Path(v).expanduser() if v else default


FLUTTER = env_path("FLUTTER", HOME / "flutter/bin/flutter")
JAVA_HOME = env_path("JAVA_HOME", HOME / "jdk21")
GRADLE_HOME = env_path("GRADLE_HOME", HOME / "gradle-9.5.0")
LOCAL_MAVEN = env_path(
    "LOCAL_MAVEN", HOME / "workspace/android-infra/local-maven"
)
OFFLINE_INIT = HOME / "workspace/android-infra/offline-init.gradle"
FLAVORS = {
    "thu": ("com.tinhque.tinhque.test", "Tinh Quẻ Test"),
    "prod": ("com.tinhque.tinhque", "Tinh Quẻ"),
}
# Vân tay SHA-256 chứng chỉ khóa ký phát hành (BUILD-NOTES.md, 12/12/2026).
# Flavor prod: chứng chỉ ký APK lệch vân tay này = dừng, không giao.
VAN_TAY_CHUNG_CHI_PROD = (
    "1D:BD:8D:C9:86:1E:C2:BF:D5:B5:01:00:6A:63:67:14:"
    "AD:72:A5:2B:A3:69:63:C7:12:08:08:4F:41:2E:6E:99"
)


def apk_arm64(flavor: str) -> Path:
    # Flutter đặt ABI trước flavor: app-arm64-v8a-thu-release.apk (build 2006 lộ).
    return ROOT / f"build/app/outputs/flutter-apk/app-arm64-v8a-{flavor}-release.apk"


def apk_fat(flavor: str) -> Path:
    return ROOT / f"build/app/outputs/flutter-apk/app-{flavor}-release.apk"

loi: list[str] = []
canh_bao: list[str] = []


def kiem(dieu_kien: bool, mo_ta: str, *, bat_buoc: bool = True) -> bool:
    print(f"  [{'OK' if dieu_kien else ('LỖI' if bat_buoc else 'CẢNH BÁO')}] {mo_ta}")
    if not dieu_kien:
        (loi if bat_buoc else canh_bao).append(mo_ta)
    return dieu_kien


def doc_version() -> tuple[str, int] | None:
    """(versionName, versionCode) từ pubspec.

    Hai dạng hợp lệ: test nội bộ ``1.0.0-XXXX+XXXX`` (hậu tố phải khớp mã)
    và công khai ``1.0.0+XXXX`` (không hậu tố, versionName giữ nguyên
    X.Y.Z khi tăng mã — xem BUILD-NOTES.md quy ước đánh số bản).
    """
    m = re.search(
        r"^version:\s*(\d+\.\d+\.\d+(?:-(\d+))?)\+(\d+)\s*$",
        (ROOT / "pubspec.yaml").read_text(encoding="utf-8"),
        re.M,
    )
    if not m or (m.group(2) is not None and m.group(2) != m.group(3)):
        return None
    return m.group(1), int(m.group(3))


def ten_version_moi(ver: tuple[str, int], ma_moi: int) -> str:
    """versionName ứng với mã mới, giữ dạng hiện tại (có/không hậu tố)."""
    if "-" in ver[0]:
        return f"{ver[0].split('-', 1)[0]}-{ma_moi}"
    return ver[0]


def ten_file_ban_giao(ma: int) -> str:
    """Tên file APK gửi chủ nhân theo quy tắc cứng 12/12/2026.

    Bắt buộc đúng đuôi ``.apk`` và chỉ đúng một dấu chấm ngay trước
    ``apk`` ở cuối tên (dấu chấm thừa làm điện thoại cắt mất đuôi
    .apk khi tải về, lỗi lặp nhiều lần). Mẫu: mã 2008 ->
    ``TinhQue-v2-08.apk``, mã 2010 -> ``TinhQue-v2-10.apk``.
    """
    return f"TinhQue-v{ma // 1000}-{ma % 100:02d}.apk"


def kiem_ten_file_ban_giao(ten: str) -> str:
    """Từ chối tên file bàn giao sai quy tắc cứng; trả tên nếu đạt.

    Đạt khi: kết thúc đúng ``.apk`` (chữ thường), toàn tên chỉ có
    đúng một dấu chấm (ngay trước ``apk``), không khoảng trắng,
    phần tên trước dấu chấm không rỗng.
    """
    if (
        not ten.endswith(".apk")
        or ten.count(".") != 1
        or len(ten) <= len(".apk")
        or any(c.isspace() for c in ten)
        or "/" in ten
        or "\\" in ten
    ):
        raise SystemExit(
            f"LỖI: tên file bàn giao {ten!r} sai quy tắc cứng — bắt buộc "
            "đúng đuôi .apk, chỉ đúng một dấu chấm ngay trước apk ở cuối "
            "tên (vd TinhQue-v2-08.apk). Dấu chấm thừa làm điện thoại "
            "cắt mất đuôi .apk, không cài được. Không gửi file này."
        )
    return ten


def doc_local_properties() -> dict[str, str]:
    f = ROOT / "android/local.properties"
    out: dict[str, str] = {}
    if f.exists():
        for dong in f.read_text(encoding="utf-8", errors="replace").splitlines():
            if "=" in dong and not dong.lstrip().startswith("#"):
                k, v = dong.split("=", 1)
                out[k.strip()] = v.strip()
    return out


def sdk_dir() -> Path | None:
    v = os.environ.get("ANDROID_SDK_ROOT") or doc_local_properties().get("sdk.dir")
    return Path(v).expanduser() if v else None


def cong_cu_sdk(ten: str) -> Path | None:
    sdk = sdk_dir()
    if sdk is None:
        return None
    ung_vien = sorted((sdk / "build-tools").glob(f"*/{ten}"), reverse=True)
    return ung_vien[0] if ung_vien else None


def co_khoa_rieng() -> bool:
    """Có android/key.properties đầy đủ + file keystore nó trỏ tới không.

    Parse linh hoạt khoảng trắng quanh ``=`` (kiểu Java Properties mà
    Gradle đọc). Bắt buộc có mặt + không rỗng: storeFile, keyAlias,
    keyPassword, storePassword. Đường dẫn storeFile tương đối resolve
    theo android/app/ — đúng chỗ Gradle ``file(...)`` trong
    android/app/build.gradle.kts resolve. Chỉ kiểm tồn tại/có mặt,
    KHÔNG in giá trị nào trong file (chứa mật khẩu).
    """
    kp = ROOT / "android/key.properties"
    if not kp.exists():
        return False
    props: dict[str, str] = {}
    for dong in kp.read_text(encoding="utf-8", errors="replace").splitlines():
        dong = dong.strip()
        if not dong or dong.startswith(("#", "!")):
            continue
        m = re.match(r"([^=:\s]+)\s*[=:]\s*(.*)$", dong)
        if m:
            props[m.group(1)] = m.group(2).strip()
    if not all(props.get(k) for k in
               ("storeFile", "keyAlias", "keyPassword", "storePassword")):
        return False
    store = Path(props["storeFile"]).expanduser()
    if not store.is_absolute():
        store = ROOT / "android/app" / store
    return store.exists()


def doc_app_version() -> tuple[str, int] | None:
    f = ROOT / "lib/core/app_version.dart"
    if not f.exists():
        return None
    t = f.read_text(encoding="utf-8")
    m1 = re.search(r"kAppVersion = '([^']+)'", t)
    m2 = re.search(r"kAppVersionCode = (\d+)", t)
    if not m1 or not m2:
        return None
    return m1.group(1), int(m2.group(1))


def chay_kiem_tra(flavor: str) -> tuple[str, int] | None:
    print("== Kiểm tra trước build (bẫy BUILD-NOTES) ==")
    kiem(FLUTTER.exists(), f"flutter: {FLUTTER}")
    java = JAVA_HOME / "bin/java"
    kiem(java.exists(), f"JDK (java): {java}")
    launcher = GRADLE_HOME / "lib/gradle-launcher-9.5.0.jar"
    agent = GRADLE_HOME / "lib/agents/gradle-instrumentation-agent-9.5.0.jar"
    kiem(launcher.exists(), f"GradleMain launcher jar: {launcher}")
    # Bài học 4: thiếu javaagent -> Gradle fork daemon, dispatch lỗi.
    kiem(agent.exists(), f"javaagent instrumentation: {agent}")
    # Bài học 3: không dùng script bin/gradle (chèn -Xmx64m).
    print("  [OK] chạy GradleMain trực tiếp bằng java, không qua bin/gradle")
    # Bài học 1/5/6: local-maven bền trong ~/workspace + đủ engine jar.
    kiem(LOCAL_MAVEN.is_dir(), f"local-maven: {LOCAL_MAVEN}")
    for art in ("arm64_v8a_release", "armeabi_v7a_release", "x86_64_release",
                "flutter_embedding_release"):
        co = any((LOCAL_MAVEN / "io/flutter" / art).glob("*/*.jar")) or any(
            (LOCAL_MAVEN / "io/flutter" / art).glob("*/*.aar")
        )
        kiem(co, f"engine artifact io.flutter:{art} trong local-maven")
    # Bài học 1: cache Gradle mất sau thay máy -> chỉ cảnh báo.
    kiem(
        (HOME / ".gradle/caches").is_dir(),
        "cache Gradle ~/.gradle/caches (mất sau thay máy thì build lâu hơn)",
        bat_buoc=False,
    )
    # Bài học 2/5: local-maven phải vào pluginManagement +
    # dependencyResolutionManagement + allprojects; script chèn tạm
    # lúc build rồi khôi phục, ở đây chỉ báo trạng thái hiện tại.
    settings = (ROOT / "android/settings.gradle.kts").read_text(encoding="utf-8")
    build_g = (ROOT / "android/build.gradle.kts").read_text(encoding="utf-8")
    print(
        "  [OK] local-maven trong settings/build.gradle hiện tại: "
        f"{'có' if 'local-maven' in settings + build_g else 'chưa (script chèn tạm khi build, khôi phục sau)'}"
    )
    # gradle.properties heap quá lớn cho máy RAM thấp.
    props = (ROOT / "android/gradle.properties").read_text(encoding="utf-8")
    m = re.search(r"org\.gradle\.jvmargs=(.+)", props)
    print(f"  [OK] org.gradle.jvmargs: {m.group(1).strip() if m else '(không có)'}"
          f" — script dùng -Xmx{os.environ.get('TQ_XMX', '1536m')}")
    kiem(cong_cu_sdk("aapt2") is not None, f"aapt2: {cong_cu_sdk('aapt2')}")
    kiem(
        cong_cu_sdk("apksigner") is not None,
        f"apksigner: {cong_cu_sdk('apksigner')}",
    )
    ver = doc_version()
    kiem(ver is not None,
         "pubspec version dạng X.Y.Z-XXXX+XXXX (hai mã khớp) hoặc X.Y.Z+XXXX")
    if ver:
        print(f"  [OK] version hiện tại: {ver[0]}+{ver[1]}"
              f" -> bản kế: {ten_version_moi(ver, ver[1] + 1)}+{ver[1] + 1}")
        lp = doc_local_properties()
        khop = (
            lp.get("flutter.versionName") == ver[0]
            and lp.get("flutter.versionCode") == str(ver[1])
        )
        kiem(
            khop,
            "android/local.properties flutter.versionName/Code khớp pubspec"
            " (script đồng bộ khi tăng version)",
            bat_buoc=False,
        )
    # Khóa ký riêng: prod thiếu khóa = lỗi chặn (không phát hành ký
    # debug); test thiếu khóa chỉ cảnh báo (fallback debug để thử).
    khoa = co_khoa_rieng()
    kiem(
        khoa,
        "khóa ký riêng android/key.properties + keystore ngoài repo"
        + ("" if khoa else " — THIẾU: bản sẽ ký DEBUG"
           + (" (flavor prod: DỪNG)" if flavor == "prod" else " (flavor thu: chỉ cảnh báo)")),
        bat_buoc=(flavor == "prod"),
    )
    gi = (ROOT / ".gitignore").read_text(encoding="utf-8")
    kiem(
        all(x in gi for x in ("*.jks", "*.keystore", "android/key.properties",
                              "*.p12", "*.pfx", "*.pem", "*password*.txt")),
        ".gitignore chặn *.jks/*.keystore/android/key.properties"
        "/*.p12/*.pfx/*.pem/*password*.txt",
    )
    # Hằng số phiên bản trong app phải khớp pubspec (script đồng bộ khi tăng).
    if ver:
        av = doc_app_version()
        kiem(
            av == (ver[0], ver[1]),
            f"lib/core/app_version.dart khớp pubspec ({av})",
            bat_buoc=False,
        )
    # Cây làm việc bẩn: cảnh báo, không chặn (bàn giao phải ghi rõ).
    try:
        st = subprocess.run(
            ["git", "status", "--porcelain"], cwd=ROOT,
            capture_output=True, text=True, timeout=30,
        ).stdout.strip()
        kiem(not st, "git sạch (chưa commit thì APK không truy vết được)",
             bat_buoc=False)
    except Exception:
        pass
    return ver


def lenh_gradle(flavor: str) -> list[str]:
    xmx = os.environ.get("TQ_XMX", "1536m")
    cmd = [
        str(JAVA_HOME / "bin/java"),
        "-Xms256m", f"-Xmx{xmx}", "-XX:MaxMetaspaceSize=512m",
        "-XX:+HeapDumpOnOutOfMemoryError", "-Dfile.encoding=UTF-8",
        f"-javaagent:{GRADLE_HOME}/lib/agents/gradle-instrumentation-agent-9.5.0.jar",
        "-cp", str(GRADLE_HOME / "lib/gradle-launcher-9.5.0.jar"),
        "org.gradle.launcher.GradleMain",
        f"assemble{flavor.capitalize()}Release", "--offline", "--no-daemon",
        # Bài học 7: thiếu 2 cờ này chỉ ra APK fat, arm64 là file cũ.
        "-Psplit-per-abi=true",
        "-Pforce-version-code-ignoring-abi=true",
    ]
    if OFFLINE_INIT.exists():
        cmd += ["-I", str(OFFLINE_INIT)]
    return cmd


def in_ke_hoach(ver: tuple[str, int], ma_moi: int, flavor: str) -> None:
    print("== Kế hoạch build ==")
    pkg, nhan = FLAVORS[flavor]
    print(f"  Flavor: {flavor} (package {pkg}, nhãn \"{nhan}\", "
          f"ký {'khóa riêng' if co_khoa_rieng() else 'DEBUG — chỉ bản test'})")
    print(f"  1. Tăng version -> {ten_version_moi(ver, ma_moi)}+{ma_moi}"
          " (pubspec.yaml + android/local.properties + lib/core/app_version.dart)")
    print(f"  2. {FLUTTER} analyze")
    print(f"  3. {FLUTTER} test")
    print("  4. Chèn tạm local-maven vào settings.gradle.kts"
          " (pluginManagement + dependencyResolutionManagement)"
          " và build.gradle.kts (allprojects), khôi phục sau build")
    print("  5. " + " ".join(lenh_gradle(flavor)))
    print(f"  6. Kiểm {apk_arm64(flavor).relative_to(ROOT)}: mtime mới, aapt2"
          " package/nhãn/version, apksigner verify"
          + (", vân tay chứng chỉ khớp khóa phát hành" if flavor == "prod" else "")
          + ", dung lượng + SHA-256")


def tang_version(ver: tuple[str, int], ma_moi: int) -> None:
    ten_moi = ten_version_moi(ver, ma_moi)
    pub = ROOT / "pubspec.yaml"
    t = pub.read_text(encoding="utf-8")
    t = re.sub(
        r"^version:\s*\d+\.\d+\.\d+(?:-\d+)?\+\d+\s*$",
        f"version: {ten_moi}+{ma_moi}",
        t, count=1, flags=re.M,
    )
    pub.write_text(t, encoding="utf-8")
    lp_f = ROOT / "android/local.properties"
    dong = lp_f.read_text(encoding="utf-8").splitlines() if lp_f.exists() else []
    ra, co_ten, co_ma = [], False, False
    for d in dong:
        if d.startswith("flutter.versionName="):
            ra.append(f"flutter.versionName={ten_moi}"); co_ten = True
        elif d.startswith("flutter.versionCode="):
            ra.append(f"flutter.versionCode={ma_moi}"); co_ma = True
        else:
            ra.append(d)
    if not co_ten:
        ra.append(f"flutter.versionName={ten_moi}")
    if not co_ma:
        ra.append(f"flutter.versionCode={ma_moi}")
    lp_f.write_text("\n".join(ra) + "\n", encoding="utf-8")
    av_f = ROOT / "lib/core/app_version.dart"
    if av_f.exists():
        av = av_f.read_text(encoding="utf-8")
        av = re.sub(r"kAppVersion = '[^']+'",
                    f"kAppVersion = '{ten_moi}'", av, count=1)
        av = re.sub(r"kAppVersionCode = \d+",
                    f"kAppVersionCode = {ma_moi}", av, count=1)
        av_f.write_text(av, encoding="utf-8")
    print(f"Đã tăng version -> {ten_moi}+{ma_moi}")


def chen_local_maven() -> list[tuple[Path, str]]:
    """Chèn tạm local-maven; trả danh sách (file, nội dung gốc) để khôi phục."""
    kho = f'        maven {{ url = uri("{LOCAL_MAVEN}") }}'
    goc: list[tuple[Path, str]] = []

    settings_f = ROOT / "android/settings.gradle.kts"
    t = settings_f.read_text(encoding="utf-8")
    if "local-maven" not in t:
        goc.append((settings_f, t))
        t = t.replace(
            "    repositories {\n        google()",
            f"    repositories {{\n{kho}\n        google()",
            1,
        )
        if "dependencyResolutionManagement" not in t:
            t += (
                "\ndependencyResolutionManagement {\n"
                "    repositories {\n"
                f"{kho}\n        google()\n        mavenCentral()\n"
                "    }\n}\n"
            )
        settings_f.write_text(t, encoding="utf-8")

    build_f = ROOT / "android/build.gradle.kts"
    t = build_f.read_text(encoding="utf-8")
    if "local-maven" not in t:
        goc.append((build_f, t))
        # Bài học 5: phải vào allprojects (PREFER_PROJECT bỏ qua settings).
        t = t.replace(
            "allprojects {\n    repositories {\n        google()",
            f"allprojects {{\n    repositories {{\n{kho}\n        google()",
            1,
        )
        build_f.write_text(t, encoding="utf-8")
    return goc


def khoi_phuc(goc: list[tuple[Path, str]]) -> None:
    for f, noi_dung in goc:
        f.write_text(noi_dung, encoding="utf-8")
    if goc:
        print("Đã khôi phục file Gradle về nguyên trạng (không commit cấu hình tạm).")


def chay(cmd: list[str], *, cwd: Path = ROOT) -> None:
    print("+ " + " ".join(cmd))
    subprocess.run(cmd, cwd=cwd, check=True)


def kiem_apk(ver: tuple[str, int], ma: int, bat_dau: float, flavor: str) -> None:
    print("== Kiểm APK arm64 ==")
    apk = apk_arm64(flavor)
    if not apk.exists():
        raise SystemExit(
            f"LỖI: không có {apk} — chỉ có APK fat {apk_fat(flavor).exists()}"
            " (bài học 7: thiếu split-per-abi?)"
        )
    mtime = apk.stat().st_mtime
    if mtime < bat_dau:
        raise SystemExit("LỖI: APK arm64 cũ hơn lúc bắt đầu build — không giao nhầm bản cũ.")
    du_lieu = apk.read_bytes()
    sha = hashlib.sha256(du_lieu).hexdigest()
    print(f"  File: {apk}")
    print(f"  Dung lượng: {len(du_lieu):,} byte")
    print(f"  SHA-256: {sha}")
    aapt2 = cong_cu_sdk("aapt2")
    badging = subprocess.run(
        [str(aapt2), "dump", "badging", str(apk)],
        capture_output=True, text=True, check=True,
    ).stdout
    dong1 = badging.splitlines()[0] if badging else ""
    print(f"  aapt2: {dong1}")
    ten = ten_version_moi(ver, ma)
    if f"versionCode='{ma}'" not in dong1 or f"versionName='{ten}'" not in dong1:
        raise SystemExit(f"LỖI: version trong APK không khớp {ten}+{ma}")
    pkg, nhan = FLAVORS[flavor]
    if f"name='{pkg}'" not in dong1:
        raise SystemExit(f"LỖI: package trong APK không khớp flavor {flavor} ({pkg})")
    if f"application-label:'{nhan}'" not in badging:
        raise SystemExit(f"LỖI: nhãn trong APK không khớp flavor {flavor} ({nhan})")
    apksigner = cong_cu_sdk("apksigner")
    env_java = dict(
        os.environ,
        JAVA_HOME=str(JAVA_HOME),
        PATH=f"{JAVA_HOME / 'bin'}:{os.environ.get('PATH', '')}",
    )
    kq = subprocess.run(
        [str(apksigner), "verify", "--verbose", str(apk)],
        capture_output=True, text=True, env=env_java,
    )
    print("  apksigner:\n    " + "\n    ".join(kq.stdout.strip().splitlines()[:6]))
    if kq.returncode != 0:
        raise SystemExit(f"LỖI: apksigner verify thất bại: {kq.stderr.strip()}")
    if flavor == "prod":
        # Đối chiếu vân tay chứng chỉ ký với khóa phát hành kỳ vọng
        # (BUILD-NOTES.md): ký nhầm khóa debug/khóa khác là dừng, không giao.
        kq2 = subprocess.run(
            [str(apksigner), "verify", "--print-certs", str(apk)],
            capture_output=True, text=True, env=env_java,
        )
        m = re.search(r"certificate SHA-256 digest:\s*([0-9A-Fa-f:]+)",
                      kq2.stdout)
        van_tay = (m.group(1).replace(":", "").upper() if m else "")
        ky_vong = VAN_TAY_CHUNG_CHI_PROD.replace(":", "").upper()
        if kq2.returncode != 0 or van_tay != ky_vong:
            raise SystemExit(
                "LỖI: vân tay SHA-256 chứng chỉ ký flavor prod không khớp "
                f"khóa phát hành kỳ vọng {VAN_TAY_CHUNG_CHI_PROD} "
                f"(APK ký bằng: {m.group(1) if m else 'không đọc được'}) — "
                "không giao APK này."
            )
        print(f"  Vân tay chứng chỉ prod khớp khóa phát hành: "
              f"{VAN_TAY_CHUNG_CHI_PROD}")
    ten_ban_giao = kiem_ten_file_ban_giao(ten_file_ban_giao(ma))
    print(f"OK: APK arm64 flavor {flavor} {ten} (versionCode {ma}), "
          f"{len(du_lieu):,} byte, SHA-256 {sha}")
    print(f"Tên file bàn giao (đã qua kiểm tra quy tắc cứng): {ten_ban_giao}")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--check", action="store_true",
                    help="chỉ kiểm tra bẫy BUILD-NOTES, không sửa/build")
    ap.add_argument("--dry-run", action="store_true",
                    help="kiểm tra + in kế hoạch, không sửa/build")
    ap.add_argument("--no-bump", action="store_true", help="giữ version hiện tại")
    ap.add_argument("--version", type=int, help="ép mã bản XXXX")
    ap.add_argument("--skip-test", action="store_true",
                    help="bỏ flutter test (phải ghi rõ khi bàn giao)")
    ap.add_argument("--flavor", choices=sorted(FLAVORS), default="thu",
                    help="kênh build: test (mặc định, .test) hoặc prod (phát hành)")
    args = ap.parse_args()

    ver = chay_kiem_tra(args.flavor)
    if loi:
        print(f"\n{len(loi)} lỗi chặn — sửa xong mới build:")
        for e in loi:
            print(f"  - {e}")
        return 1
    if canh_bao:
        print(f"\n{len(canh_bao)} cảnh báo (không chặn):")
        for e in canh_bao:
            print(f"  - {e}")
    if ver is None:
        return 1
    if args.version is not None and args.version <= ver[1]:
        print(f"\nLỖI: --version {args.version} không lớn hơn mã hiện tại "
              f"{ver[1]} — versionCode chỉ tăng, không lùi/trùng "
              "(Android/Play coi mã nhỏ hơn/bằng là bản cũ).")
        return 1
    ma_moi = args.version or (ver[1] if args.no_bump else ver[1] + 1)
    if args.check:
        print("\n--check: kiểm tra xong, không sửa file, không build.")
        return 0
    in_ke_hoach(ver, ma_moi, args.flavor)
    if args.dry_run:
        print("\n--dry-run: không sửa file, không build.")
        return 0

    if not args.no_bump or args.version:
        tang_version(ver, ma_moi)
    chay([str(FLUTTER), "analyze"])
    if not args.skip_test:
        chay([str(FLUTTER), "test"])
    bat_dau = time.time()
    goc = chen_local_maven()
    try:
        chay(lenh_gradle(args.flavor), cwd=ROOT / "android")
    finally:
        khoi_phuc(goc)
    kiem_apk(ver, ma_moi, bat_dau, args.flavor)
    return 0


if __name__ == "__main__":
    sys.exit(main())
