#!/usr/bin/env bash
# Lab c4-b2 — systemd và dịch vụ
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c4-b2"
LAB_TITLE="systemd và dịch vụ"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

UNIT="lab-c4b2.service"
UNIT_PATH="/etc/systemd/system/$UNIT"
WANTS_LINK="/etc/systemd/system/multi-user.target.wants/$UNIT"
PORT=18420
FLAG="FLAG{systemd_service_is_running}"

do_setup() {
  need_cmd systemctl journalctl python3 curl || exit 1
  if [[ ! -d /run/systemd/system ]]; then
    err "Máy này không chạy systemd (có thể là container/WSL). Hãy làm lab trên Kali cài đặt đầy đủ."
    exit 1
  fi
  if (exec 3<>"/dev/tcp/127.0.0.1/$PORT") 2>/dev/null; then
    warn "Cổng $PORT đang bị chiếm. Có thể lab cũ chưa reset: bash lab.sh reset"
  fi

  mkdir -p "$LAB_DIR/www"
  printf '<h1>Lab c4-b2</h1>\n<p>%s</p>\n' "$FLAG" > "$LAB_DIR/www/index.html"

  local py
  py="$(command -v python3)"
  cat > "$LAB_DIR/$UNIT" <<EOF
[Unit]
Description=Lab c4-b2 - web server noi bo de luyen systemd
After=network.target

[Service]
Type=simple
User=$(id -un)
WorkingDirectory=$LAB_DIR/www
ExecStart=$py -m http.server $PORT --bind 127.0.0.1 --directory "$LAB_DIR/www"
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF
  info "Unit file mẫu đã tạo: $LAB_DIR/$UNIT"
}

# --- Hàm hỗ trợ chấm ---------------------------------------------------
_unit_installed() { [[ -f "$UNIT_PATH" ]]; }

_unit_active() { systemctl is-active --quiet "$UNIT"; }

_unit_disabled() { [[ "$(systemctl is-enabled "$UNIT" 2>/dev/null)" == "disabled" ]]; }

_main_pid() { systemctl show -p MainPID --value "$UNIT" 2>/dev/null; }

_ans_main_pid() {
  local pid
  pid="$(_main_pid)"
  [[ -n "$pid" && "$pid" != "0" ]] && ans_num q2.txt "$pid"
}

_log_has_request() {
  journalctl -u "$UNIT" --no-pager -q 2>/dev/null | grep -q 'GET /kiem-tra-log'
}

_ans_log_code() { _log_has_request && ans_num q4.txt 404; }

_ssh_enabled_state() { systemctl is-enabled ssh 2>/dev/null | head -n 1; }

do_check() {
  check "Unit file đã được cài vào /etc/systemd/system/" \
    "sudo cp ~/lab/c4-b2/$UNIT /etc/systemd/system/ rồi sudo systemctl daemon-reload" \
    _unit_installed

  check "Q1: Lệnh bắt systemd đọc lại unit file" \
    "Lệnh này phải chạy mỗi khi thêm/sửa unit file (xem mục 5 bài học)" \
    ans_has q1.txt 'daemon-reload'

  check "Dịch vụ lab-c4b2 đang chạy (active)" \
    "sudo systemctl start lab-c4b2; nếu lỗi: systemctl status lab-c4b2 và journalctl -u lab-c4b2 -n 20" \
    _unit_active

  check "Q2: Main PID của dịch vụ" \
    "Đọc dòng 'Main PID' trong systemctl status lab-c4b2 (restart thì PID đổi, xem lại)" \
    _ans_main_pid

  check "Q3: Flag trên trang web của dịch vụ" \
    "curl http://127.0.0.1:$PORT/" \
    ans_eq q3.txt "$FLAG"

  check "Q4: Mã HTTP mà dịch vụ trả cho /kiem-tra-log (đọc từ journal)" \
    "curl http://127.0.0.1:$PORT/kiem-tra-log rồi journalctl -u lab-c4b2 -n 10" \
    _ans_log_code

  check "Q5: Đường dẫn symlink mà lệnh enable tạo ra" \
    "sudo systemctl enable lab-c4b2 in ra dòng 'Created symlink ...'; ghi đường dẫn bên trái mũi tên" \
    ans_has q5.txt 'multi-user\.target\.wants/lab-c4b2\.service'

  check "Dịch vụ đã được disable lại (không tự chạy khi boot)" \
    "sudo systemctl disable lab-c4b2 (không phải stop: dịch vụ vẫn phải đang chạy)" \
    _unit_disabled

  local ssh_state
  ssh_state="$(_ssh_enabled_state)"
  if [[ -n "$ssh_state" ]]; then
    check "Q6: Trạng thái tự chạy khi boot của dịch vụ ssh" \
      "systemctl is-enabled ssh, ghi đúng chữ nó in ra" \
      ans_eq_ci q6.txt "$ssh_state"
  else
    warn "Không đọc được trạng thái dịch vụ ssh (có thể chưa cài openssh-server), bỏ qua Q6."
  fi
}

do_reset_extra() {
  command -v systemctl >/dev/null 2>&1 || return 0
  local need=0
  [[ -e "$UNIT_PATH" || -L "$WANTS_LINK" ]] && need=1
  systemctl is-active --quiet "$UNIT" 2>/dev/null && need=1
  ((need)) || return 0
  need_sudo "dừng và gỡ dịch vụ $UNIT khỏi systemd"
  sudo systemctl disable --now "$UNIT" >/dev/null 2>&1
  sudo rm -f "$UNIT_PATH" "$WANTS_LINK"
  sudo systemctl daemon-reload
  sudo systemctl reset-failed "$UNIT" >/dev/null 2>&1
  info "Đã gỡ dịch vụ $UNIT khỏi hệ thống."
}

lab_main "$@"
