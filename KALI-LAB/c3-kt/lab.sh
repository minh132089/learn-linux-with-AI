#!/usr/bin/env bash
# Lab c3-kt — Kiểm tra tổng hợp Course 3
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c3-kt"
LAB_TITLE="Kiểm tra tổng hợp Course 3"
LAB_PASS_PCT=80
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

# =====================================================================
#  Sinh dữ liệu (cố định, không random: lần nào chạy cũng giống nhau)
# =====================================================================

# access.log dạng combined: 1200 request từ 08:00 tới 12:00 ngày 12/12.
_gen_access_log() {
  awk 'BEGIN {
    nip = split("203.0.113.15 203.0.113.15 203.0.113.15 203.0.113.42 203.0.113.42 203.0.113.7 203.0.113.7 203.0.113.7 203.0.113.7 203.0.113.61 203.0.113.61 203.0.113.88 203.0.113.23 203.0.113.23 203.0.113.23 203.0.113.120 203.0.113.42 203.0.113.15 203.0.113.7 203.0.113.99", ip, " ")
    nurl = split("/ /san-pham /san-pham /tim-kiem /gio-hang /thanh-toan /static/app.js /static/style.css /khuyen-mai /san-pham /khong-ton-tai.php /", url, " ")
    split("Mozilla/5.0 (Windows NT 10.0; Win64; x64) Firefox/133.0|Mozilla/5.0 (X11; Linux x86_64) Chrome/131.0 Safari/537.36|Mozilla/5.0 (iPhone; CPU iPhone OS 18_1 like Mac OS X) Mobile Safari/604.1", ua, "|")
    split("ao-thun quan-jean giay mu tui", kw, " ")
    for (i = 0; i < 1200; i++) {
      t = 28800 + i * 12; h10 = (t >= 36000 && t < 39600)
      m = "GET"; st = 200
      if (i % 6 == 0) {
        a = "10.20.0.5"; u = "/health"; sz = 2; ag = "uptime-kuma/1.23"
      } else if (i % 4 == 1) {
        a = "203.0.113.200"; u = "/api/ton-kho?sku=" (1000 + i % 40); sz = 734; ag = "hs-sync/2.0"
        if (h10) { st = (i % 3 == 0) ? 504 : 503; sz = 0 }
      } else {
        a = ip[1 + (i * 7 + int(i / 11)) % nip]; u = url[1 + (i * 3 + int(i / 7)) % nurl]
        ag = ua[1 + (i * 5) % 3]; sz = 5120 + (i * 37) % 900
        if (u == "/san-pham") u = u "?id=" (i % 23)
        if (u == "/tim-kiem") u = u "?q=" kw[1 + i % 5]
        if (u == "/thanh-toan") m = "POST"
        if (h10 && (u == "/thanh-toan" || u == "/gio-hang" || a == "203.0.113.7" || i % 7 == 0)) st = (i % 2) ? 502 : 504
        if (u ~ /^\/static/ && i % 4 == 0) st = 304
        if (u == "/khong-ton-tai.php") st = 404
        if (st == 200 && (i % 97 == 5 || i % 300 == 52)) st = 500
        if (st >= 300) sz = (st == 404) ? 196 : 0
      }
      printf "%s - - [12/Dec/2026:%02d:%02d:%02d +0700] \"%s %s HTTP/1.1\" %d %d \"-\" \"%s\"\n", \
        a, int(t / 3600), int(t % 3600 / 60), t % 60, m, u, st, sz, ag
    }
  }'
}

