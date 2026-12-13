"""Đọc / cập nhật file Excel tiến độ. Dùng cho bạn và cho AI.

Ví dụ:
  python tien_do.py xuat --course 1
  python tien_do.py cap-nhat c1-b2 --trang-thai xong --diem 100 --do-kho 2 --tu-tin 4 \
         --gio 1.5 --ghi-chu "vướng ở find -perm"
  python tien_do.py nhap-ket-qua-lab                 (đọc ket-qua-lab.csv, điền điểm cao nhất)
  python tien_do.py ghi-danh-gia --course 1 --tom-tat "..." --viec-can-lam "..."

Nhớ ĐÓNG file Excel trước khi cập nhật.
"""

from __future__ import annotations

import argparse
import csv
import datetime as dt
import sys
from dataclasses import dataclass
from pathlib import Path

from openpyxl import load_workbook

from tao_file_excel import (FIRST_ROW, LESSON_COLS, OUTPUT, REVIEW_COLS,
                            SHEET_LESSONS, SHEET_LOG, SHEET_REVIEW, STATUS_DOING,
                            STATUS_DONE, STATUS_TODO, TRACKER_DIR, load_curriculum)

STATUS_ALIASES = {
    "xong": STATUS_DONE, "done": STATUS_DONE,
    "dang": STATUS_DOING, "đang": STATUS_DOING, "doing": STATUS_DOING,
    "chua": STATUS_TODO, "chưa": STATUS_TODO, "todo": STATUS_TODO,
}
DEFAULT_CSV = TRACKER_DIR / "ket-qua-lab.csv"


@dataclass(frozen=True)
class Lesson:
    row: int
    ma: str
    course: str
    ten: str
    trang_thai: str
    ngay: str
    diem: object
    do_kho: object
    tu_tin: object
    gio_thuc: object
    ghi_chu: str


def _cell(ws, key: str, row: int):
    return ws[f"{LESSON_COLS[key]}{row}"]


def _fmt(value) -> str:
    if value is None or value == "":
        return "–"
    if isinstance(value, (dt.datetime, dt.date)):
        return value.strftime("%d/%m/%Y")
    return str(value)


def read_lessons(ws) -> list[Lesson]:
    out = []
    row = FIRST_ROW
    while ws[f"A{row}"].value:
        g = lambda k: _cell(ws, k, row).value  # noqa: E731
        out.append(Lesson(row, g("ma"), g("course"), g("ten"), g("trang_thai") or STATUS_TODO,
                          _fmt(g("ngay")), g("diem"), g("do_kho"), g("tu_tin"),
                          g("gio_thuc"), g("ghi_chu") or ""))
        row += 1
    return out


def find_row(ws, ma: str) -> int:
    for lesson in read_lessons(ws):
        if lesson.ma == ma.lower():
            return lesson.row
    raise SystemExit(f"Không tìm thấy mã bài '{ma}'. Ví dụ đúng: c1-b2")


def save(wb, path: Path) -> None:
    try:
        wb.save(path)
    except PermissionError:
        raise SystemExit("Không ghi được: file Excel đang mở. Đóng Excel rồi chạy lại.")


def _avg(values: list) -> str:
    nums = [v for v in values if isinstance(v, (int, float))]
    return f"{sum(nums) / len(nums):.1f}" if nums else "–"


def read_lab_csv(path: Path) -> list[dict]:
    if not path.exists():
        return []
    with path.open(encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f))


