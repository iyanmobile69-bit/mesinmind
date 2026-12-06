"""
Tambahkan konfigurasi Android yang dibutuhkan plugin notifikasi lokal:
1. core library desugaring aktif di android/app/build.gradle(.kts)
2. dependency desugar_jdk_libs
3. minSdk 23 (aman untuk flutter_local_notifications)

Jalankan dari folder proyek:  python scripts/patch_android.py
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
APP_DIR = os.path.join(ROOT, "android", "app")


def find_gradle_file():
    for name in ("build.gradle.kts", "build.gradle"):
        path = os.path.join(APP_DIR, name)
        if os.path.exists(path):
            return path
    return None


def patch(path):
    with open(path, "r", encoding="utf-8") as f:
        text = f.read()
    is_kts = path.endswith(".kts")
    changed = []

    # 1) compileOptions -> aktifkan desugaring
    desugar_line = (
        "        isCoreLibraryDesugaringEnabled = true"
        if is_kts
        else "        coreLibraryDesugaringEnabled true"
    )
    if "coreLibraryDesugaringEnabled" not in text:
        if re.search(r"compileOptions\s*\{", text):
            text = re.sub(
                r"(compileOptions\s*\{)",
                r"\1\n" + desugar_line,
                text,
                count=1,
            )
        else:
            block = "    compileOptions {\n" + desugar_line + \
                    "\n        sourceCompatibility = JavaVersion.VERSION_17" + \
                    "\n        targetCompatibility = JavaVersion.VERSION_17\n    }\n"
            text = re.sub(r"(\nandroid\s*\{)", r"\1\n" + block, text, count=1)
        changed.append("desugaring aktif")

    # 2) dependency desugar_jdk_libs
    dep_line = (
        '    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")'
        if is_kts
        else "    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.0.4'"
    )
    if "desugar_jdk_libs" not in text:
        if re.search(r"^dependencies\s*\{", text, flags=re.M):
            text = re.sub(
                r"(^dependencies\s*\{)",
                r"\1\n" + dep_line,
                text,
                count=1,
                flags=re.M,
            )
        else:
            text += "\ndependencies {\n" + dep_line + "\n}\n"
        changed.append("dependency desugar_jdk_libs")

    # 3) minSdk 23
    if is_kts:
        if re.search(r"minSdk\s*=\s*flutter\.minSdkVersion", text):
            text = re.sub(
                r"minSdk\s*=\s*flutter\.minSdkVersion", "minSdk = 23", text, count=1
            )
            changed.append("minSdk 23")
        elif not re.search(r"minSdk\s*=\s*2[3-9]", text):
            text = re.sub(
                r"(defaultConfig\s*\{)",
                r"\1\n        minSdk = 23",
                text,
                count=1,
            )
            changed.append("minSdk 23 (baru)")
    else:
        if re.search(r"minSdkVersion\s+flutter\.minSdkVersion", text):
            text = re.sub(
                r"minSdkVersion\s+flutter\.minSdkVersion",
                "minSdkVersion 23",
                text,
                count=1,
            )
        if re.search(r"minSdkVersion\s+2[3-9]", text):
            changed.append("minSdk 23")
        else:
            text = re.sub(
                r"(defaultConfig\s*\{)",
                r"\1\n        minSdkVersion 23",
                text,
                count=1,
            )
            changed.append("minSdk 23 (baru)")

    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    print("[OK] " + os.path.relpath(path, ROOT) + " -> " + ", ".join(changed))


def copy_manifest():
    src = os.path.join(ROOT, "android_platform", "AndroidManifest.xml")
    dst = os.path.join(APP_DIR, "src", "main", "AndroidManifest.xml")
    if not os.path.exists(src):
        print("[SKIP] android_platform/AndroidManifest.xml tidak ada")
        return
    with open(src, "r", encoding="utf-8") as f:
        content = f.read()
    with open(dst, "w", encoding="utf-8") as f:
        f.write(content)
    print("[OK] AndroidManifest.xml disalin")


def main():
    if not os.path.isdir(APP_DIR):
        print("Folder android/app tidak ditemukan. Jalankan dulu:")
        print("  flutter create --platforms=android --org com.mesinmind "
              "--project-name mesinmind scaffold")
        print("  lalu salin folder scaffold/android ke proyek ini.")
        sys.exit(1)
    copy_manifest()
    gradle = find_gradle_file()
    if gradle is None:
        print("build.gradle(.kts) tidak ditemukan di android/app")
        sys.exit(1)
    patch(gradle)
    print("Selesai. Lanjutkan dengan: flutter pub get && flutter build apk --release")


if __name__ == "__main__":
    main()
