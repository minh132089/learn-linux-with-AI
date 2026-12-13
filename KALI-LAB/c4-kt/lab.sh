#!/usr/bin/env bash
# Lab c4-kt — Kiểm tra tổng hợp Course 4 (tiến trình, dịch vụ, lịch chạy, nhật ký, gói, sao lưu)
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c4-kt"
LAB_TITLE="Kiểm tra tổng hợp Course 4"
LAB_PASS_PCT=80
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

STATE="$LAB_DIR/.state"
BIN="$LAB_DIR/opt/billing/bin"
LOGS="$LAB_DIR/var/log"
WLOG="$LOGS/billing/debug-trace.log"
ROTATED="$LOGS/archive/messages.1.gz"
UNIT_FILE="$LAB_DIR/units/billing-report.service"
CROND="$LAB_DIR/etc/cron.d"
SHARED="$LAB_DIR/srv/shared/jobs"
WWW="$LAB_DIR/srv/www"
OLD_BK="$LAB_DIR/backup/www-2026-12-01.tar.gz"
NEW_BK="$LAB_DIR/backup/www-full.tar.gz"
TAG="lab-c4kt-billing"
JD="systemd-journald.service"

# --- Dựng dữ liệu --------------------------------------------------------
_fill() { yes "$2" | head -c $(($3 * 1024)) > "$1"; }   # _fill FILE "dòng" KB

_write_programs() {
  mkdir -p "$BIN"
  cat > "$BIN/debug-writer.sh" <<'EOF'
#!/usr/bin/env bash
# debug-writer.sh: ghi log debug cua billing (lab c4-kt). Bat SIGTERM de dung gon.
out=""; level="info"
while (($#)); do
  case "$1" in --level) level="$2"; shift 2 ;; --out) out="$2"; shift 2 ;; *) shift ;; esac
done
trap 'echo "$(date "+%F %T") debug-writer: stopped cleanly signal=15" >> "$out"; exit 0' TERM
trap 'echo "$(date "+%F %T") debug-writer: stopped cleanly signal=2" >> "$out"; exit 0' INT
n=0
while :; do
  n=$((n + 1))
  echo "$(date "+%F %T") [$level] billing: recalculating invoice cache chunk=$n" >> "$out"
  sleep 1 & wait $!
done
EOF
  cat > "$BIN/job-runner.sh" <<'EOF'
