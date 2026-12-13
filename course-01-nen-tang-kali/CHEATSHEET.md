# Cheatsheet · Course 1: Nền tảng Kali & Terminal

> Tổng hợp nhanh 6 bài (`c1-b1` → `c1-b6`) — tra cứu khi làm lab hoặc kiểm tra.

---

## 1. Thông tin máy & Tra cứu (`c1-b1`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `whoami` / `id` | User hiện tại / UID, GID, nhóm | `$` là user thường, `#` là root |
| `uname -r` / `uname -a` | Phiên bản kernel / toàn bộ kernel | Soi lỗ hổng leo thang đặc quyền |
| `cat /etc/os-release` | Tên & phiên bản Kali (`VERSION_ID`) | |
| `echo $SHELL` | Shell mặc định | Kali dùng `zsh` |
| `man <lệnh>` | Sách hướng dẫn đầy đủ | `/từ` để tìm, `n` tiếp, `g` lên đầu, `q` thoát |
| `<lệnh> --help` | Xem nhanh tuỳ chọn | Có thể nối `\| grep -i từ` |
| `type -a <lệnh>` | Phân biệt **builtin**, **alias**, hay file | |
| `which -p <lệnh>` | Đường dẫn file chạy thật | `-p` để bỏ qua alias trên `zsh` |
| `Ctrl+R` / `Ctrl+C` | Tìm lệnh cũ / Dừng lệnh đang chạy | `Tab` tự điền tên lệnh/file |

---

## 2. Cây thư mục & Điều hướng (`c1-b2`)

```text
/
├── etc/          ← Cấu hình hệ thống (passwd, sshd_config, crontab...)
├── var/log/      ← Nhật ký hệ thống & dịch vụ
├── home/<user>/  ← Dữ liệu cá nhân (~)
├── tmp/, dev/shm ← Tạm, ai cũng ghi được (hay bị giấu tool/file ẩn)
├── opt/          ← Phần mềm cài thêm
└── usr/bin/      ← Lệnh thường dùng · /usr/share/wordlists/ (rockyou...)
```

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `pwd` | Đường dẫn tuyệt đối đang đứng | Bắt đầu bằng `/` |
| `cd ..` / `cd -` / `cd ~` | Lên 1 cấp / Quay lại chỗ cũ / Về home | `.` = hiện tại, `..` = cha |
| `ls -la` | Liệt kê chi tiết **cả file ẩn** (`.`) | Điều tra luôn dùng `-la` |
| `ls -A` | Hiện file ẩn nhưng bỏ `.` và `..` | Dễ đếm số mục |
| `ls -lhS` / `ls -lt` | Sắp theo dung lượng / thời gian sửa mới nhất | |
| `ls -laR` | Liệt kê đệ quy cả thư mục con & file ẩn | |

---

## 3. Thao tác file & Thư mục (`c1-b3`)

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `touch <file>` | Tạo file rỗng | `touch notes.txt` |
| `mkdir -p` | Tạo nhiều cấp & bung `{...}` | `mkdir -p a/{b,c/{d,e}}` *(viết liền, không dấu cách)* |
| `cp` / `cp -r` / `cp -p` | Sao chép file / thư mục / **giữ nguyên thời gian** | `cp -rp goc/ dich/` |
| `mv` / `mv -i` | Di chuyển hoặc **đổi tên** | `mv old.txt dir/new.txt` |
| `rm` / `rm -r` / `rm -i` | Xoá file / thư mục / hỏi trước | Luôn `ls <mẫu>` trước khi `rm`! |
| `ln -s <ĐÍCH> <LINK>` | Tạo symlink (lối tắt) | Đích trước, tên link sau (`readlink -f` xem đích thật) |

**Wildcard:** `*` (mọi chuỗi, *không* khớp file ẩn) · `?` (đúng **1** ký tự) · `[0-9]` (1 ký tự trong khoảng).

---