# app.log của ứng dụng bán hàng: có dòng chú thích, dòng trống, email, token.
_gen_app_log() {
  awk 'BEGIN {
    nmod = split("checkout search cart inventory auth", mod, " ")
    split("120 40 60 150 80", base, " ")
    nmail = split("lan.tran@hoasen.example minh.le@hoasen.example khach.an@mail.example hoa.pham@shop.example tuan.vo@mail.example ngoc.do@hoasen.example vy.ngo@shop.example", mail, " ")
    split("E5031 E5040 E2207 E5031", ecode, " ")
    print "# app.log · hs-shop trên hs-web01 (dữ liệu giả lập)"
    print "# xoay vòng lúc 2026-12-12 08:00:00"
    print ""
    print "INFO 2026-12-12 08:00:00 core khoi_dong build=E20241212 version=3.4.1"
    for (i = 0; i < 900; i++) {
      t = 28800 + i * 16; h10 = (t >= 36000 && t < 39600)
      if (t == 36000) { print ""; print "# --- 10:00 bật chế độ bảo trì một phần ---" }
      k = 1 + (i * 3 + int(i / 5)) % nmod; md = mod[k]
      us = (i % 9 == 0) ? "-" : mail[1 + (i * 7) % nmail]
      ms = base[k] + (i * 37) % 90
      if (h10 && (md == "checkout" || md == "inventory")) ms += 700 + (i * 13) % 300
      lv = "INFO"; extra = ""
      if (i % 10 == 3) lv = "DEBUG"
      if (h10 && (md == "checkout" || md == "inventory") && i % 3 == 0) {
        lv = "ERROR"; extra = " code=" ecode[1 + i % 4]
      } else if (h10 && i % 4 == 0) {
        lv = "WARN"; extra = " code=E4290"
      } else if (i % 101 == 7) {
        lv = "ERROR"; extra = " code=E1102"
      } else if (i % 150 == 20) {
        lv = "WARN"; extra = " code=E3300"
      }
      if (md == "auth") extra = extra sprintf(" token=tk_%06d", (i * 7919) % 1000000)
      printf "%s 2026-12-12 %02d:%02d:%02d %s req=%d user=%s ms=%d%s\n", \
        lv, int(t / 3600), int(t % 3600 / 60), t % 60, md, 50000 + i, us, ms, extra
    }
  }'
}

# don-hang.csv xuất từ hệ thống cũ: CRLF, dòng chú thích, chữ hoa/thường lẫn lộn.
_gen_orders() {
  awk 'BEGIN {
    nc = split("Ha Noi|Da Nang|Ho Chi Minh|Can Tho|Hai Phong", city, "|")
    split("FAILED failed Failed", fl, " ")
    printf "# Xuat tu he thong don hang cu, ngay 12/12/2026\r\n"
    printf "ma_don,thanh_pho,so_tien,trang_thai\r\n"
    for (i = 0; i < 320; i++) {
      c = city[1 + (i * 3 + int(i / 4)) % nc]
      v = i % 3
      if (v == 1) c = toupper(c); else if (v == 2) c = tolower(c)
      fail = ((i * 11) % 13 < 2)
      if (c ~ /^[Dd][Aa] /) fail = fail || (i % 4 == 0)
      if (c == "Ha Noi" && int(i / 3) % 2 == 0) fail = 1
      if (tolower(c) == "ha noi" && int(i / 3) % 2 == 0 && i % 4 == 0) fail = 1
      s = fail ? fl[1 + int(i / 2) % 3] : ((i % 9 == 0) ? "PENDING" : "OK")
      sep = (int(i / 3) % 2) ? " , " : ","
      if (i == 160) printf "# --- het trang 1 ---\r\n"
      printf "%d%s%s%s%d%s%s\r\n", 7000 + i, sep, c, sep, 99000 + (i * 1234) % 900000, sep, s
    }
  }'
}

_write_health_tool() {
  mkdir -p "$LAB_DIR/tools" "$LAB_DIR/conf"
  cat > "$LAB_DIR/conf/dich-vu.txt" <<'EOF'
# ten          cong   trang_thai
nginx          443    up
php-fpm        9000   up
mariadb        3306   up
redis          6379   slow
hs-sync        8088   down
elasticsearch  9200   slow
mail-relay     25     down
cron           -      up
node-exporter  9100   up
EOF
  cat > "$LAB_DIR/tools/kiem-tra-dich-vu.sh" <<'EOF'
#!/usr/bin/env bash
# Kiểm tra dịch vụ giả lập (không kết nối mạng thật): đọc conf/dich-vu.txt
dir="$(cd "$(dirname "$0")/.." && pwd)"
echo "== Kiểm tra dịch vụ hs-web01 =="
while read -r ten cong tt; do
  case "$ten" in ''|'#'*) continue ;; esac
  case "$tt" in
    up)   echo "[OK] $ten ($cong)" ;;
    slow) echo "[CHẬM] $ten ($cong) phản hồi trên 2 giây" >&2 ;;
    *)    echo "[LỖI] $ten ($cong) không phản hồi" >&2 ;;
  esac
done < "$dir/conf/dich-vu.txt"
echo "== Xong =="
EOF
  chmod +x "$LAB_DIR/tools/kiem-tra-dich-vu.sh"
}

SUCO_HEAD="2026-12-10 22:14 [LỖI] mail-relay (25) không phản hồi
2026-12-11 03:02 [CHẬM] redis (6379) phản hồi trên 2 giây"