#!/usr/bin/env bash
# job-runner.sh: chay cac tac vu nen cua billing (lab c4-kt)
DIR="$(cd "$(dirname "$0")" && pwd)"
LAB="$(cd "$DIR/../../.." && pwd)"
bash "$DIR/debug-writer.sh" --level trace --out "$LAB/var/log/billing/debug-trace.log" &
echo "$!" > "$LAB/.state/writer_pid"
wait
EOF
  printf '#!/usr/bin/env bash\n# report-api.sh: API bao cao noi bo (gia lap)\nexec sleep 3600\n' > "$BIN/report-api.sh"
  printf '#!/usr/bin/env bash\necho "invoice run"\n' > "$BIN/invoice.sh"
  chmod 755 "$BIN"/*.sh
}

_setup_logs() {
  mkdir -p "$LOGS"/{billing,nginx,archive,audit}
  awk 'BEGIN { for (i = 1; i <= 28000; i++)
    printf "2026-12-12 %02d:%02d:%02d [trace] billing: recalculating invoice cache chunk=%d\n",
      18 + int(i / 3600) % 6, int(i / 60) % 60, i % 60, i }' > "$WLOG"
  _fill "$LOGS/nginx/access.log" '127.0.0.1 - - [12/Dec/2026:22:10:01 +0700] "GET /api/invoices HTTP/1.1" 200 512' 1200
  _fill "$LOGS/archive/billing-2026-11.log" '2026-11-30 23:59:59 [info] billing: month closed' 600
  _fill "$LOGS/audit/audit.log" 'type=USER_LOGIN msg=audit(1765555200.000:1): res=success' 200
  cat <<'EOF' | gzip -n > "$ROTATED"
Dec 11 02:30:00 srv-billing billing-api[1990]: ERROR invoice 0990 rejected: tax rate missing
Dec 12 01:57:12 srv-billing billing-api[2101]: INFO health check ok
Dec 12 01:59:58 srv-billing billing-api[2101]: ERROR invoice 1001 rejected: tax rate missing
Dec 12 02:00:03 srv-billing billing-api[2101]: ERROR invoice 1002 rejected: tax rate missing
Dec 12 02:04:41 srv-billing report-cron[3310]: ERROR mail relay timeout
Dec 12 02:07:19 srv-billing billing-api[2101]: WARN slow query 2.3s
Dec 12 02:11:55 srv-billing billing-api[2101]: ERROR invoice 1007 rejected: tax rate missing
Dec 12 02:15:00 srv-billing billing-api-worker[2190]: ERROR queue item 88 failed
Dec 12 02:18:27 srv-billing billing-api[2101]: INFO cleared ERROR state for invoice 1002
Dec 12 02:23:08 srv-billing billing-api[2101]: ERROR invoice 1013 rejected: tax rate missing
Dec 12 02:31:44 srv-billing kernel: EXT4-fs warning: mounting fs with errors
Dec 12 02:36:02 srv-billing billing-api[2101]: ERROR invoice 1019 rejected: tax rate missing
Dec 12 02:42:30 srv-billing CRON[4120]: (billing) CMD (/opt/billing/bin/invoice.sh)
Dec 12 02:47:51 srv-billing billing-api[2101]: WARN retrying after ERROR on invoice 1019
Dec 12 02:52:16 srv-billing billing-api[2101]: ERROR invoice 1024 rejected: tax rate missing
Dec 12 02:59:59 srv-billing billing-api[2101]: ERROR invoice 1030 rejected: tax rate missing
Dec 12 03:00:00 srv-billing billing-api[2101]: ERROR invoice 1031 rejected: tax rate missing
Dec 12 03:14:09 srv-billing billing-api[2101]: INFO debug mode turned on by job-runner
EOF
}

_setup_cron() {
  mkdir -p "$CROND" "$SHARED" "$LAB_DIR/opt/report" "$LAB_DIR/etc"
  printf '#!/usr/bin/env bash\nfind /srv/www/cache -type f -mtime +1 -delete\n' > "$SHARED/clean-cache.sh"
  printf '#!/usr/bin/env bash\necho "weekly report"\n' > "$LAB_DIR/opt/report/send.sh"
  chmod 755 "$SHARED/clean-cache.sh" "$LAB_DIR/opt/report/send.sh" "$LAB_DIR/opt/report"
  chmod 777 "$SHARED"
  printf '# Xuat hoa don hang dem\n15 1 * * * billing %s/invoice.sh\n' "$BIN" > "$CROND/billing-invoice"
  printf '# Xoay vong log billing\n0 4 * * * root /usr/sbin/logrotate %s/etc/logrotate-billing.conf\n' "$LAB_DIR" > "$CROND/logrotate-billing"
  printf '# Don cache web\n*/20 * * * * root %s/clean-cache.sh\n' "$SHARED" > "$CROND/cache-clean"
  printf '# Gui bao cao tuan\n30 7 * * 1 billing %s/opt/report/send.sh\n# */5 * * * * root /tmp/test-job.sh\n' "$LAB_DIR" > "$CROND/report-mail"
  printf '%s/var/log/billing/*.log {\n  weekly\n  rotate 4\n  compress\n}\n' "$LAB_DIR" > "$LAB_DIR/etc/logrotate-billing.conf"
  echo "cache-clean" > "$STATE/crond_bad"
}

_setup_www() {
  local tmp="$LAB_DIR/.tmp-build"
  mkdir -p "$WWW"/{config,cache,uploads} "$tmp/billing/www/config" "$LAB_DIR/backup"
  printf 'code,rate\nVAT10,0.10\nVAT8,0.08\nEXEMPT,0.00\n' > "$tmp/billing/www/config/tax-rates.csv"
  printf '[app]\nname=billing\nport=18491\n' > "$tmp/billing/www/config/app.ini"
  printf '<h1>Billing</h1>\n' > "$tmp/billing/www/index.html"
  printf '<p>Khuyen mai 2025 (da go)</p>\n' > "$tmp/billing/www/promo-2025.html"
  tar -czf "$OLD_BK" -C "$tmp" billing
  rm -rf "$tmp"
  cp /dev/null "$WWW/uploads/.keep"
  printf '<h1>Billing</h1>\n' > "$WWW/index.html"
  printf '[app]\nname=billing\nport=18491\n' > "$WWW/config/app.ini"
  local i
  for i in 1 2 3 4 5 6; do
    _fill "$WWW/cache/page-$i.cache" "cached page $i" 250
  done
}

