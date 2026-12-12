#!/usr/bin/env bash
# Lab c5-b1 — Cấu hình mạng và DNS
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c5-b1"
LAB_TITLE="Cấu hình mạng và DNS"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

HOSTS_RE='(^|[[:space:]])target\.lab([[:space:]]|$)'

do_setup() {
  need_cmd ip ping || warn "Thiếu công cụ mạng cơ bản (gói iproute2, iputils-ping)."
  need_cmd dig || warn "Chưa có dig: sudo apt install -y bind9-dnsutils (cần cho Nhiệm vụ 7)."
  cat > "$LAB_DIR/README-LAB.txt" <<'EOF'
Lab c5-b1: mỗi câu trả lời ghi vào một file trong answers/ (q1.txt ... q7.txt).
Nhiệm vụ 6 lưu output ping vào ~/lab/c5-b1/ping.txt
Nhiệm vụ 7 lưu output dig vào ~/lab/c5-b1/dig.txt
EOF
}

# --- Lấy giá trị thật của máy để so sánh ------------------------------
_default_iface() {
  ip route show default 2>/dev/null |
    awk '{ for (i = 1; i < NF; i++) if ($i == "dev") { print $(i + 1); exit } }'
}

_default_gw() {
  ip route show default 2>/dev/null |
    awk '{ for (i = 1; i < NF; i++) if ($i == "via") { print $(i + 1); exit } }'
}

_iface_ipv4s() {
  ip -4 -o addr show dev "$1" 2>/dev/null | awk '{ split($4, a, "/"); print a[1] }'
}

# _ans_in FILE "danh sách"  — dòng đầu của câu trả lời là một phần tử trong danh sách.
_ans_in() {
  local got
  got="$(ans "$1" | head -n 1)"
  [[ -n "$got" && -n "$2" ]] && grep -qxF -- "$got" <<<"$2"
}

_hosts_ok() {
  getent hosts target.lab 2>/dev/null | awk '{ print $1 }' | grep -qx '127\.0\.0\.1'
}

_ping_ok() {
  local f="$LAB_DIR/ping.txt"
  file_has "$f" '^PING target\.lab' && file_has "$f" ', 0% packet loss'
}

_dig_ok() {
  local ip f="$LAB_DIR/dig.txt"
  ip="$(ans q7.txt | head -n 1)"
  [[ "$ip" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || return 1
  [[ -f "$f" ]] || return 1
  grep -qiE '^kali\.org\.[[:space:]].*IN[[:space:]]+A[[:space:]]' "$f" || return 1
  grep -qE "IN[[:space:]]+A[[:space:]]+${ip//./\\.}([[:space:]]|\$)" "$f"
}

do_check() {
  local iface gw
  iface="$(_default_iface)"
  gw="$(_default_gw)"

  if [[ -n "$iface" ]]; then
    check "Q1: Interface của default route" \
      "ip route → dòng 'default ... dev <tên>'" \
      ans_eq q1.txt "$iface"

    check "Q2: Địa chỉ IPv4 của interface chính" \
      "ip -4 a show $iface → dòng inet, bỏ phần /số" \
      _ans_in q2.txt "$(_iface_ipv4s "$iface")"
  else
    warn "Máy không có default route (mất mạng?), bỏ qua Q1, Q2."
  fi

  if [[ -n "$gw" ]]; then
    check "Q3: Default gateway" \
      "ip route → địa chỉ đứng sau chữ 'via'" \
      ans_eq q3.txt "$gw"
  else
    warn "Không tìm thấy gateway, bỏ qua Q3."
  fi

  check "Q4: Địa chỉ IPv4 của loopback" \
    "ip -4 a show lo" \
    ans_eq q4.txt "127.0.0.1"

  local ns
  ns="$(awk '/^nameserver/ { print $2 }' /etc/resolv.conf 2>/dev/null)"
  if [[ -n "$ns" ]]; then
    check "Q5: Một nameserver trong /etc/resolv.conf" \
      "cat /etc/resolv.conf → dòng nameserver" \
      _ans_in q5.txt "$ns"
  else
    warn "/etc/resolv.conf không có dòng nameserver, bỏ qua Q5."
  fi

  check "Q6a: target.lab trỏ về 127.0.0.1 trong /etc/hosts" \
    "echo \"127.0.0.1 target.lab\" | sudo tee -a /etc/hosts  — rồi thử: getent hosts target.lab" \
    _hosts_ok

  check "Q6b: ping.txt có 2 gói tới target.lab, không mất gói" \
    "ping -c 2 target.lab > ~/lab/c5-b1/ping.txt" \
    _ping_ok

  if [[ ! -f "$LAB_DIR/dig.txt" ]] && ! getent hosts kali.org >/dev/null 2>&1; then
    warn "Không có Internet/DNS và chưa có dig.txt, bỏ qua Q7."
  else
    check "Q7: Một IPv4 của kali.org lấy từ dig.txt" \
      "dig kali.org A > ~/lab/c5-b1/dig.txt rồi lấy IP ở ANSWER SECTION" \
      _dig_ok
  fi
}

do_reset_extra() {
  if grep -qE "$HOSTS_RE" /etc/hosts 2>/dev/null; then
    need_sudo "xoá dòng target.lab khỏi /etc/hosts (sao lưu ở /etc/hosts.bak-c5-b1)"
    if sudo sed -i.bak-c5-b1 -E "/$HOSTS_RE/d" /etc/hosts; then
      ok "Đã xoá target.lab khỏi /etc/hosts."
    else
      warn "Không xoá được. Tự sửa bằng: sudo nano /etc/hosts"
    fi
  fi
}

lab_main "$@"
