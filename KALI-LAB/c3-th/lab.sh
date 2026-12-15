#!/usr/bin/env bash
# Lab c3-th — Tình huống Course 3 (3 tình huống, 9 câu chấm)
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c3-th"
LAB_TITLE="Tình huống Course 3"
LAB_PASS_PCT=80
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

TH1="$LAB_DIR/th1"
TH2="$LAB_DIR/th2"
TH3="$LAB_DIR/th3"

# =====================================================================
# TÌNH HUỐNG 1 — Lỗi thanh toán (log web có nhiều mã 5xx nhất)
# =====================================================================

# Log truy cập 378 dòng, dữ liệu cố định (không ngẫu nhiên).
_th1_log() {
  local i ip path status
  # 350 dòng request bình thường (mỗi 50 dòng một dòng 404)
  for i in $(seq 1 350); do
    ip="10.20.$((i % 7 + 1)).$((i * 3 % 200 + 10))"
    case $((i % 5)) in
      0) path="/san-pham";;
      1) path="/trang-chu";;
      2) path="/tim-kiem";;
      3) path="/dang-nhap";;
      4) path="/gio-hang";;
    esac
    status=200
    ((i % 50 == 0)) && status=404
    printf '%s - - [03/Nov/2025:%02d:%02d:%02d +0700] "GET %s HTTP/1.1" %s 1024 "-" "Mozilla/5.0"\n' \
      "$ip" $((i % 24)) $((i % 60)) $((i * 7 % 60)) "$path" "$status"
  done
  # 10 dòng bình thường (200) trên đường dẫn thanh toán — để phân biệt
  # "đường dẫn đông" với "đường dẫn nhiều lỗi"
  for i in $(seq 1 10); do
    printf '192.0.2.%d - - [03/Nov/2025:10:%02d:00 +0700] "GET /api-thanh-toan HTTP/1.1" 200 512 "-" "Mozilla/5.0"\n' \
      $((i % 5 + 1)) "$i"
  done
  # 15 dòng lỗi 5xx trên /api-thanh-toan, từ 5 IP khác nhau (mỗi IP 3 dòng)
  for i in $(seq 1 15); do
    case $((i % 3)) in
      0) status=500;;
      1) status=502;;
      2) status=503;;
    esac
    printf '192.0.2.%d - - [03/Nov/2025:%02d:%02d:%02d +0700] "POST /api-thanh-toan HTTP/1.1" %s 128 "-" "Mozilla/5.0"\n' \
      $((i % 5 + 11)) $((i + 8)) $((i * 4 % 60)) $((i * 7 % 60)) "$status"
  done
  # Nhiễu: vài dòng 5xx lẻ tẻ trên đường dẫn khác (ít hơn đường dẫn thanh toán)
  printf '10.20.9.9 - - [03/Nov/2025:11:02:11 +0700] "GET /tim-kiem HTTP/1.1" 500 64 "-" "Mozilla/5.0"\n'
  printf '10.20.9.8 - - [03/Nov/2025:11:05:40 +0700] "GET /tim-kiem HTTP/1.1" 500 64 "-" "Mozilla/5.0"\n'
  printf '10.20.9.7 - - [03/Nov/2025:11:09:03 +0700] "GET /san-pham HTTP/1.1" 503 64 "-" "Mozilla/5.0"\n'
}

setup_th1() {
  mkdir -p "$TH1"
  _th1_log > "$TH1/access.log"
  touch -d "2025-11-03 21:30" "$TH1/access.log"
}

# TH1.1 — đường dẫn có nhiều dòng lỗi 5xx nhất (tính từ log lúc chấm).
_th1_duong_dan() {
  printf '%s\n' "$(_th1_log)" | awk '$9 ~ /^5/ { print $7 }' | LC_ALL=C sort | uniq -c | LC_ALL=C sort -nr | head -n1 | awk '{ print $2 }'
}

# TH1.2 — số IP khác nhau trên các dòng lỗi của đường dẫn đó.
_th1_so_ip() {
  printf '%s\n' "$(_th1_log)" | awk -v p="$(_th1_duong_dan)" '$7 == p && $9 ~ /^5/ { print $1 }' | LC_ALL=C sort -u | grep -c .
}

# TH1.3 — tập các dòng lỗi của đường dẫn đó (đối chiếu file người học tạo).
_th1_dong_loi() {
  printf '%s\n' "$(_th1_log)" | awk -v p="$(_th1_duong_dan)" '$7 == p && $9 ~ /^5/'
}

_th1_kiem_tra_file_loi() {
  local f="$TH1/cac-dong-loi.txt" exp
  [[ -f "$f" ]] || return 1
  exp="$(_th1_dong_loi)"
  [[ -n "$exp" ]] || return 1
  [[ -n "$(LC_ALL=C sort "$f")" && "$(LC_ALL=C sort "$f")" == "$(printf '%s\n' "$exp" | LC_ALL=C sort)" ]]
}