_wait_proc() {   # _wait_proc FILE_CHỨA_PID "mẫu cmdline" → in PID khi sẵn sàng
  local pid="" tries=50
  while ((tries-- > 0)); do
    pid="$(cat "$1" 2>/dev/null)"
    if [[ -n "$pid" ]] && tr '\0' ' ' 2>/dev/null < "/proc/$pid/cmdline" | grep -q -- "$2"; then
      echo "$pid"; return 0
    fi
    sleep 0.1
  done
  return 1
}

_setup_journal() {
  if ! command -v logger >/dev/null 2>&1; then
    warn "Không có lệnh logger: câu 7 sẽ không chấm được."
    return 0
  fi
  logger -t "$TAG" -p user.info    "invoice batch 2207 started"
  logger -t "$TAG" -p user.warning "disk usage on /srv/billing at 91%"
  logger -t "$TAG" -p user.crit    "payment queue unreachable, code BIL-C-901"
  logger -t "$TAG" -p user.err     "invoice batch 2207 failed, code BIL-E-552"
  logger -t "$TAG" -p user.notice  "operator acknowledged alert, code BIL-N-100"
  logger -t "$TAG" -p user.info    "debug trace enabled by job-runner.sh, code BIL-I-777"
  sleep 1
  if ! journalctl -t "$TAG" --no-pager -q -o cat 2>/dev/null | grep -q 'batch 2207'; then
    warn "Chưa đọc được journal. Kiểm tra: id (cần nhóm adm) hoặc thử: sudo journalctl -t $TAG"
  fi
}

do_setup() {
  need_cmd tar gzip du awk stat || exit 1
  need_cmd logger journalctl systemctl dpkg dpkg-query \
    || warn "Thiếu công cụ của Kali: vài câu sẽ không chấm được. Hãy làm lab trên Kali."
  mkdir -p "$STATE" "$LAB_DIR/units"
  _write_programs
  _setup_logs
  _setup_cron
  _setup_www
  du -s "$LOGS"/* | sort -n | tail -n 1 | sed 's#.*/##' > "$STATE/biggest"

  start_bg bash -c 'exec -a ops-agent sleep 86400'
  tail -n 1 "$PID_FILE" > "$STATE/agent_pid"
  start_bg bash "$BIN/job-runner.sh"
  tail -n 1 "$PID_FILE" > "$STATE/runner_pid"

  local apid wpid
  apid="$(_wait_proc "$STATE/agent_pid" '^ops-agent')"
  wpid="$(_wait_proc "$STATE/writer_pid" 'debug-writer.sh')"
  if [[ -z "$apid" || -z "$wpid" ]]; then
    err "Không khởi động được tiến trình giả lập. Thử: bash lab.sh reset rồi setup lại."
    exit 1
  fi
  readlink "/proc/$apid/exe" > "$STATE/agent_exe"
  _setup_journal
  info "Ca trực bắt đầu. Máy chủ billing giả lập nằm ở: $LAB_DIR"
}

# --- Hàm hỗ trợ chấm -----------------------------------------------------
_st() { cat "$STATE/$1" 2>/dev/null; }
_line() { ans "$1" | sed -n "${2}p"; }                 # _line FILE N
_path() { local p; p="$(_line "$1" "$2")"; p="${p/#\~/$HOME}"; printf '%s\n' "${p%/}"; }
_alive() { [[ -n "$1" ]] && kill -0 "$1" 2>/dev/null; }

_q1() {
  local exe; exe="$(_st agent_exe)"
  [[ -n "$exe" ]] && ans_num q1.txt "$(_st agent_pid)" || return 1
  local got; got="$(_path q1.txt 2)"
  [[ "$got" == "$exe" || "$got" == "${exe#/usr}" ]]
}

_q2() {
  local ppid; ppid="$(_st runner_pid)"
  [[ -n "$ppid" && "$(_line q2.txt 1)" == "$ppid" ]] && _line q2.txt 2 | grep -qE '(^|/)job-runner\.sh$'
}

_q3() {
  local big wpid; big="$(_st biggest)"; wpid="$(_st writer_pid)"
  [[ -n "$big" && -n "$wpid" ]] || return 1
  [[ "$(_path q3.txt 1 | sed 's#.*/##')" == "$big" && "$(_line q3.txt 2)" == "$wpid" ]]
}

_log_text() { cat "$WLOG" 2>/dev/null; gzip -dc "$WLOG.gz" 2>/dev/null; }

_q4() {
  local wpid; wpid="$(_st writer_pid)"
  [[ -n "$wpid" ]] && ! _alive "$wpid" && _alive "$(_st agent_pid)" &&
    _log_text | grep -q 'stopped cleanly signal=15'
}

