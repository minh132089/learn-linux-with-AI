#!/usr/bin/env bash
# Lab c1-th — Tình huống Course 1 (3 tình huống, 9 câu chấm)
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c1-th"
LAB_TITLE="Tình huống Course 1"
LAB_PASS_PCT=80
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

TH1="$LAB_DIR/th1"
TH2="$LAB_DIR/th2"
TH3="$LAB_DIR/th3"

# =====================================================================
# TÌNH HUỐNG 1 — Đầy ổ đĩa (file ẩn lớn nhất nằm giữa các file vừa phải)
# =====================================================================

TH1_THU_PHAM="du-lieu/log/.tu-dong-giup.log"

# Các file .log vô hại khác trong hiện trường (không tính thủ phạm).
_th1_log_khac() {
  printf '%s\n' ung-dung.log he-thong.log bao-chi.log .lich-su.log
}

# Tạo file khoảng $1 byte, nội dung lặp lại cố định.
_th1_file_lon() {
  head -c "$1" /dev/zero | tr '\0' 'x' > "$2"
}

setup_th1() {
  mkdir -p "$TH1/du-lieu/log" "$TH1/du-lieu/anh" "$TH1/du-lieu/sao-luu" "$TH1/du-lieu/tai-lieu" "$TH1/cach-ly"

  # Thủ phạm: file ẩn, lớn nhất hiện trường.
  _th1_file_lon 2867200 "$TH1/$TH1_THU_PHAM"
  touch -d "2025-11-03 02:13" "$TH1/$TH1_THU_PHAM"

  # Nhiễu: log ứng dụng 220 dòng, log hệ thống 200 dòng, log báo chí, log ẩn.
  local i
  for i in $(seq 1 220); do
    printf '2025-11-02 %02d:%02d:%02d [INFO] don-hang ma=%d trang-thai=ok\n' \
      $((i % 24)) $((i % 60)) $((i % 60)) "$i"
  done > "$TH1/du-lieu/log/ung-dung.log"
  for i in $(seq 1 200); do
    printf '2025-11-02 %02d:%02d:%02d [NOTE] kiem-tra-dinh-ky lan=%d\n' \
      $((i % 24)) $((i % 60)) $((i % 60)) "$i"
  done > "$TH1/du-lieu/log/he-thong.log"
  printf '2025-11-02 23:59:01 [INFO] bao-cao tong-quy=12500000\n2025-11-03 00:00:02 [INFO] ket-thuc-ca\n' > "$TH1/du-lieu/log/bao-chi.log"
  for i in $(seq 1 150); do
    printf '2025-11-01 %02d:00:%02d [DEBUG] phien=%d\n' \
      $((i % 24)) $((i % 60)) "$i"
  done > "$TH1/du-lieu/log/.lich-su.log"
  touch -d "2025-11-01 08:30" "$TH1/du-lieu/log/.lich-su.log"

  # Nhiễu: ảnh sản phẩm, sao lưu, tài liệu.
  _th1_file_lon 409600 "$TH1/du-lieu/anh/san-pham-01.jpg"
  _th1_file_lon 348160 "$TH1/du-lieu/anh/san-pham-02.jpg"
  _th1_file_lon 460800 "$TH1/du-lieu/anh/san-pham-03.jpg"
  _th1_file_lon 921600 "$TH1/du-lieu/sao-luu/co-so-du-lieu.sql"
  _th1_file_lon 81920 "$TH1/du-lieu/sao-luu/nen-that-bai.sql.gz"
  _th1_file_lon 614400 "$TH1/du-lieu/tai-lieu/bao-cao-quy-1.pdf"
  _th1_file_lon 30720 "$TH1/du-lieu/tai-lieu/bang-gia.csv"
  printf 'Ghi chu: da nop bao cao quy 1; cho IT kiem tra log buoi toi.\n' > "$TH1/du-lieu/tai-lieu/ghi-chu.txt"
  touch -d "2025-11-02 18:00" "$TH1/du-lieu/tai-lieu/ghi-chu.txt"
}

# TH1.1 — đường dẫn thủ phạm (chấp nhận có "./" ở đầu).
_th1_kiem_tra_thu_pham() {
  local got
  got="$(ans th1-thu-pham.txt | head -n1 | sed 's|^\./||')"
  [[ -n "$got" && "$got" == "$TH1_THU_PHAM" ]]
}

# TH1.2 — thủ phạm đã chuyển vào cach-ly/, không còn ở chỗ cũ.
_th1_da_chuyen() {
  [[ -f "$TH1/cach-ly/.tu-dong-giup.log" && ! -e "$TH1/$TH1_THU_PHAM" ]]
}

# TH1.3 — số file .log khác (tính từ danh sách nhiễu cố định).
_th1_dem() {
  ans_num th1-dem-file.txt "$(_th1_log_khac | grep -c .)"
}

