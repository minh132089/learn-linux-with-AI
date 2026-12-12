#!/usr/bin/env bash
# =====================================================================
#  lab-common.sh — Thư viện dùng chung cho mọi lab trong giáo trình.
#  Mỗi bài có một file lab.sh: đặt LAB_ID, LAB_TITLE, định nghĩa
#  do_setup / do_check (và tuỳ chọn do_reset_extra), rồi gọi lab_main.
#  Bạn KHÔNG cần sửa file này.
# =====================================================================

if [[ -z "${LAB_ID:-}" ]]; then
  echo "Lỗi: lab.sh phải đặt LAB_ID trước khi nạp lab-common.sh" >&2
  exit 1
fi

# --- Đường dẫn --------------------------------------------------------
LAB_ROOT="${LAB_ROOT:-$HOME/lab}"
KIT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LAB_DIR="$LAB_ROOT/$LAB_ID"
ANS_DIR="$LAB_DIR/answers"
PID_FILE="$LAB_DIR/.pids"
# Kết quả chấm điểm: nếu chạy ngay trong thư mục giáo trình (thư mục chia sẻ)
# thì ghi thẳng vào 00-QUAN-LY-TIEN-DO; còn lại ghi vào ~/lab/ket-qua-lab.csv.
if [[ -z "${RESULTS_CSV:-}" ]]; then
  if [[ -d "$KIT_ROOT/../00-QUAN-LY-TIEN-DO" ]]; then
    RESULTS_CSV="$KIT_ROOT/../00-QUAN-LY-TIEN-DO/ket-qua-lab.csv"
  else
    RESULTS_CSV="$LAB_ROOT/ket-qua-lab.csv"
  fi
fi

# --- Màu chữ (chỉ khi in ra terminal) ---------------------------------
if [[ -t 1 ]]; then
  C_OK=$'\e[32m'; C_ERR=$'\e[31m'; C_WARN=$'\e[33m'
  C_INFO=$'\e[36m'; C_B=$'\e[1m'; C_0=$'\e[0m'
else
  C_OK=""; C_ERR=""; C_WARN=""; C_INFO=""; C_B=""; C_0=""
fi

info() { printf '%s[i]%s %s\n' "$C_INFO" "$C_0" "$*"; }
ok()   { printf '%s[✓]%s %s\n' "$C_OK" "$C_0" "$*"; }
warn() { printf '%s[!]%s %s\n' "$C_WARN" "$C_0" "$*"; }
err()  { printf '%s[✗]%s %s\n' "$C_ERR" "$C_0" "$*" >&2; }

# --- Chấm điểm --------------------------------------------------------
_PASS=0
_TOTAL=0

# check "Mô tả" "Gợi ý khi sai" lệnh [đối số...]
#   Chạy lệnh; mã thoát 0 = đạt.
check() {
  local desc="$1" hint="$2"
  shift 2
  _TOTAL=$((_TOTAL + 1))
  if "$@" >/dev/null 2>&1; then
    _PASS=$((_PASS + 1))
    printf '  %s✓%s %s\n' "$C_OK" "$C_0" "$desc"
  else
    printf '  %s✗%s %s\n' "$C_ERR" "$C_0" "$desc"
    if [[ -n "$hint" ]]; then
      printf '      %s↳ Gợi ý:%s %s\n' "$C_WARN" "$C_0" "$hint"
    fi
  fi
}

# Chuẩn hoá văn bản: bỏ \r, bỏ khoảng trắng đầu/cuối dòng, bỏ dòng trống.
_norm() {
  awk '{ sub(/\r$/, ""); gsub(/^[ \t]+|[ \t]+$/, ""); if (length($0)) print }'
}

# ans FILE — in câu trả lời (đã chuẩn hoá) trong answers/FILE.
ans() {
  local f="$ANS_DIR/$1"
  [[ -f "$f" ]] || return 1
  _norm < "$f"
}

# ans_eq FILE "giá trị"      — khớp chính xác (sau chuẩn hoá).
ans_eq() {
  local got
  got="$(ans "$1")" || return 1
  [[ "$got" == "$(printf '%s\n' "$2" | _norm)" ]]
}

