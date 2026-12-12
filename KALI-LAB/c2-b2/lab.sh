#!/usr/bin/env bash
# Lab c2-b2 — Quyền file cơ bản
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c2-b2"
LAB_TITLE="Quyền file cơ bản"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

do_setup() {
  # Tạo các file/thư mục với quyền "lộn xộn" ban đầu để học viên sửa lại.
  touch "$LAB_DIR/id_rsa";      chmod 644 "$LAB_DIR/id_rsa"
  touch "$LAB_DIR/public.txt";  chmod 600 "$LAB_DIR/public.txt"
  touch "$LAB_DIR/deploy.sh";   chmod 644 "$LAB_DIR/deploy.sh"
  mkdir -p "$LAB_DIR/private_dir"; chmod 755 "$LAB_DIR/private_dir"
  mkdir -p "$LAB_DIR/team_dir";    chmod 755 "$LAB_DIR/team_dir"
  touch "$LAB_DIR/report.csv";  chmod 640 "$LAB_DIR/report.csv"

  printf 'khoa-ssh-gia-lap, dat quyen 600\n' > "$LAB_DIR/id_rsa"
  printf 'noi dung cong khai\n' > "$LAB_DIR/public.txt"
  printf '#!/bin/bash\necho "trien khai..."\n' > "$LAB_DIR/deploy.sh"
  printf 'ngay,doanh_thu\n2026-01-01,100\n' > "$LAB_DIR/report.csv"

  cat > "$LAB_DIR/README-LAB.txt" <<'EOF'
Lab c2-b2: cd vào thư mục này và sửa quyền các file/thư mục theo lab.md.
Câu hỏi lý thuyết (umask) ghi vào answers/q1.txt.
Kiểm tra quyền: stat -c '%a %n' id_rsa public.txt deploy.sh report.csv private_dir team_dir
EOF
}

do_check() {
  check "Q1: Quyền mặc định của file mới với umask 022" \
    "File mới = 666 − umask" \
    ans_num q1.txt 644

  check "T2: id_rsa có quyền 600" \
    "chmod 600 id_rsa" \
    perm_is "$LAB_DIR/id_rsa" 600

  check "T3: public.txt có quyền 644" \
    "chmod 644 public.txt" \
    perm_is "$LAB_DIR/public.txt" 644

  check "T4: deploy.sh có quyền 750" \
    "chmod 750 deploy.sh" \
    perm_is "$LAB_DIR/deploy.sh" 750

  check "T5: private_dir có quyền 700" \
    "chmod 700 private_dir" \
    perm_is "$LAB_DIR/private_dir" 700

  check "T6: team_dir có quyền 770" \
    "chmod 770 team_dir" \
    perm_is "$LAB_DIR/team_dir" 770

  check "T7: report.csv có quyền 660 (dùng chmod ký hiệu)" \
    "chmod g+w,o-rwx report.csv" \
    perm_is "$LAB_DIR/report.csv" 660
}

lab_main "$@"