check_th1() {
  check "TH1.1 [c1-b2]: Đã chỉ ra thủ phạm chiếm chỗ" \
    "Ôn lại c1-b2 (liệt kê đủ mọi thứ, kể cả cái hay bị bỏ sót)" \
    _th1_kiem_tra_thu_pham
  check "TH1.2 [c1-b3]: Đã chuyển thủ phạm vào cach-ly/" \
    "Ôn lại c1-b3 (di chuyển file, giữ nguyên tên)" \
    _th1_da_chuyen
  check "TH1.3 [c1-b5]: Đã đếm đúng số file khác cùng đuôi" \
    "Ôn lại c1-b5 (tìm theo mẫu tên file, đừng bỏ sót)" \
    _th1_dem
}

# =====================================================================
# TÌNH HUỐNG 2 — Lưu đè file cấu hình (4 bản sao, chỉ một bản đúng)
# =====================================================================

TH2_BAN_DUNG="ban-sao-3.conf"

_th2_conf_goc() {
  cat <<'CONF'
# dich-vu.conf - cau hinh he thong ban hang
ten_dich_vu=cua-hang-an-tam
cong=8080
che_do=san
gioi_han_ket_noi=100
nhat_ky=bat
CONF
}

_th2_conf_hong() {
  cat <<'CONF'
# dich-vu.conf - cau hinh he thong ban hang
ten_dich_vu=cua-hang-an-tam
cong=80
che_do=thu
gioi_han_ket_noi=100
nhat_ky=tat
CONF
}

setup_th2() {
  mkdir -p "$TH2/sao-luu" "$TH2/giam-sat"

  # File cấu hình hiện tại: bị sửa sai 3 dòng.
  _th2_conf_hong > "$TH2/dich-vu.conf"
  touch -d "2025-11-03 09:05" "$TH2/dich-vu.conf"

  # Bản sao lưu: chỉ ban-sao-3 là bản đúng (trùng hash trong sổ bàn giao).
  _th2_conf_goc > "$TH2/sao-luu/ban-sao-3.conf"
  cat <<'CONF' > "$TH2/sao-luu/ban-sao-1.conf"
# dich-vu.conf - ban cu 30/10
ten_dich_vu=cua-hang-an-tam
cong=8080
che_do=ngung
gioi_han_ket_noi=50
nhat_ky=tat
CONF
  cat <<'CONF' > "$TH2/sao-luu/ban-sao-2.conf"
# dich-vu.conf - ban truoc khi nang cap
ten_dich_vu=cua-hang-moi
cong=8080
che_do=san
gioi_han_ket_noi=100
nhat_ky=bat
CONF
  {
    printf '# dich-vu.conf - ban sao thu cong, dung de doi chieu\n'
    _th2_conf_goc
  } > "$TH2/sao-luu/ban-sao-4.conf"
  touch -d "2025-11-01 03:10" "$TH2/sao-luu/ban-sao-1.conf"
  touch -d "2025-11-01 21:15" "$TH2/sao-luu/ban-sao-2.conf"
  touch -d "2025-11-02 22:40" "$TH2/sao-luu/ban-sao-3.conf"
  touch -d "2025-11-02 23:59" "$TH2/sao-luu/ban-sao-4.conf"

  # Hệ giám sát lưu lại cấu hình đang chạy lúc xảy ra sự cố.
  cp "$TH2/dich-vu.conf" "$TH2/giam-sat/cau-hinh-dang-chay.conf"
  touch -d "2025-11-03 09:05" "$TH2/giam-sat/cau-hinh-dang-chay.conf"

  # Sổ bàn giao: ghi hash sha256 của bản đúng.
  {
    printf 'SO BAN GIAO CA - HE THONG cua-hang-an-tam\n'
    printf 'Ngay 2025-11-02, nguoi ban giao: cuanhang1\n\n'
    printf 'Ma hash sha256 cua file cau hinh DUNG (dich-vu.conf):\n'
    _th2_conf_goc | sha256sum | cut -d' ' -f1
    printf '\nGhi chu: chi ban sao nao trung ma hash nay moi duoc khoi phuc.\n'
    printf 'Khong duoc dung ban sao theo do moi tao hay ket qua sao luu gan nhat.\n'
  } > "$TH2/so-giao-nhan.txt"
  touch -d "2025-11-02 23:59" "$TH2/so-giao-nhan.txt"
}

# TH2.2 — dich-vu.conf trùng nội dung bản gốc.
_th2_da_khoi_phuc() {
  [[ -f "$TH2/dich-vu.conf" && "$(cat "$TH2/dich-vu.conf")" == "$(_th2_conf_goc)" ]]
}

# TH2.3 — các dòng bị sửa sai (có ở bản hỏng, không có ở bản đúng).
_th2_kiem_tra_dong_sai() {
  local exp
  exp="$(comm -13 <(printf '%s\n' "$(_th2_conf_goc)" | LC_ALL=C sort) <(printf '%s\n' "$(_th2_conf_hong)" | LC_ALL=C sort))"
  ans_set_eq th2-dong-sai.txt "$exp"
}