# ans_eq_ci FILE "giá trị"   — khớp, không phân biệt hoa/thường.
ans_eq_ci() {
  local got exp
  got="$(ans "$1" | tr '[:upper:]' '[:lower:]')"
  exp="$(printf '%s\n' "$2" | _norm | tr '[:upper:]' '[:lower:]')"
  [[ -n "$got" && "$got" == "$exp" ]]
}

# ans_has FILE "regex"       — câu trả lời có chứa mẫu (grep -iE).
ans_has() {
  [[ -f "$ANS_DIR/$1" ]] || return 1
  ans "$1" | grep -qiE -- "$2"
}

# ans_num FILE N             — số đầu tiên trong câu trả lời bằng N.
ans_num() {
  local got
  got="$(ans "$1" | grep -oE -- '-?[0-9]+' | head -n 1)"
  [[ -n "$got" && "$got" == "$2" ]]
}

# ans_set_eq FILE "dòng1\ndòng2" — cùng tập dòng, không quan tâm thứ tự.
ans_set_eq() {
  local got exp
  got="$(ans "$1" | sort -u)"
  exp="$(printf '%s\n' "$2" | _norm | sort -u)"
  [[ -n "$got" && "$got" == "$exp" ]]
}

# perm_is PATH 640           — quyền dạng số bằng giá trị cho trước.
perm_is() { [[ -e "$1" ]] && [[ "$(stat -c '%a' "$1")" == "$2" ]]; }

# file_has PATH "regex"      — file tồn tại và chứa mẫu (grep -E).
file_has() { [[ -f "$1" ]] && grep -qE -- "$2" "$1"; }

# not lệnh...                — đảo kết quả (đạt khi lệnh thất bại).
not() { ! "$@"; }

# --- Tiến trình nền cho lab (dịch vụ giả lập) -------------------------
# start_bg lệnh [đối số...]  — chạy nền, ghi PID để reset tự dọn.
start_bg() {
  nohup "$@" >/dev/null 2>&1 &
  echo "$!" >> "$PID_FILE"
}

stop_bg_all() {
  [[ -f "$PID_FILE" ]] || return 0
  local pid
  while read -r pid; do
    [[ -n "$pid" ]] && kill "$pid" 2>/dev/null
  done < "$PID_FILE"
  rm -f "$PID_FILE"
}

# wait_port PORT [giây]      — chờ dịch vụ 127.0.0.1:PORT sẵn sàng.
wait_port() {
  local port="$1" tries=$(( ${2:-5} * 10 ))
  while ((tries-- > 0)); do
    (exec 3<>"/dev/tcp/127.0.0.1/$port") 2>/dev/null && return 0
    sleep 0.1
  done
  return 1
}

