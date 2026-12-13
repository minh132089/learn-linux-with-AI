"""Tạo lại file Excel tiến độ sau khi giao_trinh.json đổi (thêm/bớt bài, course),
GIỮ NGUYÊN dữ liệu người học đã nhập (khớp theo mã bài).

Chạy:  python tao_lai_excel.py      (đóng Excel trước)
Bản cũ được giữ lại cạnh file chính: <tên>.truoc-<YYYYMMDD-HHMM>.xlsx
"""

from __future__ import annotations

import datetime as dt
import shutil
import sys

from openpyxl import load_workbook

import tao_file_excel as t

LESSON_INPUT = ["trang_thai", "ngay", "diem", "do_kho", "tu_tin", "gio_thuc", "ghi_chu"]
REVIEW_INPUT = ["ngay", "tu_nhan_xet", "tom_tat", "viec_can_lam", "ap_dung", "file"]


def lessons_by_code(ws) -> dict[str, dict]:
    out, row = {}, t.FIRST_ROW
    while ws[f"A{row}"].value:
        out[ws[f"A{row}"].value] = {k: ws[f"{t.LESSON_COLS[k]}{row}"].value for k in LESSON_INPUT}
        row += 1
    return out


def reviews_by_course(ws) -> dict[int, dict]:
    out, row = {}, t.FIRST_ROW
    while ws[f"{t.REVIEW_COLS['so']}{row}"].value:
        so = ws[f"{t.REVIEW_COLS['so']}{row}"].value
        out[so] = {k: ws[f"{t.REVIEW_COLS[k]}{row}"].value for k in REVIEW_INPUT}
        row += 1
    return out


def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    path = t.OUTPUT
    if not path.exists():
        print(f"Chưa có {path.name}. Chạy tao_file_excel.py để tạo mới.")
        return 1
    stamp = dt.datetime.now().strftime("%Y%m%d-%H%M")
    backup = path.with_name(f"{path.stem}.truoc-{stamp}.xlsx")
    try:
        shutil.copy2(path, backup)
        old = load_workbook(path)
    except PermissionError:
        print("File Excel đang mở. Đóng Excel rồi chạy lại.")
        return 1
    lessons = lessons_by_code(old[t.SHEET_LESSONS])
    reviews = reviews_by_course(old[t.SHEET_REVIEW])

    tmp = path.with_name("_tmp_tao_lai.xlsx")
    t.build(tmp)
    new = load_workbook(tmp)

    ws, row, copied = new[t.SHEET_LESSONS], t.FIRST_ROW, 0
    while ws[f"A{row}"].value:
        vals = lessons.pop(ws[f"A{row}"].value, None)
        if vals:
            for k, v in vals.items():
                if v is not None:
                    ws[f"{t.LESSON_COLS[k]}{row}"].value = v
            copied += 1
        row += 1

    rv, row = new[t.SHEET_REVIEW], t.FIRST_ROW
    while rv[f"{t.REVIEW_COLS['so']}{row}"].value:
        vals = reviews.get(rv[f"{t.REVIEW_COLS['so']}{row}"].value, {})
        for k, v in vals.items():
            if v is not None:
                rv[f"{t.REVIEW_COLS[k]}{row}"].value = v
        row += 1

    o_log, n_log = old[t.SHEET_LOG], new[t.SHEET_LOG]
    for r in range(t.FIRST_ROW, t.FIRST_ROW + t.LOG_ROWS):
        for c in range(1, 8):
            n_log.cell(row=r, column=c).value = o_log.cell(row=r, column=c).value

    new.save(path)
    tmp.unlink()
    print(f"Đã tạo lại {path.name}: giữ dữ liệu của {copied} bài. Bản cũ: {backup.name}")
    if lessons:
        print("Cảnh báo, các mã bài cũ không còn trong giáo trình (dữ liệu chỉ còn ở bản cũ): "
              + ", ".join(sorted(lessons)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
