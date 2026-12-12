#!/usr/bin/env bash
# Lab c6-b2 — Vòng lặp, hàm và tự động hoá recon
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c6-b2"
LAB_TITLE="Vòng lặp, hàm và tự động hoá recon"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

SCRIPT="$LAB_DIR/kiem-tra-cong.sh"
OPEN_PORTS=(18620 18623)
LISTENER="$LAB_DIR/.srv/listen.py"

_write_listener() {
  mkdir -p "$LAB_DIR/.srv"
  cat > "$LISTENER" <<'PY'
# Dịch vụ giả lập cho lab c6-b2: lắng nghe trên 127.0.0.1 tại các cổng được truyền vào.
import socket
import sys
import threading
import time


def serve(sock):
    while True:
        try:
            conn, _ = sock.accept()
            conn.sendall(b"lab-c6b2\n")
            conn.close()
        except OSError:
            pass


for port in map(int, sys.argv[1:]):
    try:
        s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        s.bind(("127.0.0.1", port))
        s.listen(16)
        threading.Thread(target=serve, args=(s,), daemon=True).start()
    except OSError as e:
        print(f"Không mở được cổng {port}: {e}", file=sys.stderr)

while True:
    time.sleep(3600)
PY
}

_start_listener() {
  start_bg python3 "$LISTENER" "${OPEN_PORTS[@]}"
  wait_port "${OPEN_PORTS[0]}" 5 ||
    warn "Dịch vụ giả lập chưa lên. Thử: bash lab.sh reset rồi bash lab.sh setup"
}

# Dịch vụ giả lập còn chạy không (máy có thể vừa khởi động lại)?
_listener_alive() {
  local pid
  [[ -f "$PID_FILE" ]] || return 1
  while read -r pid; do
    [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null && return 0
  done < "$PID_FILE"
  return 1
}

do_setup() {
  need_cmd python3 timeout || exit 1
  _write_listener
  _start_listener
  cat > "$LAB_DIR/ports.txt" <<'EOF'
# Danh sách cổng cần kiểm tra trên 127.0.0.1
# Dòng bắt đầu bằng # là chú thích, script phải bỏ qua

18620
18621

18622
# cổng của dịch vụ báo cáo nội bộ
18623
18624
EOF
  cat > "$LAB_DIR/README-LAB.txt" <<'EOF'
Lab c6-b2: viết ~/lab/c6-b2/kiem-tra-cong.sh đọc file danh sách cổng (đối số 1)
và in "CỔNG open" hoặc "CỔNG closed" cho từng cổng trên 127.0.0.1.
EOF
}

_is_open() {
  timeout 1 bash -c "exec 3<>/dev/tcp/127.0.0.1/$1" 2>/dev/null
}

# _expected FILE — kết quả đúng cho danh sách cổng trong FILE.
_expected() {
  local p
  grep -vE '^[[:space:]]*(#|$)' "$1" | tr -d ' \t\r' | while read -r p; do
    if _is_open "$p"; then echo "$p open"; else echo "$p closed"; fi
  done
}

# _run_script FILE — chạy script của học viên, chuẩn hoá output.
_run_script() {
  [[ -f "$SCRIPT" ]] || return 1
  (cd "$LAB_DIR" && timeout 30 bash "$SCRIPT" "$1" 2>/dev/null </dev/null) |
    awk '{ sub(/\r$/, ""); $1 = $1; if (NF) print tolower($0) }'
}

_shebang_exec() {
  [[ -x "$SCRIPT" ]] && head -n 1 "$SCRIPT" | grep -qE '^#!.*(bash|sh)'
}

_has_function() {
  [[ -f "$SCRIPT" ]] &&
    grep -qE '^[[:space:]]*(function[[:space:]]+)?[A-Za-z_][A-Za-z0-9_-]*[[:space:]]*\(\)' "$SCRIPT"
}

_format_ok() {
  local out
  out="$(_run_script "$LAB_DIR/ports.txt")"
  [[ -n "$out" ]] || return 1
  ! grep -vqE '^[0-9]+ (open|closed)$' <<<"$out"
}

_matches_list() {
  local got exp
  got="$(_run_script "$1" | sort)"
  exp="$(_expected "$1" | sort)"
  [[ -n "$got" && "$got" == "$exp" ]]
}

_result_file_ok() {
  local got exp
  [[ -f "$LAB_DIR/ket-qua.txt" ]] || return 1
  got="$(awk '{ sub(/\r$/, ""); $1 = $1; if (NF) print tolower($0) }' "$LAB_DIR/ket-qua.txt" | sort)"
  exp="$(_expected "$LAB_DIR/ports.txt" | sort)"
  [[ -n "$got" && "$got" == "$exp" ]]
}

do_check() {
  if ! _listener_alive; then
    warn "Dịch vụ giả lập đã tắt (có thể do khởi động lại máy). Đang bật lại..."
    [[ -f "$LISTENER" ]] || _write_listener
    rm -f "$PID_FILE"
    _start_listener
  fi

  local alt="$LAB_DIR/.check/ports-khac.txt" n_open
  mkdir -p "$LAB_DIR/.check"
  printf '18624\n# danh sách khác dùng để chấm\n\n18620\n18622\n' > "$alt"
  n_open="$(_expected "$LAB_DIR/ports.txt" | grep -c ' open$')"

  check "Q1: Số cổng đang mở trong ports.txt" \
    "Chạy script rồi đếm dòng kết thúc bằng ' open' (grep -c)" \
    ans_num q1.txt "$n_open"

  check "Script có shebang và quyền thực thi" \
    "Dòng 1: #!/usr/bin/env bash; rồi chmod +x ~/lab/c6-b2/kiem-tra-cong.sh" \
    _shebang_exec

  check "Script định nghĩa ít nhất một hàm" \
    "Ví dụ: kiem_tra() { local port=\"\$1\"; ... }" \
    _has_function

  check "Mỗi dòng output đúng định dạng 'CỔNG open|closed'" \
    "Bỏ qua dòng trống và dòng bắt đầu bằng #; mỗi cổng in đúng một dòng như '18620 open'" \
    _format_ok

  check "Kết quả đúng với ports.txt" \
    "So với kiểm tra tay: timeout 1 bash -c \"</dev/tcp/127.0.0.1/CỔNG\"" \
    _matches_list "$LAB_DIR/ports.txt"

  check "Kết quả đúng với một danh sách cổng khác (không ghi cứng)" \
    "Script phải đọc file từ đối số \$1, không ghi cứng ports.txt hay kết quả" \
    _matches_list "$alt"

  check "ket-qua.txt khớp với kết quả thật" \
    "./kiem-tra-cong.sh ports.txt | tee ket-qua.txt" \
    _result_file_ok
}

lab_main "$@"
