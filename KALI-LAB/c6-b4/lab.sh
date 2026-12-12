#!/usr/bin/env bash
# Lab c6-b4 — Tường lửa với iptables
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c6-b4"
LAB_TITLE="Tường lửa với iptables"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

PORT=18640
TAG="lab-c6b4"
TRUSTED="127.0.0.2"
RULES_FILE="$LAB_DIR/rules.v4"

_have_iptables() {
  command -v iptables >/dev/null 2>&1 || [[ -x /usr/sbin/iptables ]]
}

_start_web() {
  start_bg python3 -m http.server "$PORT" --bind 127.0.0.1 --directory "$LAB_DIR/web"
}

_web_alive() {
  local pid
  [[ -f "$PID_FILE" ]] || return 1
  while read -r pid; do
    [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null && return 0
  done < "$PID_FILE"
  return 1
}

do_setup() {
  need_cmd python3 curl || exit 1
  _have_iptables || warn "Chưa có iptables. Cài bằng: sudo apt install -y iptables"
  mkdir -p "$LAB_DIR/web"
  printf 'Dịch vụ báo cáo nội bộ (lab c6-b4). Đọc được dòng này nghĩa là cổng %s đang cho bạn vào.\n' \
    "$PORT" > "$LAB_DIR/web/index.html"
  _start_web
  wait_port "$PORT" 5 ||
    warn "Web server chưa lên. Thử: bash lab.sh reset rồi bash lab.sh setup"
  cat > "$LAB_DIR/README-LAB.txt" <<'EOF'
Lab c6-b4: dịch vụ chạy ở 127.0.0.1:18640.
Mọi rule iptables bạn thêm phải có: -m comment --comment lab-c6b4
Câu trả lời dạng chữ ghi vào answers/ (q1.txt, q2.txt); bộ rule lưu vào rules.v4.
EOF
}

# Gỡ mọi rule mang nhãn của lab trong INPUT và OUTPUT.
do_reset_extra() {
  _have_iptables || return 0
  need_sudo "gỡ các rule iptables có nhãn $TAG mà lab đã thêm"
  local chain n i
  for chain in INPUT OUTPUT; do
    i=0
    while ((i++ < 50)); do
      n="$(sudo iptables -L "$chain" -n --line-numbers 2>/dev/null |
        awk -v t="$TAG" 'index($0, t) { print $1; exit }')"
      [[ -n "$n" ]] || break
      sudo iptables -D "$chain" "$n" || break
    done
  done
}

# In các dòng rule của INPUT (bỏ dòng -P policy), theo đúng thứ tự.
_rules() {
  sudo iptables -S INPUT 2>/dev/null | grep -v '^-P '
}

# _rule_index KIỂU — số thứ tự (1, 2, ...) của rule lab theo kiểu: drop | accept
_rule_index() {
  _rules | awk -v p="--dport $PORT" -v t="$TAG" -v ip="-s $TRUSTED" -v kind="$1" '
    { n++ }
    index($0, p) && index($0, t) {
      if (kind == "drop" && / -j DROP/ && !index($0, ip)) { print n; exit }
      if (kind == "accept" && / -j ACCEPT/ && index($0, ip)) { print n; exit }
    }'
}

_has_drop()   { [[ -n "$(_rule_index drop)" ]]; }
_has_accept() { [[ -n "$(_rule_index accept)" ]]; }

_order_ok() {
  local a d
  a="$(_rule_index accept)"
  d="$(_rule_index drop)"
  [[ -n "$a" && -n "$d" ]] && ((a < d))
}

_plain_connect() {
  curl -s -o /dev/null --max-time 3 "http://127.0.0.1:$PORT/"
}

_trusted_connect() {
  curl -s -o /dev/null --max-time 3 --interface "$TRUSTED" "http://127.0.0.1:$PORT/"
}

# Kết nối thường bị chặn — chỉ tính khi đã có rule DROP (tránh "đạt" vì dịch vụ chết).
_plain_blocked() {
  _has_drop && ! _plain_connect
}

_policy() {
  sudo iptables -S INPUT 2>/dev/null | awk '$1 == "-P" && $2 == "INPUT" { print $3; exit }'
}

_rules_file_ok() {
  [[ -f "$RULES_FILE" ]] || return 1
  grep -q '^\*filter' "$RULES_FILE" &&
    grep -- "$TAG" "$RULES_FILE" | grep -- "--dport $PORT" | grep -q -- '-j DROP' &&
    grep -- "$TAG" "$RULES_FILE" | grep -- "$TRUSTED" | grep -q -- '-j ACCEPT'
}

do_check() {
  if ! _have_iptables; then
    err "Không tìm thấy iptables. Cài bằng: sudo apt install -y iptables"
  fi
  need_sudo "đọc bảng rule iptables (iptables -S / -L cần quyền root)"

  if ! _web_alive; then
    warn "Web server của lab đã tắt (có thể do khởi động lại máy). Đang bật lại..."
    rm -f "$PID_FILE"
    mkdir -p "$LAB_DIR/web"
    [[ -f "$LAB_DIR/web/index.html" ]] || echo "lab c6-b4" > "$LAB_DIR/web/index.html"
    _start_web
    sleep 1
  fi

  local pol drop_n
  pol="$(_policy)"
  drop_n="$(_rule_index drop)"

  check "Q1: Policy mặc định của chuỗi INPUT" \
    "sudo iptables -L INPUT -n, đọc chữ trong 'Chain INPUT (policy ...)'" \
    ans_eq_ci q1.txt "${pol:-khong-doc-duoc}"

  check "Có rule DROP cổng $PORT kèm nhãn $TAG" \
    "sudo iptables -A INPUT -p tcp --dport $PORT -m comment --comment $TAG -j DROP" \
    _has_drop

  check "Kết nối thường tới cổng $PORT bị chặn" \
    "Sau khi có rule DROP, curl --max-time 3 http://127.0.0.1:$PORT/ phải hết giờ" \
    _plain_blocked

  check "Có rule ACCEPT cho nguồn $TRUSTED tới cổng $PORT kèm nhãn $TAG" \
    "Dùng -s $TRUSTED -p tcp --dport $PORT -m comment --comment $TAG -j ACCEPT" \
    _has_accept

  check "Thứ tự đúng: rule ACCEPT nằm trên rule DROP" \
    "Rule được xét từ trên xuống. Chèn ACCEPT lên đầu bằng -I thay vì -A" \
    _order_ok

  check "Kết nối từ $TRUSTED vẫn vào được" \
    "Thử: curl --max-time 3 --interface $TRUSTED http://127.0.0.1:$PORT/" \
    _trusted_connect

  check "Q2: Số thứ tự của rule DROP trong chuỗi INPUT" \
    "sudo iptables -L INPUT -n --line-numbers, xem cột num của dòng DROP dpt:$PORT" \
    ans_num q2.txt "${drop_n:-khong-co}"

  check "rules.v4 chứa cả hai rule của lab (iptables-save)" \
    "sudo iptables-save > ~/lab/c6-b4/rules.v4 (chạy lại sau khi đã thêm đủ hai rule)" \
    _rules_file_ok
}

lab_main "$@"
