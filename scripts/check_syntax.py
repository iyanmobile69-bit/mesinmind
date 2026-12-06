"""
Pemeriksa ringan keseimbangan tanda kurung file Dart.
Bukan pengganti `flutter analyze`, tetapi berguna mendeteksi kurung yang lupa ditutup
akibat pengeditan manual. Jalankan: python scripts/check_syntax.py
"""
import os
import sys

PAIRS = {")": "(", "]": "[", "}": "{"}


def check(path):
    with open(path, "r", encoding="utf-8") as f:
        src = f.read()

    stack = []
    line = 1
    i = 0
    n = len(src)
    in_line_comment = False
    in_block_comment = False
    string_quote = None  # "'" atau '"'
    raw = False
    triple = False

    while i < n:
        ch = src[i]
        nxt = src[i + 1] if i + 1 < n else ""
        if ch == "\n":
            line += 1
            in_line_comment = False
            i += 1
            continue
        if in_line_comment:
            i += 1
            continue
        if in_block_comment:
            if ch == "*" and nxt == "/":
                in_block_comment = False
                i += 2
                continue
            i += 1
            continue
        if string_quote:
            if raw:
                if ch == string_quote:
                    string_quote = None
                    raw = False
            else:
                if ch == "\\":
                    i += 2
                    continue
                if triple:
                    if src[i : i + 3] == string_quote * 3:
                        string_quote = None
                        triple = False
                        i += 3
                        continue
                elif ch == string_quote:
                    string_quote = None
            i += 1
            continue
        # bukan di dalam string/komentar
        if ch == "/" and nxt == "/":
            in_line_comment = True
            i += 2
            continue
        if ch == "/" and nxt == "*":
            in_block_comment = True
            i += 2
            continue
        if ch in "'\"":
            # deteksi raw string r'...' dan triple quote
            prev = src[i - 1] if i > 0 else ""
            raw = prev == "r"
            triple = src[i : i + 3] == ch * 3
            string_quote = ch
            i += 3 if triple else 1
            continue
        if ch in "([{":
            stack.append((ch, line))
        elif ch in ")]}":
            if not stack:
                return f"{path}:{line}: '{ch}' tanpa pembuka"
            opener, oline = stack.pop()
            if opener != PAIRS[ch]:
                return f"{path}:{line}: '{ch}' menutup '{opener}' dari baris {oline}"
        i += 1

    if stack:
        opener, oline = stack[-1]
        return f"{path}:{oline}: '{opener}' tidak ditutup"
    if string_quote:
        return f"{path}: string tidak ditutup"
    return None


def main():
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    targets = []
    for folder in ("lib", "test"):
        base = os.path.join(root, folder)
        for dirpath, _, files in os.walk(base):
            for name in files:
                if name.endswith(".dart"):
                    targets.append(os.path.join(dirpath, name))

    problems = 0
    for path in sorted(targets):
        result = check(path)
        if result:
            problems += 1
            print("[MASALAH] " + os.path.relpath(result.split(":")[0], root)
                  + ":" + ":".join(result.split(":")[1:]))
    print(f"Selesai. {len(targets)} file diperiksa, {problems} masalah.")
    sys.exit(1 if problems else 0)


if __name__ == "__main__":
    main()