# --- Kiểm tra môi trường ----------------------------------------------
# need_cmd lệnh1 lệnh2 ...   — báo thiếu công cụ (trả 1 nếu thiếu).
need_cmd() {
  local c missing=()
  for c in "$@"; do
    command -v "$c" >/dev/null 2>&1 || missing+=("$c")
  done
  if ((${#missing[@]} > 0)); then
    err "Thiếu công cụ: ${missing[*]}"
    err "Cài bằng: sudo apt update && sudo apt install -y <tên-gói>"
    return 1
  fi
}

# need_sudo "lý do"          — hỏi mật khẩu sudo một lần, kèm lý do.
need_sudo() {
  info "Bước này cần quyền sudo: $1"
  sudo -v || { err "Không lấy được quyền sudo."; exit 1; }
}

# --- Ghi kết quả ------------------------------------------------------
_log_result() {
  local line csv
  line="$(date '+%Y-%m-%d %H:%M'),$LAB_ID,$_PASS,$_TOTAL,$1"
  for csv in "$RESULTS_CSV" "$LAB_ROOT/ket-qua-lab.csv"; do
    if [[ ! -f "$csv" ]]; then
      printf 'thoi_gian,ma_bai,dat,tong,phan_tram\n' > "$csv" 2>/dev/null || continue
    fi
    if printf '%s\n' "$line" >> "$csv" 2>/dev/null; then
      info "Kết quả đã lưu vào: $csv"
      return 0
    fi
  done
  warn "Không ghi được file kết quả (không sao, bạn tự nhập điểm vào Excel)."
}

# LAB_PASS_PCT (tuỳ chọn, đặt trong lab.sh): ngưỡng % để qua. Bài kiểm tra
# tổng hợp cuối course đặt 80; lab thường để trống (cần 100%).
lab_summary() {
  local pct=0 need="${LAB_PASS_PCT:-100}"
  ((_TOTAL > 0)) && pct=$((_PASS * 100 / _TOTAL))
  echo
  if ((_TOTAL > 0 && _PASS == _TOTAL)); then
    ok "${C_B}Đạt ${_PASS}/${_TOTAL} (100%)${C_0} — tuyệt vời! Mở file Excel và đánh dấu ✅ Xong."
  elif ((_TOTAL > 0 && pct >= need)); then
    ok "${C_B}Đạt ${_PASS}/${_TOTAL} (${pct}%)${C_0} — qua bài kiểm tra (cần ${need}%)."
    info "Mục ✗ ghi mã bài nên ôn lại. Muốn 100% thì sửa rồi chạy lại: bash lab.sh check"
  else
    warn "Đạt ${_PASS}/${_TOTAL} (${pct}%). Sửa các mục ✗ rồi chạy lại: bash lab.sh check"
    ((need < 100)) && info "Cần ${need}% để qua. Ôn lại các bài có mã ghi ở mục ✗."
  fi
  _log_result "$pct"
}

# --- Điều phối --------------------------------------------------------
_do_reset() {
  if declare -F do_reset_extra >/dev/null; then
    do_reset_extra
  fi
  stop_bg_all
  # An toàn: chỉ xoá thư mục nằm trong LAB_ROOT.
  if [[ -n "$LAB_ID" && "$LAB_DIR" == "$LAB_ROOT/"* && -d "$LAB_DIR" ]]; then
    chmod -R u+rwX "$LAB_DIR" 2>/dev/null
    rm -rf -- "$LAB_DIR"
  fi
}

_usage() {
  cat <<EOF
${C_B}Lab $LAB_ID — $LAB_TITLE${C_0}

Cách dùng:
  bash lab.sh setup    Tạo môi trường lab tại $LAB_DIR
  bash lab.sh check    Chấm điểm bài làm
  bash lab.sh reset    Dọn sạch lab (xoá thư mục và tiến trình nền)
EOF
}

lab_main() {
  if [[ $EUID -eq 0 && -z "${LAB_ALLOW_ROOT:-}" ]]; then
    err "Đừng chạy lab bằng sudo/root. Chạy bằng user thường: bash lab.sh $*"
    err "Lab sẽ tự hỏi mật khẩu sudo ở bước nào thật sự cần."
    exit 1
  fi
  case "${1:-}" in
    setup)
      if [[ -d "$LAB_DIR" ]]; then
        warn "Lab đã có tại $LAB_DIR. Thiết lập lại sẽ XOÁ câu trả lời cũ."
        local reply=""
        read -r -p "Tiếp tục? [y/N] " reply || true
        [[ "$reply" =~ ^[yY]$ ]] || { info "Đã huỷ."; exit 0; }
        _do_reset
      fi
      mkdir -p "$ANS_DIR"
      printf '%s\n' "${C_B}== Thiết lập lab $LAB_ID: $LAB_TITLE ==${C_0}"
      do_setup
      ok "Lab sẵn sàng tại: $LAB_DIR"
      info "Ghi câu trả lời vào: $ANS_DIR"
      info "Làm xong chạy: bash lab.sh check"
      ;;
    check)
      if [[ ! -d "$LAB_DIR" ]]; then
        err "Chưa thiết lập lab. Chạy: bash lab.sh setup"
        exit 1
      fi
      printf '%s\n' "${C_B}== Chấm lab $LAB_ID: $LAB_TITLE ==${C_0}"
      do_check
      lab_summary
      ;;
    reset)
      _do_reset
      ok "Đã dọn sạch lab $LAB_ID."
      ;;
    *)
      _usage
      ;;
  esac
}
