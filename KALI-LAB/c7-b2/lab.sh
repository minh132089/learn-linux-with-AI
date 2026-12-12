#!/usr/bin/env bash
# Lab c7-b2 — Vá lỗi và quản lý lỗ hổng trên Linux
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c7-b2"
LAB_TITLE="Vá lỗi và quản lý lỗ hổng trên Linux"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

CSV="$LAB_DIR/scan-report.csv"
DOC="$LAB_DIR/doc"
REAL_CHANGELOG="/usr/share/doc/openssh-client/changelog.Debian.gz"

FP_ID="F02"                     # finding báo nhầm vì Debian đã backport bản vá
FP_FIX_VER="1:9.2p1-2+deb12u2"  # bản Debian chứa bản vá backport
TOP3="F05 F03 F04"              # bỏ F02; KEV trước, rồi EPSS giảm dần, rồi CVSS
MC_ANSWER="B"                   # firewall + tắt tính năng = mitigation

# _gz FILE — nén stdin vào FILE. -n: không ghi tên/thời gian, setup luôn ra cùng một file.
_gz() { gzip -9n > "$1"; }

_write_report() {
  cat > "$CSV" <<'EOF'
id,cve,cvss,kev,epss,package,installed,fixed
F01,CVE-2099-31001,9.8,no,0.03,libxml2,2.9.14+dfsg-1.3~deb12u1,2.9.14+dfsg-1.3~deb12u2
F02,CVE-2099-31002,8.1,yes,0.94,openssh-server,1:9.2p1-2+deb12u3,9.3p2
F03,CVE-2099-31003,7.8,yes,0.41,sudo,1.9.13p3-1+deb12u1,1.9.13p3-1+deb12u2
F04,CVE-2099-31004,7.5,no,0.88,openssl,3.0.15-1~deb12u1,3.0.17-1~deb12u2
F05,CVE-2099-31005,6.5,yes,0.67,nginx,1.22.1-9+deb12u1,1.22.1-9+deb12u2
F06,CVE-2099-31006,5.3,no,0.12,curl,7.88.1-10+deb12u8,7.88.1-10+deb12u12
F07,CVE-2099-31007,7.0,no,0.05,linux-image-amd64,6.1.123-1,6.1.129-1
F08,CVE-2099-31008,4.4,no,0.01,bash,5.2.15-2+b2,5.2.15-2+deb12u1
EOF
}

_write_changelogs() {
  mkdir -p "$DOC/openssh-server" "$DOC/sudo" "$DOC/openssl"

  _gz "$DOC/openssh-server/changelog.Debian.gz" <<'EOF'
openssh (1:9.2p1-2+deb12u3) bookworm; urgency=medium

  * Fix a regression in the previous upload that broke GSSAPI key exchange
    for some clients.

 -- Lab Maintainer <maint@example.org>  Tue, 18 Aug 2026 09:12:44 +0000

openssh (1:9.2p1-2+deb12u2) bookworm-security; urgency=high

  * Backport upstream patch to fix CVE-2099-31002: pre-authentication
    double free in sshd when handling crafted key exchange packets.
  * Backport upstream patch to fix CVE-2099-30871: ssh-agent could load
    untrusted PKCS#11 modules from a forwarded agent socket.

 -- Lab Maintainer <maint@example.org>  Thu, 02 Jul 2026 14:03:10 +0000

openssh (1:9.2p1-2+deb12u1) bookworm; urgency=medium

  * Fix CVE-2099-28110: ssh could skip host key verification when
    VerifyHostKeyDNS is enabled.

 -- Lab Maintainer <maint@example.org>  Wed, 11 Mar 2026 10:20:00 +0000

openssh (1:9.2p1-2) unstable; urgency=medium

  * Upload to unstable.

 -- Lab Maintainer <maint@example.org>  Wed, 08 Feb 2023 18:30:00 +0000
EOF

  _gz "$DOC/sudo/changelog.Debian.gz" <<'EOF'
sudo (1.9.13p3-1+deb12u1) bookworm; urgency=medium

  * Fix CVE-2099-27740: incorrect handling of the -h/--host option could
    apply rules meant for a different host.

 -- Lab Maintainer <maint@example.org>  Mon, 16 Feb 2026 08:45:00 +0000

sudo (1.9.13p3-1) unstable; urgency=medium

  * New upstream release.

 -- Lab Maintainer <maint@example.org>  Sat, 01 Jul 2023 12:00:00 +0000
EOF

  _gz "$DOC/openssl/changelog.Debian.gz" <<'EOF'
openssl (3.0.15-1~deb12u1) bookworm; urgency=medium

  * Import 3.0.15.
    - CVE-2099-29901 (Low): possible denial of service in X.509 name checks.
    - CVE-2099-29902 (Moderate): out-of-bounds read in SSL_select_next_proto.

 -- Lab Maintainer <maint@example.org>  Fri, 16 Jan 2026 11:00:00 +0000

openssl (3.0.14-1~deb12u2) bookworm; urgency=medium

  * Fix CVE-2099-28654: excessive time spent checking DSA keys.

 -- Lab Maintainer <maint@example.org>  Wed, 15 Oct 2025 09:30:00 +0000
EOF
}