## 4. Đọc, So sánh & Xác minh file (`c1-b4`)

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `cat -n` / `less` | In toàn bộ kèm số dòng / Xem từng trang | `less log.txt` (`q` thoát) |
| `head -n X` / `tail -n X` | X dòng đầu / X dòng cuối | `tail -f app.log` (theo dõi trực tiếp) |
| `wc -l < <file>` | Đếm số dòng (chỉ in con số) | `wc -l < access.log` |
| `file <file>` | Xem **loại file thật** (đọc magic bytes) | `file tai-lieu/*` |
| `xxd <file> \| head` | Xem byte thô dạng hex | PDF: `%PDF`, PNG: `.PNG`, ZIP: `PK`, ELF: `.ELF` |
| `strings <file>` | Moi chữ đọc được từ file nhị phân | `strings app.bin \| grep -i http` |
| `diff` / `diff -u` / `diff -i` | So sánh 2 file (`-i` bỏ qua hoa/thường) | `<` là file 1, `>` là file 2 |
| `sha256sum <file>` | Tính hash SHA-256 | `sha256sum *.tar.gz \| grep "$(cat hash.txt)"` |

---

## 5. Tìm kiếm file & Nội dung (`c1-b5`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `find NƠI -name "*.php"` | Tìm theo tên *(bọc ngoặc kép, thấy cả file ẩn)* | `-iname` không phân biệt hoa/thường |
| `find ... -type f` / `-type d` | Chỉ lấy file / chỉ thư mục | |
| `find ... -size +1M` | Lớn hơn 1 MB (`k`, `M`, `G`) | Nhỏ hơn 1 MB dùng `-size -1024k` |
| `find ... -newer <file>` | Sửa **sau** thời điểm của file mốc | |
| `find ... -perm -o+w` | File mà người khác (other) ghi được | Thêm `2>/dev/null` để ẩn lỗi quyền |
| `find ... -printf '%f\n'` | Chỉ in **tên file** (bỏ đường dẫn) | `-exec lệnh {} \;` xử lý từng file |
| `find ... -delete` | Xoá kết quả tìm được | Luôn chạy không có `-delete` trước! |
| `grep -ril "từ" THƯ_MỤC` | Tìm chữ đệ quy (`-r`), không phân biệt hoa/thường (`-i`), chỉ tên file (`-l`) | Kết hợp `\| xargs -n1 basename` để bỏ đường dẫn |

---

## 6. Trình soạn thảo `nano` & `vim` (`c1-b6`)

| Thao tác | `nano` | `vim` *(bấm `Esc` về Normal trước)* |
|---|---|---|
| Mở file | `nano file` (`-l` hiện số dòng) | `vim file` |
| Chế độ gõ chữ | Gõ luôn | Bấm `i` (xong bấm `Esc` thoát Insert) |
| Lưu | `Ctrl+O` → `Enter` | `:w` → `Enter` |
| Thoát / Lưu & thoát | `Ctrl+X` | `:q` / `:wq` |
| Thoát **không lưu** | `Ctrl+X` → `N` | `Esc` → `:q!` → `Enter` |
| Hiện số dòng | `nano -l file` | `:set number` |
| Tìm chữ | `Ctrl+W` (`Alt+W` tìm tiếp) | `/từ` → `Enter` (`n` tới tiếp) |
| Thay thế tất cả | `Ctrl+\` → `A` | `:%s/cũ/mới/g` *(hoặc `#` thay `/`)* |
| Xoá dòng | `Ctrl+K` | `dd` · `:g/từ/d` (xoá mọi dòng có `từ`) |
| Hoàn tác | `Alt+U` | `u` |
| Về đầu / cuối file | `Alt+\` / `Alt+/` | `gg` / `G` (`o` chèn dòng mới bên dưới) |

**Đặt trình soạn thảo mặc định:** `echo 'export EDITOR=nano' >> ~/.zshrc && source ~/.zshrc`