check_th1() {
  check "TH1.1 [c3-b3]: Đã chỉ ra đường dẫn trả lỗi 5xx nhiều nhất" \
    "Ôn lại c3-b3 (lấy cột, gom nhóm, đếm tần số rồi xếp giảm dần)" \
    ans_eq th1-duong-dan.txt "$(_th1_duong_dan)"
  check "TH1.2 [c3-b3]: Đã đếm đúng số IP khách khác nhau bị lỗi" \
    "Ôn lại c3-b3 (lọc đúng các dòng lỗi của đường dẫn đó rồi mới bỏ trùng, đếm)" \
    ans_num th1-so-ip.txt "$(_th1_so_ip)"
  check "TH1.3 [c3-b1]: Đã gom riêng các dòng lỗi vào file" \
    "Ôn lại c3-b1 (chuyển hướng kết quả lọc vào file) — file chỉ chứa các dòng lỗi, không thừa không thiếu" \
    _th1_kiem_tra_file_loi
}

# =====================================================================
# TÌNH HUỐNG 2 — Log gửi đối tác còn nguyên email và token
# =====================================================================

# Log ứng dụng 228 dòng: 220 dòng vô hại + 8 dòng chứa dữ liệu nhạy cảm.
_th2_log() {
  local i
  for i in $(seq 1 220); do
    case $((i % 4)) in
      0) printf '2025-11-03 %02d:%02d:%02d INFO kiem-tra-suc-khoe module=%d trang-thai=ok\n' \
           $((i % 24)) $((i % 60)) $((i * 7 % 60)) $((i % 9));;
      1) printf '2025-11-03 %02d:%02d:%02d DEBUG tai-lai-cache module=%d ket-qua=ok\n' \
           $((i % 24)) $((i % 60)) $((i * 3 % 60)) $((i % 5));;
      2) printf '2025-11-03 %02d:%02d:%02d WARN cham-hon-muc-tieu module=%d do-cham=%dms\n' \
           $((i % 24)) $((i % 60)) $((i % 60)) $((i % 7)) $((i * 11 % 900 + 100));;
      3) printf '2025-11-03 %02d:%02d:%02d ERROR ket-noi-may-chu-delay module=%d thu-lai=%d\n' \
           $((i % 24)) $((i % 60)) $((i * 5 % 60)) $((i % 6)) $((i % 4));;
    esac
  done
  printf '2025-11-03 09:12:44 INFO dang-nhap email=lan.nguyen@mail.example ip=10.20.1.5\n'
  printf '2025-11-03 09:12:58 WARN goi-api-doi-tac email=lan.nguyen@mail.example token=a1b2c3d4e5f60718\n'
  printf '2025-11-03 09:20:03 INFO dat-hang ma-don=DH0041 email=tuan.pham@shop.example\n'
  printf '2025-11-03 09:25:17 ERROR dong-ky-gio-hang email=mai.tran@mail.example token=ff00aa11bb22cc33\n'
  printf '2025-11-03 09:31:40 INFO doi-mat-khau email=mai.tran@mail.example\n'
  printf '2025-11-03 09:40:22 WARN goi-api-doi-tac email=tuan.pham@shop.example token=99887766aabbccdd\n'
  printf '2025-11-03 09:47:05 INFO dang-xuat email=hung.le@corp.example\n'
  printf '2025-11-03 09:52:33 ERROR goi-api-doi-tac-that-bai email=hung.le@corp.example token=a1b2c3d4e5f60718\n'
}

setup_th2() {
  mkdir -p "$TH2"
  _th2_log > "$TH2/ung-dung.log"
  touch -d "2025-11-03 09:55" "$TH2/ung-dung.log"
}

# Số email khác nhau (trích theo mẫu email → bỏ trùng → đếm).
_th2_so_email() {
  printf '%s\n' "$(_th2_log)" | grep -oE '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' | LC_ALL=C sort -u | grep -c .
}

# Số token khác nhau (giá trị sau token=).
_th2_so_token() {
  printf '%s\n' "$(_th2_log)" | grep -oE 'token=[^ ]+' | LC_ALL=C sort -u | grep -c .
}

# Bản log đã che: email → [EMAIL], token → [TOKEN], còn lại giữ nguyên.
_th2_log_da_che() {
  printf '%s\n' "$(_th2_log)" | sed -E 's/[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}/[EMAIL]/g; s/token=[^ ]+/token=[TOKEN]/g'
}

_th2_kiem_tra_da_che() {
  local f="$TH2/log-da-che.txt"
  [[ -f "$f" && "$(cat "$f")" == "$(_th2_log_da_che)" ]]
}