_write_readme() {
  cat > "$LAB_DIR/README-LAB.txt" <<'EOF'
Lab c7-b2 — Kết quả quét lỗ hổng máy web01 (Debian 12 "bookworm")

scan-report.csv : mỗi dòng là một finding của scanner
  id        mã finding
  cve       mã lỗ hổng. HƯ CẤU (năm 2099) để không nhầm với lỗ hổng thật
  cvss      điểm CVSS 4.0, từ 0 đến 10
  kev       yes = có trong danh mục CISA KEV (đã bị khai thác thật)
  epss      xác suất bị khai thác trong 30 ngày tới, từ 0 đến 1
  package   gói bị báo
  installed phiên bản đang cài trên web01
  fixed     phiên bản mà scanner cho là đã có bản vá

doc/<gói>/changelog.Debian.gz : changelog chép từ /usr/share/doc của web01,
  dùng làm bằng chứng khi xác minh finding.

Câu trả lời ghi vào answers/q1.txt ... q8.txt
EOF
}

do_setup() {
  need_cmd gzip || exit 1
  _write_report
  _write_changelogs
  _write_readme
  command -v apt >/dev/null 2>&1 ||
    warn "Không thấy lệnh apt (không phải Kali/Debian?). Nhiệm vụ 5 sẽ không chấm được."
  [[ -r "$REAL_CHANGELOG" ]] ||
    warn "Không thấy $REAL_CHANGELOG. Nhiệm vụ 6 sẽ bị bỏ qua khi chấm."
  info "Scanner vừa gửi báo cáo cho web01. Hãy xác minh, xếp hạng rồi lập kế hoạch xử lý."
}

# --- Hàm hỗ trợ chấm ---------------------------------------------------
# _ids FILE — các mã finding (F01...) xuất hiện trong câu trả lời, theo thứ tự.
_ids() { ans "$1" | grep -oiE '\bF[0-9]{2}\b' | tr '[:lower:]' '[:upper:]'; }

_ans_fp() { [[ "$(_ids q1.txt | sort -u)" == "$FP_ID" ]]; }

# Chấp nhận có hoặc không có epoch "1:", kể cả khi dán nguyên dòng tiêu đề changelog.
_ans_fix_ver() {
  local got
  got="$(ans q2.txt | grep -oE '([0-9]+:)?[0-9][A-Za-z0-9.+~]*-[A-Za-z0-9.+~]+' \
    | sed 's/^[0-9]*://' | sort -u)"
  [[ -n "$got" && "$got" == "${FP_FIX_VER#*:}" ]]
}

_ans_top3() {
  [[ "$(_ids q3.txt | head -n 3 | tr '\n' ' ' | sed 's/ $//')" == "$TOP3" ]]
}

# _ans_letter FILE CHỮ — chấp nhận "B", "b", "B.", "(B)", "B) Mitigation".
_ans_letter() { ans "$1" | head -n 1 | grep -qiE "^\(?$2([^[:alpha:]]|$)"; }