# Log lưu trữ 11 ngày; vài file có dòng FATAL, một file có dấu cách trong tên.
_gen_archive() {
  local d f n
  mkdir -p "$LAB_DIR/logs/archive"
  for d in 01 02 03 04 05 06 07 08 09 10 11; do
    f="$LAB_DIR/logs/archive/app-2026-12-$d.log"
    [[ "$d" == 09 ]] && f="$LAB_DIR/logs/archive/app-2026-12-09 ban-sao.log"
    {
      for ((n = 1; n <= 20; n++)); do
        printf 'INFO 2026-12-%s %02d:%02d:00 core heartbeat seq=%d\n' "$d" $((8 + n / 3)) $((n * 7 % 60)) "$n"
      done
      case "$d" in
        03|07|09) printf 'FATAL 2026-12-%s 14:02:11 core out of memory, process restarted\n' "$d" ;;
        05) printf 'WARN 2026-12-05 11:00:00 core non-fatal: cache miss rate high\n' ;;
        10) printf 'ERROR 2026-12-10 16:40:00 core fatal flag ignored (code=E1102)\n' ;;
      esac
    } > "$f"
  done
}

do_setup() {
  need_cmd awk sed grep sort cut cmp || exit 1
  mkdir -p "$LAB_DIR/logs" "$LAB_DIR/bao-cao"
  _gen_access_log > "$LAB_DIR/logs/access.log"
  _gen_app_log > "$LAB_DIR/logs/app.log"
  _gen_orders > "$LAB_DIR/bao-cao/don-hang.csv"
  _write_health_tool
  printf '%s\n' "$SUCO_HEAD" > "$LAB_DIR/logs/su-co.log"
  _gen_archive
  setup_bao_mat
}

# =====================================================================
#  Đáp án tính động từ dữ liệu đã sinh
# =====================================================================
_A() { printf '%s' "$LAB_DIR/logs/access.log"; }
_P() { printf '%s' "$LAB_DIR/logs/app.log"; }

# So sánh hai khối văn bản đúng thứ tự (đáp án rỗng thì luôn sai).
_same() { [[ -n "$2" && "$1" == "$2" ]]; }

_q1_ok() {
  local out err
  out="$(bash "$LAB_DIR/tools/kiem-tra-dich-vu.sh" 2>/dev/null)"
  err="$(bash "$LAB_DIR/tools/kiem-tra-dich-vu.sh" 2>&1 >/dev/null)"
  ans_set_eq dich-vu-ok.txt "$out" || return 1
  _same "$(_norm < "$LAB_DIR/logs/su-co.log")" "$(printf '%s\n%s\n' "$SUCO_HEAD" "$err" | _norm)"
}

_q2_ok() {
  local dir="$LAB_DIR/logs/archive" dst="$ANS_DIR/fatal" f exp got
  exp="$(cd "$dir" && grep -l 'FATAL' -- * | sort)"
  [[ -n "$exp" && -d "$dst" ]] || return 1
  got="$(cd "$dst" && ls -1 | sort)"
  [[ "$got" == "$exp" ]] || return 1
  while IFS= read -r f; do
    [[ -f "$dir/$f" ]] && cmp -s "$dir/$f" "$dst/$f" || return 1
  done <<< "$exp"
}

_codes() {
  awk '{ for (i = 1; i <= NF; i++) { n = split($i, a, "=")
         if (n == 2 && a[2] ~ /^E[0-9][0-9][0-9][0-9]$/) print a[2] } }' "$(_P)" | sort -u
}

_q5_exp() { awk '{ c[$9]++ } END { for (k in c) print c[k], k }' "$(_A)" | sort -k1,1nr -k2,2n; }
_q5_ok() { _same "$(ans ma-trang-thai.txt | awk '{ print $1, $2 }')" "$(_q5_exp)"; }

_q7_exp() {
  awk '$9 >= 500 { c[$1]++ } END { for (k in c) print c[k], k }' "$(_A)" \
    | sort -k1,1nr | head -n 5 | awk '{ print $2 }'
}
_q7_ok() { _same "$(ans top5-5xx.txt | awk '{ print $NF }')" "$(_q7_exp)"; }