check_th2() {
  check "TH2.1 [c3-b2]: Đã đếm đúng số email khác nhau bị lộ" \
    "Ôn lại c3-b2 (trích mẫu email ra, bỏ trùng, rồi mới đếm)" \
    ans_num th2-so-email.txt "$(_th2_so_email)"
  check "TH2.2 [c3-b2]: Đã đếm đúng số token khác nhau bị lộ" \
    "Ôn lại c3-b2 (token trong log luôn viết dạng token= rồi tới chuỗi ký tự)" \
    ans_num th2-so-token.txt "$(_th2_so_token)"
  check "TH2.3 [c3-b4]: Bản log đã che đúng định dạng, dòng thường giữ nguyên" \
    "Ôn lại c3-b4 (thay thế hàng loạt theo mẫu — nhớ che đúng cả hai loại, giữ nguyên phần còn lại)" \
    _th2_kiem_tra_da_che
}

# =====================================================================
# TÌNH HUỐNG 3 — Doanh thu hai bảng không khớp (CSV trùng + dòng sai)
# =====================================================================

_th3_ban1() {
  local i
  printf 'ma_don,ngay,doanh_thu\n'
  for i in $(seq 1 30); do
    printf 'DH%04d,2025-11-%02d,%d\n' "$i" $(( i % 28 + 1 )) $(( (i * 137 + 25) * 1000 ))
  done
}

_th3_ban2() {
  local i
  printf 'ma_don,ngay,doanh_thu\n'
  for i in $(seq 31 55); do
    printf 'DH%04d,2025-11-%02d,%d\n' "$i" $(( (i - 28) % 28 + 1 )) $(( (i * 137 + 25) * 1000 ))
  done
  # Hai dòng trùng y hệt (giống đơn DH0031 và DH0040 ở trên)
  printf 'DH0031,2025-11-%02d,%d\n' 4 4272000
  printf 'DH0040,2025-11-%02d,%d\n' 13 5505000
  # Hai dòng sai: tiền không phải số nguyên dương
  printf 'DH0098,2025-11-15,khong-roi\n'
  printf 'DH0099,2025-11-16,-500000\n'
}

setup_th3() {
  mkdir -p "$TH3"
  _th3_ban1 > "$TH3/ban-1.csv"
  _th3_ban2 > "$TH3/ban-2.csv"
  touch -d "2025-11-03 14:50" "$TH3/ban-1.csv"
  touch -d "2025-11-03 15:02" "$TH3/ban-2.csv"
}

# TH3.1 — mã đơn xuất hiện từ 2 lần trở lên trong ban-2.csv.
_th3_ma_trung() {
  printf '%s\n' "$(_th3_ban2)" | tail -n +2 | cut -d, -f1 | LC_ALL=C sort | uniq -d
}

# TH3.2 — bảng sạch: gộp hai bảng, bỏ dòng sai, bỏ trùng, sắp theo mã đơn.
_th3_don_sach() {
  local body
  body="$( { printf '%s\n' "$(_th3_ban1)" | tail -n +2
             printf '%s\n' "$(_th3_ban2)" | tail -n +2; } \
      | awk -F, '$3 ~ /^[0-9]+$/ && $3 + 0 > 0 && !seen[$1]++ { print }' \
      | LC_ALL=C sort -t, -k1,1 )"
  printf 'ma_don,ngay,doanh_thu\n%s\n' "$body"
}

_th3_da_lam_sach() {
  [[ -f "$TH3/don-hang-sach.csv" && "$(cat "$TH3/don-hang-sach.csv")" == "$(_th3_don_sach)" ]]
}

# TH3.3 — tổng doanh thu của bảng sạch.
_th3_tong() {
  printf '%s\n' "$(_th3_don_sach)" | tail -n +2 | awk -F, '{ s += $3 } END { printf "%d\n", s }'
}

check_th3() {
  check "TH3.1 [c3-b3]: Đã chỉ ra mã đơn bị trùng trong bảng thứ hai" \
    "Ôn lại c3-b3 (sắp xếp rồi dùng công cụ báo dòng trùng)" \
    ans_set_eq th3-ma-trung.txt "$(_th3_ma_trung)"
  check "TH3.2 [c3-b4]: Đã tạo bảng sạch đúng định dạng" \
    "Ôn lại c3-b4 (lọc dòng theo điều kiện) và c3-b3 (bỏ trùng, sắp xếp)" \
    _th3_da_lam_sach
  check "TH3.3 [c3-b4]: Đã tính đúng tổng doanh thu" \
    "Ôn lại c3-b4 (cộng dồn theo cột rồi in ở cuối)" \
    ans_num th3-tong-tien.txt "$(_th3_tong)"
}

do_setup() {
  setup_th1
  setup_th2
  setup_th3
}

do_check() {
  check_th1
  check_th2
  check_th3
}

lab_main "$@"