_upgradable_count() {
  command -v apt >/dev/null 2>&1 || return 1
  local n
  n="$(LC_ALL=C apt list --upgradable 2>/dev/null | grep -c '^[^[:space:]]*/')"
  printf '%s\n' "${n:-0}"
}

_real_cve_count() {
  [[ -r "$REAL_CHANGELOG" ]] || return 1
  command -v zcat >/dev/null 2>&1 || return 1
  zcat "$REAL_CHANGELOG" 2>/dev/null | grep -oE 'CVE-[0-9]{4}-[0-9]+' | sort -u | wc -l | tr -d ' '
}

_newest_kernel() {
  local f
  for f in /boot/vmlinuz-*; do
    [[ -e "$f" ]] && printf '%s\n' "${f#/boot/vmlinuz-}"
  done | sort -V | tail -n 1
}

# _ans_yesno FILE co|khong — chấp nhận có/co/yes/y hoặc không/khong/ko/no/n.
_ans_yesno() {
  local pat='^(không|khong|ko|no|n)$'
  [[ "$2" == "co" ]] && pat='^(có|co|yes|y)$'
  [[ "$(ans "$1" | wc -l)" -eq 1 ]] && ans_has "$1" "$pat"
}

_check_real_system() {
  local n running newest need
  if n="$(_upgradable_count)"; then
    check "Q5: Số gói đang chờ nâng cấp trên Kali" \
      "apt list --upgradable 2>/dev/null | grep -c upgradable (vừa chạy sudo apt update thì đếm lại, số có thể đã đổi)" \
      ans_num q5.txt "$n"
  else
    warn "Máy không có apt, bỏ qua Q5."
  fi

  if n="$(_real_cve_count)"; then
    check "Q6: Số mã CVE khác nhau trong changelog của openssh-client" \
      "zgrep -oE 'CVE-[0-9]{4}-[0-9]+' $REAL_CHANGELOG | sort -u | wc -l" \
      ans_num q6.txt "$n"
  else
    warn "Không đọc được $REAL_CHANGELOG, bỏ qua Q6."
  fi

  running="$(uname -r)"
  check "Q7: Phiên bản kernel đang chạy" \
    "uname -r" \
    ans_eq q7.txt "$running"

  newest="$(_newest_kernel)"
  if [[ -n "$newest" && -e "/boot/vmlinuz-$running" ]]; then
    need="khong"
    [[ "$newest" != "$running" ]] && need="co"
    check "Q8: Có cần khởi động lại để chạy kernel mới nhất đã cài không" \
      "So uname -r với: ls -1 /boot/vmlinuz-* | sort -V | tail -n 1. Ghi đúng một từ: có hoặc không" \
      _ans_yesno q8.txt "$need"
  else
    warn "Không thấy kernel đang chạy trong /boot (container, WSL?), bỏ qua Q8."
  fi
}

do_check() {
  check "Q1: Finding là false positive do backport" \
    "zgrep từng CVE trong doc/<gói>/changelog.Debian.gz của đúng gói đó. Ghi một mã finding" \
    _ans_fp

  check "Q2: Phiên bản gói chứa bản vá backport (bằng chứng)" \
    "zcat changelog rồi tìm CVE đó; phiên bản nằm trong ngoặc ở dòng tiêu đề NGAY PHÍA TRÊN mục chứa CVE" \
    _ans_fix_ver

  check "Q3: Ba finding cần xử lý trước, đúng thứ tự" \
    "Bỏ finding false positive; kev=yes trước; cùng nhóm thì EPSS cao trước; EPSS bằng nhau mới xét CVSS" \
    _ans_top3

  check "Q4: Remediation hay mitigation (chọn chữ cái)" \
    "Lỗ hổng đã biến mất chưa, hay chỉ khó khai thác hơn? Xem mục 9 bài học" \
    _ans_letter q4.txt "$MC_ANSWER"

  _check_real_system
}

lab_main "$@"
