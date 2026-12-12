#!/usr/bin/env bash
# Lab c2-b3 — Chủ sở hữu và quyền đặc biệt
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c2-b3"
LAB_TITLE="Chủ sở hữu và quyền đặc biệt"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

SUSPECT_BIN="oldtool"

do_setup() {
  mkdir -p "$LAB_DIR/bin" "$LAB_DIR/shared" "$LAB_DIR/team"

  # Các binary mô phỏng (chỉ là file text, không chạy thật).
  for b in backup report oldtool normal1 normal2; do
    printf '#!/bin/sh\n# mo phong binary %s\n' "$b" > "$LAB_DIR/bin/$b"
    chmod 755 "$LAB_DIR/bin/$b"
  done

  # Hai file "bình thường" mang bit đặc biệt — có trong baseline.
  chmod u+s "$LAB_DIR/bin/backup"   # SUID hợp lệ
  chmod g+s "$LAB_DIR/bin/report"   # SGID hợp lệ
  # File LẠ mang SUID — không có trong baseline.
  chmod u+s "$LAB_DIR/bin/oldtool"

  cat > "$LAB_DIR/baseline.txt" <<'EOF'
# Danh sách file SUID/SGID được coi là bình thường trên máy này
bin/backup
bin/report
EOF

  printf 'du lieu nhi phan gia lap\n' > "$LAB_DIR/data.bin"
  chmod 777 "$LAB_DIR/shared"
  chmod 770 "$LAB_DIR/team"

  cat > "$LAB_DIR/README-LAB.txt" <<'EOF'
Lab c2-b3: cd vào thư mục này.
- Tìm file SUID/SGID lạ trong bin/ (so với baseline.txt).
- Sửa quyền shared/ và team/, đổi nhóm data.bin theo lab.md.
- Câu hỏi lý thuyết ghi vào answers/q2.txt và q6.txt; kết quả tìm kiếm ghi q1.txt.
EOF
}

_grp_is() {  # _grp_is PATH nhóm
  [[ -e "$1" ]] && [[ "$(stat -c '%G' "$1" 2>/dev/null)" == "$2" ]]
}

do_check() {
  check "Q1: Tên binary SUID/SGID lạ (ngoài baseline)" \
    "find bin -perm /6000 -type f, rồi đối chiếu baseline.txt" \
    ans_eq q1.txt "$SUSPECT_BIN"

  check "Q2: Lệnh find săn SUID toàn hệ thống" \
    "Cần có 'find', mẫu 4000, và -type f" \
    _q2_valid

  check "T3: shared có sticky bit (1777)" \
    "chmod 1777 shared" \
    perm_is "$LAB_DIR/shared" 1777

  check "T4: team có SGID (2770)" \
    "chmod 2770 team" \
    perm_is "$LAB_DIR/team" 2770

  check "T5: nhóm của data.bin là nhóm chính của bạn" \
    "chgrp \"\$(id -gn)\" data.bin" \
    _grp_is "$LAB_DIR/data.bin" "$(id -gn 2>/dev/null)"

  check "Q6: Giải thích rủi ro SUID-root (có nhắc 'root')" \
    "Binary chạy với quyền của chủ file (root) thay vì người gọi" \
    ans_has q6.txt 'root'
}

_q2_valid() {
  ans_has q2.txt 'find' && ans_has q2.txt '4000' && ans_has q2.txt '-type[[:space:]]+f'
}

lab_main "$@"