_q8_ok() {  # chấp nhận làm tròn xuống hoặc làm tròn thường
  local got lo hi
  got="$(ans q8.txt | grep -oE '[0-9]+' | head -n 1)"
  read -r lo hi < <(awk '$1 == "INFO" && $4 == "checkout" { split($7, a, "="); s += a[2]; n++ }
    END { if (n) printf "%d %d\n", int(s / n), int(s / n + 0.5) }' "$(_P)")
  [[ -n "$got" && -n "$lo" ]] && [[ "$got" == "$lo" || "$got" == "$hi" ]]
}

_q10_ok() {
  local f="$ANS_DIR/app-share.log" exp
  [[ -f "$f" ]] || return 1
  _gen_app_log | cmp -s - "$(_P)" || return 1   # file gốc phải còn nguyên
  exp="$(sed -E -e 's/token=[^ ]+/token=***/g' \
    -e 's/[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]+/[email]/g' "$(_P)")"
  grep -q '@' "$f" && return 1
  _same "$(cat "$f")" "$exp"
}

_q11_exp() {
  awk -F, '{ gsub(/\r/, ""); if ($0 ~ /^#/ || NR <= 2) next
             for (i = 1; i <= NF; i++) { gsub(/^ +| +$/, "", $i); $i = tolower($i) }
             if ($4 == "failed") c[$2]++ }
           END { for (k in c) print c[k] "\t" k }' "$LAB_DIR/bao-cao/don-hang.csv" \
    | sort -k1,1nr | head -n 1 | cut -f2
}

do_check() {
  check "Câu 1 [c3-b1]: Tách kết quả và nối thêm lỗi vào su-co.log" \
    "Ôn lại c3-b1 (> cho stdout, 2>> để NỐI stderr, chạy đúng một lần)" \
    _q1_ok

  check "Câu 2 [c3-b1 + c3-b2]: Chép các log lưu trữ có FATAL vào answers/fatal/" \
    "Ôn lại c3-b2 (grep -l) và c3-b1 (xargs, tên file có dấu cách)" \
    _q2_ok

  check "Câu 3 [c3-b2]: Danh sách mã lỗi khác nhau trong app.log" \
    "Ôn lại c3-b2 (grep -Eo, khớp nguyên từ, sort -u)" \
    ans_set_eq ma-loi.txt "$(_codes)"

  check "Câu 4 [c3-b2]: Số dòng cần chú ý trong app.log" \
    "Ôn lại c3-b2 (grep -v, -c, neo ^, nhiều lựa chọn với |)" \
    ans_num q4.txt "$(awk '!/^(INFO|DEBUG|#)/ && NF' "$(_P)" | awk 'END { print NR }')"

  check "Câu 5 [c3-b3]: Phân bố mã trạng thái, nhiều nhất ở trên" \
    "Ôn lại c3-b3 (cut cột 9, sort | uniq -c | sort -nr)" \
    _q5_ok

  check "Câu 6 [c3-b3]: Số đường dẫn khác nhau (bỏ phần ?tham-số)" \
    "Ôn lại c3-b3 (cut hai lần với hai dấu phân cách, sort -u, wc -l)" \
    ans_num q6.txt "$(awk '{ split($7, a, "?"); print a[1] }' "$(_A)" | sort -u | awk 'END { print NR }')"

  check "Câu 7 [c3-b3 + c3-b4 + c3-b1]: Top 5 IP gặp lỗi 5xx, lưu bằng tee" \
    "Ôn lại c3-b4 (awk lọc theo số) và c3-b3 (công thức xếp hạng), c3-b1 (tee)" \
    _q7_ok

  check "Câu 8 [c3-b4]: Thời gian xử lý trung bình của checkout (dòng INFO)" \
    "Ôn lại c3-b4 (awk nhiều điều kiện, split, cộng dồn rồi chia trong END)" \
    _q8_ok

  check "Câu 9 [c3-b2 + c3-b4]: Số request lỗi 5xx trong khung 10:00–10:59" \
    "Ôn lại c3-b2 (lọc theo chuỗi thời gian) và c3-b4 (awk so sánh cột số)" \
    ans_num q9.txt "$(awk 'index($4, ":10:") == 13 && $9 >= 500' "$(_A)" | awk 'END { print NR }')"

  check "Câu 10 [c3-b4]: app-share.log đã che email và token, file gốc còn nguyên" \
    "Ôn lại c3-b4 (sed -E s///g, nhiều biểu thức -e, ghi ra file mới)" \
    _q10_ok

  check "Câu 11 [c3-b4 + c3-b3]: Thành phố có nhiều đơn thất bại nhất" \
    "Ôn lại c3-b3 (tr -d '\\r', tr hoa/thường) và c3-b4 (sed làm sạch, xoá dòng chú thích)" \
    ans_eq_ci q11.txt "$(_q11_exp)"

  check_bao_mat
}