# --- Lệnh: xuat --------------------------------------------------------
def cmd_xuat(args) -> None:
    wb = load_workbook(args.file)
    lessons = read_lessons(wb[SHEET_LESSONS])
    cur = load_curriculum()
    course = next((c for c in cur["courses"] if c["so"] == args.course), None)
    if course is None:
        raise SystemExit(f"Không có course {args.course}.")
    prefix = f"{course['ma']}-"
    mine = [x for x in lessons if x.ma.startswith(prefix)]
    done = [x for x in mine if x.trang_thai == STATUS_DONE]

    print(f"# Dữ liệu course {course['so']}: {course['ten']}\n")
    print(f"- Hoàn thành: {len(done)}/{len(mine)} bài")
    print(f"- Điểm lab TB: {_avg([x.diem for x in mine])} · Độ khó TB: {_avg([x.do_kho for x in mine])}"
          f" · Tự tin TB: {_avg([x.tu_tin for x in mine])}")
    planned = sum(b["gio"] for b in course["bai"])
    real = sum(x.gio_thuc for x in mine if isinstance(x.gio_thuc, (int, float)))
    print(f"- Giờ dự kiến: {planned:g} · Giờ thực tế: {real:g}\n")

    print("## Từng bài\n")
    print("| Mã | Bài | Trạng thái | Ngày xong | Điểm lab | Độ khó | Tự tin | Giờ | Chỗ vướng |")
    print("|---|---|---|---|---|---|---|---|---|")
    for x in mine:
        print(f"| {x.ma} | {x.ten} | {x.trang_thai} | {x.ngay} | {_fmt(x.diem)} | {_fmt(x.do_kho)} "
              f"| {_fmt(x.tu_tin)} | {_fmt(x.gio_thuc)} | {x.ghi_chu.replace('|', '/') or '–'} |")

    review = wb[SHEET_REVIEW]
    rrow = FIRST_ROW + course["so"] - 1
    note = review[f"{REVIEW_COLS['tu_nhan_xet']}{rrow}"].value
    print(f"\n## Tự nhận xét của người học\n\n{note or '(chưa ghi)'}")

    print("\n## Nhật ký học\n")
    log = wb[SHEET_LOG]
    rows = []
    for r in range(FIRST_ROW + 1, log.max_row + 1):  # dòng FIRST_ROW là ví dụ
        code = log[f"B{r}"].value
        if code and str(code).startswith(prefix):
            rows.append([_fmt(log.cell(row=r, column=c).value) for c in range(1, 8)])
    if rows:
        print("| Ngày | Mã | Phút | Đã làm | Vướng | Đã gỡ | Cảm nhận |")
        print("|---|---|---|---|---|---|---|")
        for vals in rows:
            print("| " + " | ".join(v.replace("|", "/") for v in vals) + " |")
    else:
        print("(không có dòng nào)")

    print("\n## Lịch sử chấm lab (ket-qua-lab.csv)\n")
    hist = [h for h in read_lab_csv(args.csv) if h.get("ma_bai", "").startswith(prefix)]
    if hist:
        attempts: dict[str, list[str]] = {}
        for h in hist:
            attempts.setdefault(h["ma_bai"], []).append(h["phan_tram"])
        for ma, pcts in attempts.items():
            print(f"- {ma}: {len(pcts)} lần chấm, điểm theo thứ tự: {' → '.join(pcts)}")
    else:
        print("(không có, có thể bạn làm lab trên máy Kali khác và chưa chép file CSV về)")


# --- Lệnh: cap-nhat ----------------------------------------------------
def cmd_cap_nhat(args) -> None:
    wb = load_workbook(args.file)
    ws = wb[SHEET_LESSONS]
    row = find_row(ws, args.ma)
    if args.trang_thai:
        status = STATUS_ALIASES.get(args.trang_thai.lower())
        if status is None:
            raise SystemExit("Trạng thái chỉ nhận: xong | dang | chua")
        _cell(ws, "trang_thai", row).value = status
        if status == STATUS_DONE and not _cell(ws, "ngay", row).value and not args.ngay:
            _cell(ws, "ngay", row).value = dt.date.today()
    if args.ngay:
        _cell(ws, "ngay", row).value = dt.date.fromisoformat(args.ngay)
    for key, val, lo, hi in (("diem", args.diem, 0, 100), ("do_kho", args.do_kho, 1, 5),
                             ("tu_tin", args.tu_tin, 1, 5)):
        if val is not None:
            if not lo <= val <= hi:
                raise SystemExit(f"{key} phải trong khoảng {lo}–{hi}")
            _cell(ws, key, row).value = val
    if args.gio is not None:
        _cell(ws, "gio_thuc", row).value = args.gio
    if args.ghi_chu:
        old = _cell(ws, "ghi_chu", row).value
        _cell(ws, "ghi_chu", row).value = f"{old}; {args.ghi_chu}" if old else args.ghi_chu
    save(wb, args.file)
    print(f"Đã cập nhật {args.ma}.")