check_th2() {
  check "TH2.1 [c1-b4]: Đã tìm ra bản sao lưu đúng theo sổ bàn giao" \
    "Ôn lại c1-b4 (tính hash, đối chiếu với bản ghi)" \
    ans_eq th2-ban-sao.txt "$TH2_BAN_DUNG"
  check "TH2.2 [c1-b3]: Đã khôi phục file cấu hình đúng" \
    "Ôn lại c1-b3 (sao chép bản đúng đè lên file hỏng)" \
    _th2_da_khoi_phuc
  check "TH2.3 [c1-b4]: Đã liệt kê các dòng bị sửa sai" \
    "Ôn lại c1-b4 (so hai phiên bản của file)" \
    _th2_kiem_tra_dong_sai
}

# =====================================================================
# TÌNH HUỐNG 3 — Ảnh .jpg giả (một file có chứa địa chỉ web bên trong)
# =====================================================================

_th3_url() {
  printf '%s\n' 'http://khuyen-mai.cua-hang-an-tam.example/tai-anh-moi'
}

# Danh sách file giả (đường dẫn tính từ th3/).
_th3_gia_mao() {
  printf '%s\n' anh/khuyen-mai.jpg anh/banner-chinh.jpg anh/logo-thuong-hieu.jpg
}

# Tạo file bắt đầu bằng dãy byte $1 (hex), đệm thêm $2 byte 'x'.
_th3_file() {
  { printf "$1"; head -c "$2" /dev/zero | tr '\0' 'x'; } > "$3"
}

setup_th3() {
  mkdir -p "$TH3/anh" "$TH3/can-xem"

  # JPEG thật (magic ff d8 ff).
  _th3_file '\xff\xd8\xff\xe0' 409600 "$TH3/anh/san-pham-01.jpg"
  _th3_file '\xff\xd8\xff\xe0' 348160 "$TH3/anh/san-pham-02.jpg"
  _th3_file '\xff\xd8\xff\xe0' 460800 "$TH3/anh/san-pham-03.jpg"

  # Giả: file nén có chứa địa chỉ web bên trong.
  {
    printf '\x50\x4b\x03\x04'
    head -c 2048 /dev/zero | tr '\0' 'x'
    printf '\n%s\n' "$(_th3_url)"
  } > "$TH3/anh/khuyen-mai.jpg"

  # Giả: script vô hại đội lốt ảnh.
  {
    printf '#!/bin/bash\n'
    printf 'echo "file nay chi la van ban, khong phai anh that"\n'
    head -c 1024 /dev/zero | tr '\0' 'x'
  } > "$TH3/anh/banner-chinh.jpg"

  # Giả: ảnh PNG nhưng đuôi ghi .jpg.
  _th3_file '\x89\x50\x4e\x47\x0d\x0a\x1a\x0a' 307200 "$TH3/anh/logo-thuong-hieu.jpg"

  # Nhiễu: ghi chú của bộ phận ảnh.
  printf 'Ghi chu bo phan anh:\n- Bo anh tai tu trang khuyen mai, chua kiem tra\n- Doi ten file theo ngay tai xuong\n' > "$TH3/anh/ghi-chu-anh.txt"

  touch -d "2025-11-02 20:10" "$TH3/anh/ghi-chu-anh.txt"
  touch -d "2025-11-02 20:15" "$TH3/anh/khuyen-mai.jpg"
  touch -d "2025-11-02 20:15" "$TH3/anh/banner-chinh.jpg"
  touch -d "2025-11-02 20:16" "$TH3/anh/logo-thuong-hieu.jpg"
}

# TH3.1 — danh sách file giả.
_th3_kiem_tra_danh_sach() {
  ans_set_eq th3-danh-sach.txt "$(_th3_gia_mao)"
}

# TH3.2 — ảnh giả đã chuyển vào can-xem/, ảnh thật không bị đụng.
_th3_da_chuyen() {
  local f
  for f in $(_th3_gia_mao); do
    [[ -f "$TH3/can-xem/${f#anh/}" && ! -e "$TH3/$f" ]] || return 1
  done
  [[ -f "$TH3/anh/san-pham-01.jpg" && -f "$TH3/anh/san-pham-02.jpg" && -f "$TH3/anh/san-pham-03.jpg" ]]
}

check_th3() {
  check "TH3.1 [c1-b4]: Đã liệt kê file .jpg không phải ảnh JPEG" \
    "Ôn lại c1-b4 (đuôi file không nói lên bản chất, hãy xem thật từng file)" \
    _th3_kiem_tra_danh_sach
  check "TH3.2 [c1-b3]: Đã chuyển ảnh giả sang can-xem/" \
    "Ôn lại c1-b3 (di chuyển từng file, ảnh thật giữ nguyên chỗ cũ)" \
    _th3_da_chuyen
  check "TH3.3 [c1-b4]: Đã tìm ra địa chỉ web nằm trong file nghi ngờ" \
    "Ôn lại c1-b4 (moi phần chữ đọc được từ file không phải văn bản)" \
    ans_eq th3-dia-chi-web.txt "$(_th3_url)"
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