# --- Phần B: điều tra auth.log (c3-b5) ---
setup_bao_mat() {
  awk 'BEGIN {
    H = "hs-web01"
    ev(300, "CRON[901]", "pam_unix(cron:session): session opened for user root(uid=0) by (uid=0)")
    ev(1800, "sshd[950]", "Accepted publickey for quantri from 10.20.0.8 port 50210 ssh2: ED25519 SHA256:mockQuanTri")
    na = split("root admin* oracle* test* root ubuntu* postgres* banhang", ua, " ")
    for (i = 0; i < 60; i++) try(9500 + i * 25, 2000 + i, ua[1 + i % na], "198.51.100.77", 40000 + i * 3)
    nb = split("root guest* ftpuser* pi*", ub, " ")
    for (i = 0; i < 24; i++) try(9000 + i * 20, 3000 + i, ub[1 + i % nb], "192.0.2.150", 51000 + i * 5)
    ev(9000 + 24 * 20, "sshd[3024]", "Connection closed by invalid user pi 192.0.2.150 port 51120 [preauth]")
    nc = split("banhang git* banhang deploy*", uc, " ")
    for (i = 0; i < 18; i++) try(10800 + i * 41, 4000 + i, uc[1 + i % nc], "198.51.100.140", 60000 + i * 7)
    t = 10800 + 18 * 41 + 30
    ev(t, "sshd[4100]", "Accepted password for banhang from 198.51.100.140 port 60200 ssh2")
    ev(t, "sshd[4100]", "pam_unix(sshd:session): session opened for user banhang(uid=1003) by (uid=0)")
    ev(t + 95, "sudo[4120]", "  banhang : TTY=pts/2 ; PWD=/home/banhang ; USER=root ; COMMAND=/usr/bin/cat /etc/shadow")
    ev(t + 400, "sshd[4100]", "pam_unix(sshd:session): session closed for user banhang")
    ev(29000, "sshd[5001]", "Failed password for thu.ha from 10.20.0.31 port 52001 ssh2")
    ev(29020, "sshd[5003]", "Accepted password for thu.ha from 10.20.0.31 port 52004 ssh2")
    ev(30000, "sshd[5100]", "Accepted publickey for quantri from 10.20.0.8 port 50388 ssh2: ED25519 SHA256:mockQuanTri")
  }
  function ev(t, p, m) {
    printf "%d\tDec 12 %02d:%02d:%02d %s %s: %s\n", t, int(t / 3600), int(t % 3600 / 60), t % 60, H, p, m
  }
  function try(t, pid, u, ip, port,   name) {
    name = u; sub(/\*$/, "", name)
    if (u ~ /\*$/) {
      ev(t, "sshd[" pid "]", "Invalid user " name " from " ip " port " port)
      ev(t + 1, "sshd[" pid "]", "Failed password for invalid user " name " from " ip " port " port " ssh2")
    } else {
      ev(t, "sshd[" pid "]", "Failed password for " name " from " ip " port " port " ssh2")
    }
  }' | sort -s -n -k1,1 | cut -f2- > "$LAB_DIR/logs/auth.log"
}

# --- Phần B: chấm điểm ---
check_bao_mat() {
  local log="$LAB_DIR/logs/auth.log" top exp
  top="$(awk '/Failed password/ { for (i = 1; i < NF; i++) if ($i == "from") print $(i + 1) }' "$log" \
    | sort | uniq -c | sort -k1,1nr | head -n 1 | awk '{ print $2 }')"
  exp="$(awk '/Failed password/ { for (i = 1; i < NF; i++) if ($i == "from") f[$(i + 1)]++ }
    /Accepted/ { for (i = 1; i < NF; i++) if ($i == "from") { ip = $(i + 1); u = $(i - 1) }
                 if (f[ip] >= 10 && !(ip in seen)) { seen[ip] = 1; print ip, u, $3 } }' "$log")"

  check "Câu 12 [c3-b5]: Các username không tồn tại đã bị thử" \
    "Ôn lại c3-b5 (dòng 'invalid user', lấy từ ngay sau chữ user, sort -u)" \
    ans_set_eq invalid-users.txt "$(awk '{ for (i = 2; i < NF; i++) if ($(i - 1) ~ /^[Ii]nvalid$/ && $i == "user") print $(i + 1) }' "$log" | sort -u)"

  check "Câu 13 [c3-b5 + c3-b3]: IP có nhiều lần đăng nhập thất bại nhất" \
    "Ôn lại c3-b5 (lấy từ sau 'from' trên dòng Failed password) và c3-b3 (xếp hạng)" \
    ans_eq q13.txt "$top"

  check "Câu 14 [c3-b5 + c3-b4]: IP brute-force đã vào được: IP, user, giờ" \
    "Ôn lại c3-b5 (Accepted sau chuỗi Failed) và c3-b4 (awk đếm theo mảng, in nhiều cột)" \
    _same "$(ans xam-nhap.txt | tr -s ' \t' ' ')" "$exp"
}

lab_main "$@"
