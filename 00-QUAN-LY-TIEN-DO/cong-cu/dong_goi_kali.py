"""Đóng gói thư mục KALI-LAB thành KALI-LAB.zip (giữ xuống dòng LF, giữ quyền chạy).

Chạy: python dong_goi_kali.py
Trên Kali: unzip KALI-LAB.zip -d ~ && mv ~/KALI-LAB ~/learn-linux  (hoặc xem KALI-LAB/README.md)
"""

from __future__ import annotations

import sys
import zipfile
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[2]
SRC = REPO_ROOT / "KALI-LAB"
OUT = REPO_ROOT / "KALI-LAB.zip"
TEXT_SUFFIXES = {".sh", ".md", ".txt", ".py", ".json", ".conf"}


def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    if not SRC.is_dir():
        print(f"Không thấy thư mục {SRC}")
        return 1
    count = 0
    with zipfile.ZipFile(OUT, "w", zipfile.ZIP_DEFLATED) as zf:
        for path in sorted(SRC.rglob("*")):
            if path.is_dir():
                continue
            arc = Path("KALI-LAB") / path.relative_to(SRC)
            data = path.read_bytes()
            if path.suffix in TEXT_SUFFIXES:
                data = data.replace(b"\r\n", b"\n")
            info = zipfile.ZipInfo(arc.as_posix())
            info.compress_type = zipfile.ZIP_DEFLATED
            mode = 0o755 if path.suffix == ".sh" else 0o644
            info.external_attr = (0o100000 | mode) << 16
            zf.writestr(info, data)
            count += 1
    print(f"Đã tạo {OUT} ({count} file)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