_q5() {
  [[ ! -e "$WLOG" && -f "$WLOG.gz" ]] && gzip -t "$WLOG.gz" 2>/dev/null &&
    gzip -dc "$WLOG.gz" | grep -q 'stopped cleanly signal=15'
}

_unit_val() {   # _unit_val SECTION KEY — giá trị cuối cùng của KEY trong [SECTION]
  awk -v s="[$1]" -v k="$2" '
    { sub(/\r$/, ""); gsub(/^[ \t]+|[ \t]+$/, "") }
    /^\[/ { cur = $0; next }
    cur == s && index($0, k "=") == 1 { v = substr($0, length(k) + 2); sub(/^[ \t]+/, "", v); val = v }
    END { print val }' "$UNIT_FILE"
}

_q6() {
  [[ -f "$UNIT_FILE" ]] || return 1
  local exe; exe="$(_unit_val Service ExecStart)"
  [[ -n "$(_unit_val Unit Description)" ]] &&
    [[ "$(_unit_val Unit After)" == *network.target* ]] &&
    [[ "$(_unit_val Service User)" == "billing" ]] &&
    [[ "$(_unit_val Service Restart)" == "on-failure" ]] &&
    [[ "$(_unit_val Install WantedBy)" == "multi-user.target" ]] &&
    [[ "$exe" == "$BIN/report-api.sh" || "$exe" =~ ^/(usr/)?bin/bash[[:space:]]+"$BIN/report-api.sh"$ ]]
}

_err_code() {
  journalctl -t "$TAG" -p err..err -o cat --no-pager -q 2>/dev/null | grep -oE 'BIL-[A-Z]-[0-9]+' | tail -n 1
}

_rotated_count() {
  gzip -dc "$ROTATED" 2>/dev/null | awk '$1 == "Dec" && $2 == "12" && $3 >= "02:00:00" && $3 <= "02:59:59" &&
    $5 ~ /^billing-api\[/ && $6 == "ERROR"' | wc -l | tr -d ' '
}

_cron_ok() {   # _cron_ok SỐ_DÒNG "regex 5 trường"
  _line q9.txt "$1" | tr -s ' \t' ' ' | grep -qiE "^$2( |$)"
}

_q9() {
  _cron_ok 1 '45 23 \* \* (1-5|mon-fri)' &&
    _cron_ok 2 '(\*/10|0-59/10|0,10,20,30,40,50) 8-17 \* \* \*' &&
    _cron_ok 3 '30 2 (1,15|15,1) \* \*'
}

_q10() {
  local bad p; bad="$(_st crond_bad)"
  [[ -n "$bad" && "$(_line q10.txt 1)" == "$bad" && -d "$SHARED" && -f "$SHARED/clean-cache.sh" ]] || return 1
  p="$(stat -c '%a' "$SHARED")"
  (( (${p: -1} & 2) == 0 ))
}

_pkg_of() {   # _pkg_of ĐƯỜNG_DẪN — gói sở hữu file (thử cả dạng có/không có /usr, readlink -f)
  local c r
  for c in "$1" "$(readlink -f "$1" 2>/dev/null)" "${1#/usr}"; do
    [[ -n "$c" ]] || continue
    r="$(dpkg -S "$c" 2>/dev/null | head -n 1 | cut -d: -f1)"
    [[ -n "$r" ]] && { echo "$r"; return 0; }
  done
  return 1
}

_q11() {
  local path pkg ver
  path="$(command -v logger 2>/dev/null)"
  [[ -n "$path" ]] && pkg="$(_pkg_of "$path")" || return 1
  ver="$(dpkg-query -W -f '${Version}' "$pkg" 2>/dev/null)"
  [[ -n "$pkg" && -n "$ver" ]] || return 1
  [[ "$(_line q11.txt 1 | cut -d: -f1 | tr '[:upper:]' '[:lower:]')" == "$pkg" && "$(_line q11.txt 2)" == "$ver" ]]
}

_q12() {
  local en frag pkg got
  en="$(systemctl is-enabled "$JD" 2>/dev/null | head -n 1)"
  frag="$(systemctl show -p FragmentPath --value "$JD" 2>/dev/null)"
  [[ -n "$en" && -n "$frag" ]] && pkg="$(_pkg_of "$frag")" || return 1
  got="$(_path q12.txt 2)"
  [[ "$(_line q12.txt 1)" == "$en" ]] || return 1
  [[ "$got" == "$frag" || "$got" == "$(readlink -f "$frag")" || "$got" == "${frag#/usr}" ]] || return 1
  [[ "$(_line q12.txt 3 | cut -d: -f1)" == "$pkg" ]]
}

_q13() {
  local list
  [[ -s "$NEW_BK" ]] && gzip -t "$NEW_BK" 2>/dev/null || return 1
  list="$(tar -tzf "$NEW_BK" 2>/dev/null)"
  grep -qE '^(\./)?www/index\.html$' <<<"$list" && grep -qE '^(\./)?www/config/app\.ini$' <<<"$list" &&
    ! grep -qE '^(\./)?www/cache(/|$)' <<<"$list"
}

_q14() {
  [[ -f "$WWW/config/tax-rates.csv" && ! -e "$WWW/promo-2025.html" ]] || return 1
  tar -xzOf "$OLD_BK" billing/www/config/tax-rates.csv 2>/dev/null | cmp -s - "$WWW/config/tax-rates.csv"
}

do_check() {
  check "Câu 1 [c4-b1]: PID và chương trình thật của ops-agent" \
    "Ôn lại c4-b1 (pgrep -f, /proc/<PID>/exe)" _q1
  check "Câu 2 [c4-b1]: PPID và script cha của debug-writer" \
    "Ôn lại c4-b1 (ps -o, /proc/<PID>/status, cmdline của tiến trình cha)" _q2
  check "Câu 3 [c4-b6 + c4-b1]: Thư mục log lớn nhất và PID đang ghi vào đó" \
    "Ôn lại c4-b6 (du -s, sort) và c4-b1 (pgrep -af)" _q3
  check "Câu 4 [c4-b1]: Dừng gọn debug-writer, ops-agent vẫn chạy" \
    "Ôn lại c4-b1 (tín hiệu, kill). Lỡ tay thì bash lab.sh setup làm lại" _q4
  check "Câu 5 [c4-b1 + c4-b6]: Nén debug-trace.log sau khi dừng tiến trình" \
    "Ôn lại c4-b6 (gzip) và thứ tự: dừng tiến trình trước, nén sau" _q5
  check "Câu 6 [c4-b2]: Unit file billing-report.service đúng yêu cầu" \
    "Ôn lại c4-b2 (mục viết unit file: [Unit], [Service], [Install], đường dẫn tuyệt đối)" _q6
  check "Câu 7 [c4-b3]: Mã của thông điệp mức đúng err" \
    "Ôn lại c4-b3 (journalctl -t, -p và khoảng mức độ)" _eq_nonempty q7.txt "$(_err_code)"
  check "Câu 8 [c4-b3 + c4-b6]: Số dòng ERROR của billing-api trong khung 02 giờ" \
    "Ôn lại c4-b6 (zcat/zgrep) và c4-b3 (đọc log syslog theo thời gian)" ans_num q8.txt "$(_rotated_count)"
  check "Câu 9 [c4-b4]: Ba lịch cron" \
    "Ôn lại c4-b4 (cú pháp 5 trường: */n, a-b, a,b)" _q9
  check "Câu 10 [c4-b4]: Mục cron.d chạy script trong thư mục ai cũng ghi được, đã sửa quyền" \
    "Ôn lại c4-b4 (cron.d) và quyền thư mục (find -perm, chmod o-w)" _q10
  check "Câu 11 [c4-b5]: Gói sở hữu lệnh logger và phiên bản gói" \
    "Ôn lại c4-b5 (command -v, dpkg -S, dpkg-query -W)" _q11
  check "Câu 12 [c4-b2 + c4-b5]: systemd-journald: is-enabled, unit file, gói sở hữu" \
    "Ôn lại c4-b2 (systemctl is-enabled, status/cat) và c4-b5 (dpkg -S)" _q12
  check "Câu 13 [c4-b6]: Bản sao lưu www-full.tar.gz không có cache" \
    "Ôn lại c4-b6 (tar -czf, -C, --exclude, tar -tzf để kiểm tra)" _q13
  check "Câu 14 [c4-b6]: Khôi phục đúng một file tax-rates.csv" \
    "Ôn lại c4-b6 (tar -tzf, tar -xzOf)" _q14
}

_eq_nonempty() { [[ -n "$2" ]] && ans_eq_ci "$1" "$2"; }

do_reset_extra() {
  local pid
  for pid in "$(_st writer_pid)" "$(_st runner_pid)" "$(_st agent_pid)"; do
    [[ -n "$pid" ]] && kill "$pid" 2>/dev/null
  done
  return 0
}

lab_main "$@"
