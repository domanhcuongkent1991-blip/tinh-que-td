#!/usr/bin/env python3
"""Build APK release arm64 một lệnh cho Tinh Quẻ — tự kiểm các bẫy
trong BUILD-NOTES.md (quy trình v2, 12/12/2026).

Một lệnh đầy đủ:
    python3 tools/build_release.py
    = tăng version 1.0.0-XXXX (pubspec + android/local.properties)
      -> flutter analyze -> flutter test toàn bộ
      -> GradleMain trực tiếp (javaagent, không script launcher
         chèn -Xmx64m) assembleRelease offline, split-per-abi
      -> kiểm APK arm64: aapt2 (package/version), apksigner,
         dung lượng + SHA-256, mtime mới (không giao nhầm APK cũ/fat).

Chạy khô / chỉ kiểm tra (KHÔNG sửa file, KHÔNG build):
    python3 tools/build_release.py --check
    python3 tools/build_release.py --dry-run

Tùy chọn: --no-bump (giữ version hiện tại), --version 2006 (ép mã),
--skip-test (chỉ khi đã chạy test ở mốc chốt — ghi rõ khi bàn giao).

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
APK_ARM64 = ROOT / "build/app/outputs/flutter-apk/app-arm64-v8a-release.apk"
APK_FAT = ROOT / "build/app/outputs/flutter-apk/app-release.apk"

loi: list[str] = []
canh_bao: list[str] = []


def kiem(dieu_kien: bool, mo_ta: str, *, bat_buoc: bool = True) -> bool:
    print(f"  [{'OK' if dieu_kien else ('LỖI' if bat_buoc else 'CẢNH BÁO')}] {mo_ta}")
    if not dieu_kien:
        (loi if bat_buoc else canh_bao).append(mo_ta)
    return dieu_kien


def doc_version() -> tuple[str, int] | None:
    m = re.search(
        r"^version:\s*(\d+\.\d+\.\d+)-(\d+)\+(\d+)\s*$",
        (ROOT / "pubspec.yaml").read_text(encoding="utf-8"),
        re.M,
    )
    if not m or m.group(2) != m.group(3):
        return None
    return m.group(1), int(m.group(2))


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


def chay_kiem_tra() -> tuple[str, int] | None:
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
    kiem(ver is not None, "pubspec version dạng X.Y.Z-XXXX+XXXX (hai mã khớp)")
    if ver:
        print(f"  [OK] version hiện tại: {ver[0]}-{ver[1]}+{ver[1]}"
              f" -> bản kế: {ver[0]}-{ver[1] + 1}+{ver[1] + 1}")
        lp = doc_local_properties()
        khop = (
            lp.get("flutter.versionName") == f"{ver[0]}-{ver[1]}"
            and lp.get("flutter.versionCode") == str(ver[1])
        )
        kiem(
            khop,
            "android/local.properties flutter.versionName/Code khớp pubspec"
            " (script đồng bộ khi tăng version)",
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


def lenh_gradle() -> list[str]:
    xmx = os.environ.get("TQ_XMX", "1536m")
    cmd = [
        str(JAVA_HOME / "bin/java"),
        "-Xms256m", f"-Xmx{xmx}", "-XX:MaxMetaspaceSize=512m",
        "-XX:+HeapDumpOnOutOfMemoryError", "-Dfile.encoding=UTF-8",
        f"-javaagent:{GRADLE_HOME}/lib/agents/gradle-instrumentation-agent-9.5.0.jar",
        "-cp", str(GRADLE_HOME / "lib/gradle-launcher-9.5.0.jar"),
        "org.gradle.launcher.GradleMain",
        "assembleRelease", "--offline", "--no-daemon",
        # Bài học 7: thiếu 2 cờ này chỉ ra APK fat, arm64 là file cũ.
        "-Psplit-per-abi=true",
        "-Pforce-version-code-ignoring-abi=true",
    ]
    if OFFLINE_INIT.exists():
        cmd += ["-I", str(OFFLINE_INIT)]
    return cmd


def in_ke_hoach(ver: tuple[str, int], ma_moi: int) -> None:
    print("== Kế hoạch build ==")
    print(f"  1. Tăng version -> {ver[0]}-{ma_moi}+{ma_moi}"
          " (pubspec.yaml + android/local.properties)")
    print(f"  2. {FLUTTER} analyze")
    print(f"  3. {FLUTTER} test")
    print("  4. Chèn tạm local-maven vào settings.gradle.kts"
          " (pluginManagement + dependencyResolutionManagement)"
          " và build.gradle.kts (allprojects), khôi phục sau build")
    print("  5. " + " ".join(lenh_gradle()))
    print(f"  6. Kiểm {APK_ARM64.relative_to(ROOT)}: mtime mới, aapt2"
          " package/version, apksigner verify, dung lượng + SHA-256")


def tang_version(ver: tuple[str, int], ma_moi: int) -> None:
    pub = ROOT / "pubspec.yaml"
    t = pub.read_text(encoding="utf-8")
    t = re.sub(
        r"^version:\s*\d+\.\d+\.\d+-\d+\+\d+\s*$",
        f"version: {ver[0]}-{ma_moi}+{ma_moi}",
        t, count=1, flags=re.M,
    )
    pub.write_text(t, encoding="utf-8")
    lp_f = ROOT / "android/local.properties"
    dong = lp_f.read_text(encoding="utf-8").splitlines() if lp_f.exists() else []
    ra, co_ten, co_ma = [], False, False
    for d in dong:
        if d.startswith("flutter.versionName="):
            ra.append(f"flutter.versionName={ver[0]}-{ma_moi}"); co_ten = True
        elif d.startswith("flutter.versionCode="):
            ra.append(f"flutter.versionCode={ma_moi}"); co_ma = True
        else:
            ra.append(d)
    if not co_ten:
        ra.append(f"flutter.versionName={ver[0]}-{ma_moi}")
    if not co_ma:
        ra.append(f"flutter.versionCode={ma_moi}")
    lp_f.write_text("\n".join(ra) + "\n", encoding="utf-8")
    print(f"Đã tăng version -> {ver[0]}-{ma_moi}+{ma_moi}")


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


def kiem_apk(ver: tuple[str, int], ma: int, bat_dau: float) -> None:
    print("== Kiểm APK arm64 ==")
    if not APK_ARM64.exists():
        raise SystemExit(
            f"LỖI: không có {APK_ARM64} — chỉ có APK fat {APK_FAT.exists()}"
            " (bài học 7: thiếu split-per-abi?)"
        )
    mtime = APK_ARM64.stat().st_mtime
    if mtime < bat_dau:
        raise SystemExit("LỖI: APK arm64 cũ hơn lúc bắt đầu build — không giao nhầm bản cũ.")
    du_lieu = APK_ARM64.read_bytes()
    sha = hashlib.sha256(du_lieu).hexdigest()
    print(f"  File: {APK_ARM64}")
    print(f"  Dung lượng: {len(du_lieu):,} byte")
    print(f"  SHA-256: {sha}")
    aapt2 = cong_cu_sdk("aapt2")
    badging = subprocess.run(
        [str(aapt2), "dump", "badging", str(APK_ARM64)],
        capture_output=True, text=True, check=True,
    ).stdout
    dong1 = badging.splitlines()[0] if badging else ""
    print(f"  aapt2: {dong1}")
    if f"versionCode='{ma}'" not in dong1 or f"versionName='{ver[0]}-{ma}'" not in dong1:
        raise SystemExit(f"LỖI: version trong APK không khớp {ver[0]}-{ma}+{ma}")
    apksigner = cong_cu_sdk("apksigner")
    kq = subprocess.run(
        [str(apksigner), "verify", "--verbose", str(APK_ARM64)],
        capture_output=True, text=True,
    )
    print("  apksigner:\n    " + "\n    ".join(kq.stdout.strip().splitlines()[:6]))
    if kq.returncode != 0:
        raise SystemExit(f"LỖI: apksigner verify thất bại: {kq.stderr.strip()}")
    print(f"OK: APK arm64 {ver[0]}-{ma} (versionCode {ma}), "
          f"{len(du_lieu):,} byte, SHA-256 {sha}")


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
    args = ap.parse_args()

    ver = chay_kiem_tra()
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
    ma_moi = args.version or (ver[1] if args.no_bump else ver[1] + 1)
    if args.check:
        print("\n--check: kiểm tra xong, không sửa file, không build.")
        return 0
    in_ke_hoach(ver, ma_moi)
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
        chay(lenh_gradle(), cwd=ROOT / "android")
    finally:
        khoi_phuc(goc)
    kiem_apk(ver, ma_moi, bat_dau)
    return 0


if __name__ == "__main__":
    sys.exit(main())