# --- Lệnh: nhap-ket-qua-lab -------------------------------------------
def cmd_nhap(args) -> None:
    hist = read_lab_csv(args.csv)
    if not hist:
        raise SystemExit(f"Không có dữ liệu trong {args.csv}")
    best: dict[str, int] = {}
    for h in hist:
        try:
            best[h["ma_bai"]] = max(best.get(h["ma_bai"], 0), int(h["phan_tram"]))
        except (KeyError, ValueError):
            continue
    wb = load_workbook(args.file)
    ws = wb[SHEET_LESSONS]
    changed = []
    for lesson in read_lessons(ws):
        score = best.get(lesson.ma)
        if score is None:
            continue
        current = lesson.diem if isinstance(lesson.diem, (int, float)) else -1
        if score > current:
            _cell(ws, "diem", lesson.row).value = score
            changed.append(f"{lesson.ma}={score}%")
        if lesson.trang_thai == STATUS_TODO:
            _cell(ws, "trang_thai", lesson.row).value = STATUS_DOING
    save(wb, args.file)
    print("Đã nhập: " + (", ".join(changed) if changed else "không có điểm mới"))


# --- Lệnh: ghi-danh-gia -----------------------------------------------
def cmd_ghi_danh_gia(args) -> None:
    wb = load_workbook(args.file)
    ws = wb[SHEET_REVIEW]
    row = FIRST_ROW + args.course - 1
    if ws[f"{REVIEW_COLS['so']}{row}"].value != args.course:
        raise SystemExit(f"Không có course {args.course} trong sheet {SHEET_REVIEW}.")
    ws[f"{REVIEW_COLS['ngay']}{row}"].value = dt.date.today()
    ws[f"{REVIEW_COLS['tom_tat']}{row}"].value = args.tom_tat
    ws[f"{REVIEW_COLS['viec_can_lam']}{row}"].value = args.viec_can_lam
    if args.file_chi_tiet:
        ws[f"{REVIEW_COLS['file']}{row}"].value = args.file_chi_tiet
    save(wb, args.file)
    print(f"Đã ghi đánh giá course {args.course}.")


def main() -> None:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--file", type=Path, default=OUTPUT, help="Đường dẫn file Excel")
    ap.add_argument("--csv", type=Path, default=DEFAULT_CSV, help="File ket-qua-lab.csv")
    sub = ap.add_subparsers(dest="cmd", required=True)

    p = sub.add_parser("xuat", help="Xuất dữ liệu một course dạng markdown")
    p.add_argument("--course", type=int, required=True)
    p.set_defaults(func=cmd_xuat)

    p = sub.add_parser("cap-nhat", help="Cập nhật một bài")
    p.add_argument("ma")
    p.add_argument("--trang-thai")
    p.add_argument("--ngay", help="YYYY-MM-DD (mặc định hôm nay khi chọn xong)")
    p.add_argument("--diem", type=int)
    p.add_argument("--do-kho", type=int)
    p.add_argument("--tu-tin", type=int)
    p.add_argument("--gio", type=float)
    p.add_argument("--ghi-chu")
    p.set_defaults(func=cmd_cap_nhat)

    p = sub.add_parser("nhap-ket-qua-lab", help="Nhập điểm cao nhất từ ket-qua-lab.csv")
    p.set_defaults(func=cmd_nhap)

    p = sub.add_parser("ghi-danh-gia", help="Ghi tóm tắt đánh giá AI vào Excel")
    p.add_argument("--course", type=int, required=True)
    p.add_argument("--tom-tat", required=True)
    p.add_argument("--viec-can-lam", required=True)
    p.add_argument("--file-chi-tiet")
    p.set_defaults(func=cmd_ghi_danh_gia)

    args = ap.parse_args()
    args.func(args)


if __name__ == "__main__":
    main()
