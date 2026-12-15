"""Tạo file Excel theo dõi tiến độ từ giao_trinh.json.

Chạy:  python tao_file_excel.py            (tạo mới, KHÔNG ghi đè nếu file đã có)
       python tao_file_excel.py --ghi-de   (tạo lại từ đầu, MẤT dữ liệu đã nhập)
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from openpyxl import Workbook
from openpyxl.formatting.rule import FormulaRule
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.utils import get_column_letter
from openpyxl.worksheet.datavalidation import DataValidation

HERE = Path(__file__).resolve().parent
TRACKER_DIR = HERE.parent
REPO_ROOT = TRACKER_DIR.parent
CURRICULUM = HERE / "giao_trinh.json"
OUTPUT = TRACKER_DIR / "Tien-do-hoc-Linux.xlsx"

# --- Hằng số dùng chung với tien_do.py ---------------------------------
STATUS_TODO = "⬜ Chưa học"
STATUS_DOING = "🟡 Đang học"
STATUS_DONE = "✅ Xong"
STATUSES = [STATUS_TODO, STATUS_DOING, STATUS_DONE]
APPLIED = ["Chưa", "Đang áp dụng", "Đã áp dụng"]

SHEET_GUIDE = "Hướng dẫn"
SHEET_DASH = "Tổng quan"
SHEET_LESSONS = "Bài học"
SHEET_REVIEW = "Đánh giá course"
SHEET_LOG = "Nhật ký học"

HEADER_ROW = 4
FIRST_ROW = 5
LOG_ROWS = 300

LESSON_COLS = {
    "ma": "A", "course": "B", "ten": "C", "ky_nang": "D", "gio": "E",
    "trang_thai": "F", "ngay": "G", "diem": "H", "do_kho": "I",
    "tu_tin": "J", "gio_thuc": "K", "ghi_chu": "L", "labex": "M", "secplus": "N",
    "helper": "O",
}
REVIEW_COLS = {
    "so": "A", "ten": "B", "tien_do": "C", "diem": "D", "do_kho": "E",
    "tu_tin": "F", "ngay": "G", "tu_nhan_xet": "H", "tom_tat": "I",
    "viec_can_lam": "J", "ap_dung": "K", "file": "L",
}

# --- Phong cách --------------------------------------------------------
FONT = "Arial"
INK = "1F2937"
KALI_BLUE = "367BF0"
MUTED = "6B7280"
F_TITLE = Font(name=FONT, size=18, bold=True, color=INK)
F_SUB = Font(name=FONT, size=10, italic=True, color=MUTED)
F_HEAD = Font(name=FONT, size=10, bold=True, color="FFFFFF")
F_BODY = Font(name=FONT, size=10, color=INK)
F_BOLD = Font(name=FONT, size=10, bold=True, color=INK)
F_LINK = Font(name=FONT, size=10, color=KALI_BLUE, underline="single")
F_KPI = Font(name=FONT, size=20, bold=True, color=KALI_BLUE)
F_KPI_LABEL = Font(name=FONT, size=9, bold=True, color=MUTED)
F_BAR = Font(name="Consolas", size=11, color=KALI_BLUE)
F_EXAMPLE = Font(name=FONT, size=10, italic=True, color="9CA3AF")

FILL_HEAD = PatternFill("solid", fgColor=INK)
FILL_INPUT = PatternFill("solid", fgColor="FFF7D6")
FILL_AI = PatternFill("solid", fgColor="E0F2FE")
FILL_KPI = PatternFill("solid", fgColor="F3F4F6")
FILL_DONE = PatternFill("solid", fgColor="DCFCE7")
FILL_DOING = PatternFill("solid", fgColor="FEF9C3")

THIN = Side(style="thin", color="D1D5DB")
BORDER = Border(left=THIN, right=THIN, top=THIN, bottom=THIN)
WRAP = Alignment(wrap_text=True, vertical="top")
CENTER = Alignment(horizontal="center", vertical="center", wrap_text=True)


def load_curriculum() -> dict:
    with CURRICULUM.open(encoding="utf-8") as f:
        return json.load(f)


def style_header(ws, row: int, headers: list[str]) -> None:
    for i, text in enumerate(headers, start=1):
        c = ws.cell(row=row, column=i, value=text)
        c.font, c.fill, c.alignment, c.border = F_HEAD, FILL_HEAD, CENTER, BORDER
    ws.row_dimensions[row].height = 32


def set_widths(ws, widths: dict[str, float]) -> None:
    for col, w in widths.items():
        ws.column_dimensions[col].width = w


def title(ws, text: str, sub: str) -> None:
    ws["A1"] = text
    ws["A1"].font = F_TITLE
    ws["A2"] = sub
    ws["A2"].font = F_SUB
    ws.row_dimensions[1].height = 30


# --- Sheet: Bài học -----------------------------------------------------
def build_lessons(ws, cur: dict) -> int:
    title(ws, "Danh sách bài học",
          "Ô nền vàng là ô bạn điền. Học xong một bài: chọn ✅ Xong ở cột Trạng thái "
          "và ghi thật lòng chỗ vướng, AI dựa vào đó để đánh giá.")
    headers = ["Mã bài", "Course", "Tên bài (bấm để mở)", "Kỹ năng chính",
               "Giờ dự kiến", "Trạng thái ▼", "Ngày xong", "Điểm lab (%)",
               "Độ khó (1–5)", "Tự tin (1–5)", "Giờ thực tế",
               "Chỗ vướng / ghi chú", "Tham khảo LabEx", "Slide Security+ (trung tâm)",
               "_helper"]
    style_header(ws, HEADER_ROW, headers)

    row = FIRST_ROW
    for course in cur["courses"]:
        course_label = f"C{course['so']} · {course['ten']}"
        for b in course["bai"]:
            loai = b.get("loai")
            if loai == "tinh-huong":  # không có trang lý thuyết, mở thẳng đề lab
                path = Path("..") / b["thu_muc"]
            else:
                path = Path("..") / course["thu_muc"] / b["thu_muc"] / "bai-hoc.md"
            icon = {"kiem-tra": "🧪 ", "tinh-huong": "🎭 "}.get(loai, "")
            ten = f"{icon}{b['ten']}"
            values = {
                "ma": b["ma"], "course": course_label, "ten": ten,
                "ky_nang": b["ky_nang"], "gio": b["gio"],
                "trang_thai": STATUS_TODO, "labex": b["labex"],
                "secplus": b.get("secplus", ""),
            }
            for key, col in LESSON_COLS.items():
                c = ws[f"{col}{row}"]
                if key in values:
                    c.value = values[key]
                c.font, c.border, c.alignment = F_BODY, BORDER, WRAP
            link = ws[f"C{row}"]
            link.hyperlink = str(path).replace("/", "\\")
            link.font = F_LINK
            ws[f"A{row}"].font = F_BOLD
            ws[f"E{row}"].number_format = "0.0"
            ws[f"G{row}"].number_format = "dd/mm/yyyy"
            ws[f"K{row}"].number_format = "0.0"
            for col in "FGHIJKL":
                ws[f"{col}{row}"].fill = FILL_INPUT
            for col in "EFGHIJK":
                ws[f"{col}{row}"].alignment = CENTER
            ws[f"O{row}"] = f'=IF(F{row}="{STATUS_DONE}","",ROW())'
            row += 1
    last = row - 1

    rng = f"A{FIRST_ROW}:N{last}"
    ws.conditional_formatting.add(
        rng, FormulaRule(formula=[f'$F{FIRST_ROW}="{STATUS_DONE}"'], fill=FILL_DONE))
    ws.conditional_formatting.add(
        rng, FormulaRule(formula=[f'$F{FIRST_ROW}="{STATUS_DOING}"'], fill=FILL_DOING))

    dv_status = DataValidation(type="list", formula1='"' + ",".join(STATUSES) + '"',
                               allow_blank=False, showErrorMessage=True,
                               errorTitle="Trạng thái", error="Chọn trong danh sách.")
    dv_score = DataValidation(type="whole", operator="between", formula1="0", formula2="100",
                              showErrorMessage=True, error="Nhập số từ 0 đến 100.")
    dv_scale = DataValidation(type="whole", operator="between", formula1="1", formula2="5",
                              showErrorMessage=True, error="Nhập số từ 1 (thấp) đến 5 (cao).")
    dv_hours = DataValidation(type="decimal", operator="between", formula1="0", formula2="100",
                              showErrorMessage=True, error="Nhập số giờ, ví dụ 1.5")
    dv_date = DataValidation(type="date", operator="greaterThan", formula1="44927",
                             showErrorMessage=True, error="Nhập ngày, ví dụ 12/12/2026")
    for dv, col in [(dv_status, "F"), (dv_date, "G"), (dv_score, "H"),
                    (dv_scale, "I"), (dv_scale, "J"), (dv_hours, "K")]:
        if dv not in ws.data_validations.dataValidation:
            ws.add_data_validation(dv)
        dv.add(f"{col}{FIRST_ROW}:{col}{last}")

    set_widths(ws, {"A": 9, "B": 26, "C": 34, "D": 32, "E": 9, "F": 14, "G": 12,
                    "H": 10, "I": 9, "J": 9, "K": 9, "L": 44, "M": 60, "N": 48, "O": 6})
    ws.column_dimensions["O"].hidden = True
    ws.freeze_panes = f"D{FIRST_ROW}"
    ws.auto_filter.ref = f"A{HEADER_ROW}:N{last}"
    return last


# --- Sheet: Đánh giá course --------------------------------------------
def build_review(ws, cur: dict, last_lesson: int) -> int:
    title(ws, "Đánh giá sau mỗi course",
          "Vàng = bạn điền · Xanh = AI điền khi bạn chạy /danh-gia-course <số> trong Claude Code.")
    headers = ["Course", "Tên course", "Tiến độ", "Điểm lab TB", "Độ khó TB",
               "Tự tin TB", "Ngày đánh giá", "Tự nhận xét của bạn",
               "Tóm tắt đánh giá của AI", "Việc nên làm tiếp", "Đã áp dụng? ▼",
               "File đánh giá chi tiết"]
    style_header(ws, HEADER_ROW, headers)
    L = f"'{SHEET_LESSONS}'!"
    lr = f"{FIRST_ROW}:"  # unused helper for readability
    del lr
    rng = lambda col: f"{L}${col}${FIRST_ROW}:${col}${last_lesson}"  # noqa: E731

    row = FIRST_ROW
    for course in cur["courses"]:
        key = f'"{course["ma"]}-*"'
        ws[f"A{row}"] = course["so"]
        ws[f"B{row}"] = course["ten"]
        ws[f"C{row}"] = (f'=IFERROR(COUNTIFS({rng("A")},{key},{rng("F")},"{STATUS_DONE}")'
                         f'/COUNTIF({rng("A")},{key}),0)')
        for col, src in (("D", "H"), ("E", "I"), ("F", "J")):
            ws[f"{col}{row}"] = f'=IFERROR(AVERAGEIFS({rng(src)},{rng("A")},{key}),"–")'
        ws[f"K{row}"] = APPLIED[0]
        ws[f"L{row}"] = f"danh-gia-ai/course-{course['so']:02d}.md"
        for col in "ABCDEFGHIJKL":
            c = ws[f"{col}{row}"]
            c.font, c.border, c.alignment = F_BODY, BORDER, WRAP
        for col in "ACDEFGK":
            ws[f"{col}{row}"].alignment = CENTER
        ws[f"A{row}"].font = F_BOLD
        ws[f"C{row}"].number_format = "0%"
        ws[f"D{row}"].number_format = "0"
        ws[f"E{row}"].number_format = "0.0"
        ws[f"F{row}"].number_format = "0.0"
        ws[f"G{row}"].number_format = "dd/mm/yyyy"
        for col in "HK":
            ws[f"{col}{row}"].fill = FILL_INPUT
        for col in "GIJL":
            ws[f"{col}{row}"].fill = FILL_AI
        ws.row_dimensions[row].height = 90
        row += 1
    last = row - 1

    dv = DataValidation(type="list", formula1='"' + ",".join(APPLIED) + '"', allow_blank=True)
    ws.add_data_validation(dv)
    dv.add(f"K{FIRST_ROW}:K{last}")
    set_widths(ws, {"A": 8, "B": 30, "C": 9, "D": 10, "E": 9, "F": 9, "G": 12,
                    "H": 36, "I": 52, "J": 44, "K": 14, "L": 26})
    ws.freeze_panes = f"C{FIRST_ROW}"
    return last


# --- Sheet: Tổng quan ---------------------------------------------------
def build_dashboard(ws, cur: dict, last_lesson: int) -> None:
    title(ws, "Tiến độ học Linux cho Cybersecurity",
          "Trang này tự tính từ sheet Bài học, bạn không cần sửa gì ở đây.")
    L = f"'{SHEET_LESSONS}'!"
    R = f"'{SHEET_REVIEW}'!"
    rng = lambda col: f"{L}${col}${FIRST_ROW}:${col}${last_lesson}"  # noqa: E731

    kpis = [
        ("A", "TỔNG SỐ BÀI", f"=ROWS({rng('A')})", "0"),
        ("C", "ĐÃ XONG", f'=COUNTIF({rng("F")},"{STATUS_DONE}")', "0"),
        ("E", "ĐANG HỌC", f'=COUNTIF({rng("F")},"{STATUS_DOING}")', "0"),
        ("G", "HOÀN THÀNH", "=IFERROR(C5/A5,0)", "0%"),
        ("I", "GIỜ ĐÃ HỌC", f"=SUM({rng('K')})", "0.0"),
        ("K", "ĐIỂM LAB TB", f'=IFERROR(AVERAGE({rng("H")}),"–")', "0"),
    ]
    for col, label, formula, fmt in kpis:
        nxt = get_column_letter(ws[f"{col}4"].column + 1)
        ws.merge_cells(f"{col}4:{nxt}4")
        ws.merge_cells(f"{col}5:{nxt}5")
        ws[f"{col}4"] = label
        ws[f"{col}4"].font, ws[f"{col}4"].alignment = F_KPI_LABEL, CENTER
        ws[f"{col}5"] = formula
        ws[f"{col}5"].font, ws[f"{col}5"].alignment = F_KPI, CENTER
        ws[f"{col}5"].number_format = fmt
        for r in (4, 5):
            for c in (col, nxt):
                ws[f"{c}{r}"].fill = FILL_KPI
    ws.row_dimensions[5].height = 38

    ws["A7"] = "Tiến độ chung"
    ws["A7"].font = F_BOLD
    ws["C7"] = '=REPT("█",ROUND(G5*30,0))&REPT("░",30-ROUND(G5*30,0))'
    ws["C7"].font = F_BAR
    ws["A8"] = "Bài tiếp theo"
    ws["A8"].font = F_BOLD
    ws["C8"] = (f'=IF(COUNT({rng("O")})=0,"🎉 Đã hoàn thành toàn bộ giáo trình!",'
                f'INDEX({L}$A:$A,MIN({rng("O")}))&" · "&INDEX({L}$C:$C,MIN({rng("O")})))')
    ws["C8"].font = Font(name=FONT, size=11, bold=True, color=KALI_BLUE)

    head_row = 10
    headers = ["Course", "Tên course", "Số bài", "Đã xong", "Tiến độ", "",
               "Điểm lab TB", "Độ khó TB", "Tự tin TB", "Giờ học", "Đánh giá AI", ""]
    style_header(ws, head_row, headers)
    ws.merge_cells(start_row=head_row, start_column=5, end_row=head_row, end_column=6)
    ws.merge_cells(start_row=head_row, start_column=11, end_row=head_row, end_column=12)

    row = head_row + 1
    for i, course in enumerate(cur["courses"]):
        key = f'"{course["ma"]}-*"'
        rr = FIRST_ROW + i
        ws[f"A{row}"] = f"C{course['so']}"
        ws[f"B{row}"] = course["ten"]
        ws[f"C{row}"] = f"=COUNTIF({rng('A')},{key})"
        ws[f"D{row}"] = f'=COUNTIFS({rng("A")},{key},{rng("F")},"{STATUS_DONE}")'
        ws[f"E{row}"] = (f'=REPT("█",ROUND(IFERROR(D{row}/C{row},0)*12,0))'
                         f'&REPT("░",12-ROUND(IFERROR(D{row}/C{row},0)*12,0))')
        ws[f"F{row}"] = f"=IFERROR(D{row}/C{row},0)"
        ws[f"G{row}"] = f"={R}D{rr}"
        ws[f"H{row}"] = f"={R}E{rr}"
        ws[f"I{row}"] = f"={R}F{rr}"
        ws[f"J{row}"] = f"=SUMIF({rng('A')},{key},{rng('K')})"
        ws[f"K{row}"] = (f'=IF({R}I{rr}<>"","✔ Đã đánh giá",'
                         f'IF(D{row}=C{row},"⏳ Gõ /danh-gia-course {course["so"]}","–"))')
        ws.merge_cells(f"K{row}:L{row}")
        for col in "ABCDEFGHIJK":
            c = ws[f"{col}{row}"]
            c.font, c.border, c.alignment = F_BODY, BORDER, CENTER
        ws[f"B{row}"].alignment = Alignment(vertical="center", wrap_text=True)
        ws[f"A{row}"].font = F_BOLD
        ws[f"E{row}"].font = F_BAR
        ws[f"F{row}"].number_format = "0%"
        ws[f"G{row}"].number_format = "0"
        ws[f"H{row}"].number_format = "0.0"
        ws[f"I{row}"].number_format = "0.0"
        ws[f"J{row}"].number_format = "0.0"
        ws.row_dimensions[row].height = 22
        row += 1

    set_widths(ws, {"A": 9, "B": 34, "C": 9, "D": 9, "E": 16, "F": 7, "G": 11,
                    "H": 10, "I": 10, "J": 9, "K": 14, "L": 14})
    ws.sheet_view.showGridLines = False


# --- Sheet: Nhật ký học -------------------------------------------------
def build_log(ws, last_lesson: int) -> None:
    title(ws, "Nhật ký học",
          "Mỗi buổi học ghi một dòng. Không bắt buộc, nhưng giúp AI hiểu bạn vướng ở đâu.")
    headers = ["Ngày", "Mã bài ▼", "Thời lượng (phút)", "Đã làm gì",
               "Vướng ở đâu", "Đã gỡ thế nào", "Cảm nhận (1–5)"]
    style_header(ws, HEADER_ROW, headers)
    example = ["", "c1-b1", 45, "Làm lab c1-b1, đạt 6/7",
               "Không biết which báo alias trên zsh",
               "Đọc gợi ý 2, dùng which -p", 4]
    for i, v in enumerate(example, start=1):
        c = ws.cell(row=FIRST_ROW, column=i, value=v)
        c.font = F_EXAMPLE
    ws.cell(row=FIRST_ROW, column=1, value="VÍ DỤ: xoá dòng này")
    for r in range(FIRST_ROW, FIRST_ROW + LOG_ROWS):
        for col in range(1, 8):
            c = ws.cell(row=r, column=col)
            c.fill, c.border, c.alignment = FILL_INPUT, BORDER, WRAP
            if r > FIRST_ROW:
                c.font = F_BODY
        ws.cell(row=r, column=1).number_format = "dd/mm/yyyy"
    end = FIRST_ROW + LOG_ROWS - 1
    dv_code = DataValidation(type="list",
                             formula1=f"='{SHEET_LESSONS}'!$A${FIRST_ROW}:$A${last_lesson}",
                             allow_blank=True)
    dv_feel = DataValidation(type="whole", operator="between", formula1="1", formula2="5",
                             allow_blank=True)
    ws.add_data_validation(dv_code)
    ws.add_data_validation(dv_feel)
    dv_code.add(f"B{FIRST_ROW}:B{end}")
    dv_feel.add(f"G{FIRST_ROW}:G{end}")
    set_widths(ws, {"A": 20, "B": 10, "C": 11, "D": 36, "E": 40, "F": 36, "G": 11})
    ws.freeze_panes = f"A{FIRST_ROW}"


# --- Sheet: Hướng dẫn ---------------------------------------------------
GUIDE_LINES = [
    ("Cách dùng file này", "h"),
    ("1. Đọc bài ở thư mục course-xx (file bai-hoc.md).", ""),
    ("2. Làm lab trên Kali (thư mục KALI-LAB): bash lab.sh setup → làm → bash lab.sh check.", ""),
    ("3. Mở sheet Bài học, chọn ✅ Xong và điền: điểm lab, độ khó, mức tự tin, giờ thực tế, chỗ vướng.", ""),
    ("4. (Tuỳ chọn) Mỗi buổi học ghi một dòng vào sheet Nhật ký học.", ""),
    ("5. Học hết các bài của course: làm bài 🧪 Kiểm tra tổng hợp (mã cN-kt, dòng cuối mỗi course). Đạt từ 80% là qua.", ""),
    ("   Muốn thử sức thêm: làm bài 🎭 Tình huống (mã cN-th), đề chỉ kể triệu chứng, tự tìm nguyên nhân.", ""),
    ("6. Qua bài kiểm tra: mở Claude Code tại thư mục D:\\learn linux, gõ  /danh-gia-course <số course>.", ""),
    ("   AI sẽ đọc dữ liệu, viết đánh giá vào danh-gia-ai/course-xx.md, ghi tóm tắt vào sheet Đánh giá course,", ""),
    ("   rồi đề xuất chỉnh bài học của course tiếp theo cho hợp với bạn.", ""),
    ("", ""),
    ("Màu ô", "h"),
    ("Ô nền vàng nhạt", "input"),
    ("Ô nền xanh nhạt", "ai"),
    ("Dòng xanh lá / vàng", "status"),
    ("", ""),
    ("Thang điểm", "h"),
    ("Độ khó: 1 = rất dễ · 3 = vừa sức · 5 = rất khó, phải xem đáp án.", ""),
    ("Tự tin: 1 = chưa tự làm lại được · 3 = làm lại được nếu xem ghi chú · 5 = tự làm lại và giải thích được.", ""),
    ("Điểm lab: lấy % ở dòng cuối khi chạy bash lab.sh check.", ""),
    ("", ""),
    ("Nhờ AI cập nhật giúp", "h"),
    ("Trong Claude Code bạn có thể nói: \"đánh dấu c1-b2 xong, điểm 100, độ khó 2, tự tin 4, vướng ở find -perm\".", ""),
    ("AI sẽ chạy: python 00-QUAN-LY-TIEN-DO/cong-cu/tien_do.py cap-nhat ... (nhớ đóng Excel trước).", ""),
]


def build_guide(ws) -> None:
    title(ws, "Hướng dẫn", "Đọc một lần là đủ.")
    r = 4
    for text, kind in GUIDE_LINES:
        c = ws.cell(row=r, column=1, value=text)
        c.font = F_BODY
        if kind == "h":
            c.font = Font(name=FONT, size=12, bold=True, color=KALI_BLUE)
        elif kind == "input":
            c.fill = FILL_INPUT
            ws.cell(row=r, column=2, value="Bạn điền").font = F_BODY
        elif kind == "ai":
            c.fill = FILL_AI
            ws.cell(row=r, column=2, value="AI điền khi đánh giá course").font = F_BODY
        elif kind == "status":
            c.fill = FILL_DONE
            ws.cell(row=r, column=2,
                    value="Tự tô khi bài ✅ Xong (xanh) hoặc 🟡 Đang học (vàng)").font = F_BODY
        r += 1
    set_widths(ws, {"A": 34, "B": 60})
    ws.sheet_view.showGridLines = False


def build(output: Path) -> None:
    cur = load_curriculum()
    wb = Workbook()
    ws_dash = wb.active
    ws_dash.title = SHEET_DASH
    ws_lessons = wb.create_sheet(SHEET_LESSONS)
    ws_review = wb.create_sheet(SHEET_REVIEW)
    ws_log = wb.create_sheet(SHEET_LOG)
    ws_guide = wb.create_sheet(SHEET_GUIDE)

    last = build_lessons(ws_lessons, cur)
    build_review(ws_review, cur, last)
    build_dashboard(ws_dash, cur, last)
    build_log(ws_log, last)
    build_guide(ws_guide)

    ws_dash.sheet_properties.tabColor = KALI_BLUE
    ws_lessons.sheet_properties.tabColor = "22C55E"
    ws_review.sheet_properties.tabColor = "0EA5E9"
    wb.calculation.fullCalcOnLoad = True
    wb.save(output)


def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--ghi-de", action="store_true", help="Tạo lại từ đầu (mất dữ liệu cũ)")
    ap.add_argument("--output", type=Path, default=OUTPUT)
    args = ap.parse_args()
    if args.output.exists() and not args.ghi_de:
        print(f"File đã có: {args.output}\nDùng --ghi-de nếu thật sự muốn tạo lại (mất dữ liệu).")
        return 1
    try:
        build(args.output)
    except PermissionError:
        print("Không ghi được file. Hãy đóng file Excel rồi chạy lại.")
        return 1
    print(f"Đã tạo: {args.output}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
