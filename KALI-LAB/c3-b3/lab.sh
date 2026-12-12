#!/usr/bin/env bash
# Lab c3-b3 — cut, sort, uniq: thống kê dữ liệu
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c3-b3"
LAB_TITLE="cut, sort, uniq: thống kê dữ liệu"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

ATTACKER_IP="45.33.32.156"

# Dung lượng phản hồi (bytes) theo URL.
_size_of() {
  case "$1" in
    /index.html) echo 5120 ;;
    /about.html) echo 3584 ;;
    /products.html) echo 8704 ;;
    /contact.html) echo 2816 ;;
    /css/style.css) echo 12288 ;;
    /js/app.js) echo 40960 ;;
    /downloads/report.pdf) echo 2097152 ;;
    /login) echo 1536 ;;
    /robots.txt) echo 67 ;;
    *) echo 209 ;;
  esac
}

# Tạo access.log giả lập. Chỉ dùng phép tính số học nên lần nào chạy cũng ra
# đúng một file giống hệt nhau, trên mọi máy.
_gen_access_log() {
  local out="$LAB_DIR/access.log"
  local -a nips=(203.0.113.10 203.0.113.10 203.0.113.10 203.0.113.10
                 198.51.100.23 198.51.100.23 198.51.100.23
                 192.0.2.44 192.0.2.44 198.51.100.5)
  local -a nurls=(/index.html /index.html /index.html /about.html
                  /products.html /products.html /contact.html
                  /css/style.css /js/app.js /favicon.ico /downloads/report.pdf)
  local -a nuas=("Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:133.0) Gecko/20100101 Firefox/133.0"
                 "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0 Safari/537.36"
                 "Mozilla/5.0 (iPhone; CPU iPhone OS 18_1 like Mac OS X) AppleWebKit/605.1.15 Mobile/15E148 Safari/604.1")
  local -a apaths=(/admin /.env /.git/config /wp-login.php /phpmyadmin/
                   /backup.zip /config.php.bak /server-status /robots.txt /login)
  local t=$((9 * 3600)) i j ip url method status size ua

  _line() {  # _line IP METHOD URL STATUS SIZE UA
    printf '%s - - [10/Dec/2026:%02d:%02d:%02d +0700] "%s %s HTTP/1.1" %s %s "-" "%s"\n' \
      "$1" $((t / 3600)) $((t % 3600 / 60)) $((t % 60)) "$2" "$3" "$4" "$5" "$6"
  }

  _normal() {  # _normal i
    local n=$1
    ip="${nips[$(( (n * 7) % 10 ))]}"
    url="${nurls[$(( (n * 3 + n / 10) % 11 ))]}"
    method="GET"; status=200
    ua="${nuas[$(( (n * 5) % 3 ))]}"
    if (( n % 13 == 0 )); then
      method="POST"; url="/login"; status=302
    elif [[ "$url" == "/favicon.ico" ]]; then
      status=404
    elif (( n % 11 == 0 )); then
      status=304
    fi
    if (( n % 37 == 0 )); then ua="curl/8.5.0"; fi
    size="$(_size_of "$url")"
    [[ "$status" == 304 || "$status" == 302 ]] && size=0
    _line "$ip" "$method" "$url" "$status" "$size" "$ua"
    t=$((t + 11))
  }

  {
    for ((i = 1; i <= 90; i++)); do _normal "$i"; done
    for ((j = 0; j < 70; j++)); do
      url="${apaths[$(( j % 10 ))]}"
      case "$url" in
        /admin|/server-status) status=403; size=199 ;;
        /robots.txt) status=200; size=67 ;;
        /login) status=200; size=1536 ;;
        *) status=404; size=209 ;;
      esac
      _line "$ATTACKER_IP" "GET" "$url" "$status" "$size" "gobuster/3.6"
      t=$((t + 1))
    done
    for ((i = 91; i <= 150; i++)); do _normal "$i"; done
  } > "$out"
}

do_setup() {
  _gen_access_log
}

# --- Đáp án tính độc lập bằng awk -------------------------------------
_LOG() { printf '%s' "$LAB_DIR/access.log"; }

_top_by_field() {  # _top_by_field SỐ_CỘT → giá trị xuất hiện nhiều nhất
  awk -v f="$1" '{ c[$f]++ } END { for (k in c) print c[k], k }' "$(_LOG)" \
    | sort -k1,1nr -k2,2 | head -n 1 | awk '{ print $2 }'
}

_top3_ips() {
  awk '{ c[$1]++ } END { for (k in c) print c[k], k }' "$(_LOG)" \
    | sort -k1,1nr -k2,2 | head -n 3 | awk '{ print $2 }'
}

_status_list() {
  awk '{ print $9 }' "$(_LOG)" | sort -un | awk '{ s = s (NR > 1 ? "," : "") $0 } END { print s }'
}

# q6 phải đúng THỨ TỰ (nhiều request nhất ở trên).
_top3_ok() {
  local got
  got="$(ans top3.txt | awk '{ print $NF }')"
  [[ -n "$got" && "$got" == "$(_top3_ips)" ]]
}

# q8 chấp nhận có hoặc không có dấu phẩy thừa ở cuối.
_status_ok() {
  local got
  got="$(ans q8.txt | tr -d ' ' | sed 's/,$//')"
  [[ -n "$got" && "$got" == "$(_status_list)" ]]
}

do_check() {
  check "Nhiệm vụ 1: Tổng số request" \
    "wc -l < access.log" \
    ans_num q1.txt "$(awk 'END { print NR }' "$(_LOG)")"

  check "Nhiệm vụ 2: IP gửi nhiều request nhất" \
    "cut -d' ' -f1 access.log | sort | uniq -c | sort -nr | head -1" \
    ans_eq q2.txt "$(_top_by_field 1)"

  check "Nhiệm vụ 3: Số request trả về 404" \
    "Mã trạng thái là cột 9 khi cắt theo dấu cách: cut -d' ' -f9" \
    ans_num q3.txt "$(awk '$9 == 404' "$(_LOG)" | awk 'END { print NR }')"

  check "Nhiệm vụ 4: URL được request nhiều nhất" \
    "URL là cột 7: cut -d' ' -f7 | sort | uniq -c | sort -nr" \
    ans_eq q4.txt "$(_top_by_field 7)"

  check "Nhiệm vụ 5: Số user agent khác nhau" \
    "User agent nằm giữa cặp nháy kép thứ 3: cut -d'\"' -f6 | sort -u | wc -l" \
    ans_num q5.txt "$(awk -F'"' '{ print $6 }' "$(_LOG)" | sort -u | awk 'END { print NR }')"

  check "Nhiệm vụ 6: Top 3 IP, đúng thứ tự giảm dần" \
    "... | sort | uniq -c | sort -nr | head -3, rồi lấy cột IP" \
    _top3_ok

  check "Nhiệm vụ 7: URL có dung lượng phản hồi lớn nhất" \
    "sort -t' ' -k10,10nr access.log | head -1, rồi lấy cột 7" \
    ans_eq q7.txt "$(awk '$10 + 0 > m { m = $10 + 0; u = $7 } END { print u }' "$(_LOG)")"

  check "Nhiệm vụ 8: Các mã trạng thái, tăng dần, ngăn bởi dấu phẩy" \
    "cut -d' ' -f9 access.log | sort -un | paste -sd," \
    _status_ok
}

lab_main "$@"
