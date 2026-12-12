#!/usr/bin/env bash
# Lab c4-b1 — Tiến trình và tín hiệu
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c4-b1"
LAB_TITLE="Tiến trình và tín hiệu"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

SRV="$LAB_DIR/.srv"
STATE="$SRV/.state"
REPORT_LOG="$LAB_DIR/reports/report.log"

_write_programs() {
  # Công cụ báo cáo "bị treo": ghi log mãi không xong, biết dừng gọn khi nhận SIGTERM/SIGINT.
  cat > "$SRV/report-tool.py" <<'EOF'
#!/usr/bin/env python3
"""Cong cu bao cao gia lap cho lab c4-b1: bi treo va ghi log lien tuc."""
import argparse
import signal
import sys
import time

parser = argparse.ArgumentParser()
parser.add_argument("--interval", type=float, default=2)
parser.add_argument("--out", required=True)
args = parser.parse_args()


def stop(signum, _frame):
    with open(args.out, "a") as f:
        f.write("STOPPED-CLEANLY signal=%d\n" % signum)
    sys.exit(0)


signal.signal(signal.SIGTERM, stop)
signal.signal(signal.SIGINT, stop)

batch = 0
while True:
    batch += 1
    with open(args.out, "a") as f:
        f.write("[report-tool] dang xu ly lo %d... van chua xong\n" % batch)
    time.sleep(args.interval)
EOF

  # Tiến trình cha: chuyển vào workspace rồi chạy công cụ và chờ nó.
  cat > "$SRV/report-launcher.sh" <<'EOF'
#!/usr/bin/env bash
# report-launcher.sh: khoi chay cong cu bao cao (lab c4-b1)
DIR="$(cd "$(dirname "$0")" && pwd)"
LAB="$(dirname "$DIR")"
cd "$LAB/workspace" || exit 1
python3 "$DIR/report-tool.py" --interval 2 --out "$LAB/reports/report.log" &
echo "$!" > "$DIR/.state/tool_pid"
wait
EOF
}

do_setup() {
  need_cmd python3 pgrep || exit 1
  mkdir -p "$STATE" "$LAB_DIR/workspace" "$LAB_DIR/reports"
  _write_programs

  start_bg bash "$SRV/report-launcher.sh"
  tail -n 1 "$PID_FILE" > "$STATE/launcher_pid"

  start_bg bash -c 'exec -a report-viewer sleep 99999'
  tail -n 1 "$PID_FILE" > "$STATE/viewer_pid"

  # Chờ công cụ thật sự chạy (đã exec sang python3) rồi ghi lại thông tin để chấm.
  local tool_pid="" tries=50
  while ((tries-- > 0)); do
    tool_pid="$(cat "$STATE/tool_pid" 2>/dev/null)"
    if [[ -n "$tool_pid" ]] && tr '\0' ' ' < "/proc/$tool_pid/cmdline" 2>/dev/null | grep -q 'report-tool.py'; then
      break
    fi
    tool_pid=""
    sleep 0.1
  done
  if [[ -z "$tool_pid" ]]; then
    err "Không khởi động được công cụ giả lập. Thử: bash lab.sh reset rồi setup lại."
    exit 1
  fi
  tr '\0' ' ' < "/proc/$tool_pid/cmdline" > "$STATE/cmdline"
  readlink "/proc/$tool_pid/cwd" > "$STATE/cwd"

  info "Một công cụ báo cáo đang chạy nền và ghi log liên tục vào: $REPORT_LOG"
}

# --- Hàm hỗ trợ chấm ---------------------------------------------------
_st() { cat "$STATE/$1" 2>/dev/null; }

_collapse() { tr -s ' \t' ' ' | sed -e 's/^ //' -e 's/ $//'; }

_ans_cmdline() {
  local got exp
  got="$(ans q5.txt | head -n 1 | _collapse)"
  exp="$(_st cmdline | _collapse)"
  [[ -n "$got" && "$got" == "$exp" ]]
}

# _ans_path FILE đường_dẫn_1 [đường_dẫn_2] — khớp một trong các đường dẫn (bỏ qua "/" cuối).
_ans_path() {
  local f="$1" got p
  shift
  got="$(ans "$f" | head -n 1)"
  got="${got%/}"
  [[ -n "$got" ]] || return 1
  for p in "$@"; do
    [[ -n "$p" && "$got" == "${p%/}" ]] && return 0
  done
  return 1
}

_tool_stopped() {
  local pid
  pid="$(_st tool_pid)"
  [[ -n "$pid" ]] && ! kill -0 "$pid" 2>/dev/null
}

do_check() {
  check "Q1: PID của report-tool.py" \
    "pgrep -f report-tool.py (nhớ -f vì tên script nằm trong tham số)" \
    ans_num q1.txt "$(_st tool_pid)"

  check "Q2: PPID (tiến trình cha) của report-tool.py" \
    "ps -o ppid= -p <PID> hoặc xem cột PPID trong ps -ef" \
    ans_num q2.txt "$(_st launcher_pid)"

  check "Q3: Tên script mà tiến trình cha đang chạy" \
    "ps -o args= -p <PPID>; chỉ cần tên file .sh" \
    ans_has q3.txt '(^|/)report-launcher\.sh$'

  check "Q4: Thư mục làm việc (cwd) của report-tool.py" \
    "ls -l /proc/<PID>/cwd hoặc pwdx <PID>" \
    _ans_path q4.txt "$(_st cwd)" "$LAB_DIR/workspace"

  check "Q5: Dòng lệnh đầy đủ của report-tool.py" \
    "tr '\\0' ' ' < /proc/<PID>/cmdline, hoặc ps -ww -o args= -p <PID>" \
    _ans_cmdline

  check "Q6: PID của tiến trình hiển thị tên 'report-viewer'" \
    "pgrep report-viewer không ra? Tên thật khác tên hiển thị; thử pgrep -f" \
    ans_num q6.txt "$(_st viewer_pid)"

  check "Q7: Chương trình THẬT mà 'report-viewer' đang chạy" \
    "ls -l /proc/<PID>/exe chỉ tới file thật; ghi tên file" \
    ans_has q7.txt '^(/usr)?(/bin/)?sleep$'

  check "Q8: Số hiệu của tín hiệu SIGTERM" \
    "kill -l, hoặc xem bảng tín hiệu trong bài học" \
    ans_num q8.txt 15

  check "Nhiệm vụ 7: report-tool.py đã dừng" \
    "kill <PID> (mặc định gửi SIGTERM); kiểm tra lại bằng pgrep -f report-tool.py" \
    _tool_stopped

  check "Nhiệm vụ 7: report-tool.py dừng GỌN bằng SIGTERM (không phải -9)" \
    "Dòng cuối report.log phải là STOPPED-CLEANLY signal=15. Lỡ dùng -9 thì setup lại và làm lại" \
    file_has "$REPORT_LOG" 'STOPPED-CLEANLY signal=15'
}

do_reset_extra() {
  local pid
  pid="$(_st tool_pid)"
  [[ -n "$pid" ]] && kill "$pid" 2>/dev/null
  if command -v pkill >/dev/null 2>&1; then
    pkill -f "$SRV/report-tool.py" 2>/dev/null
  fi
  return 0
}

lab_main "$@"
