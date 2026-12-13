# Cheatsheet · Course 2: Người dùng, quyền & kiểm soát truy cập

> Tổng hợp nhanh 6 bài (`c2-b1` → `c2-b6`) — tra cứu khi làm lab hoặc audit quyền.

---

## 1. Người dùng & Nhóm (`c2-b1`)

| File / Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `/etc/passwd` | Danh sách user (7 trường cách nhau bằng `:`) | `tên:x:UID:GID:mô-tả:home:shell` |
| `/etc/group` | Danh sách nhóm | `tên:x:GID:thành-viên` |
| `id` / `id -nG` | Xem UID, GID, mọi nhóm của mình | UID `0` = **root** (có 2 dòng UID 0 = bất thường!) |
| `getent passwd <user>` | Tra thông tin user | `getent group sudo` tra nhóm |
| `sudo useradd -m -s /bin/bash bob` | Tạo user mới (`-m` tạo home) | `sudo userdel -r bob` xoá user + home |
| `sudo groupadd devs` | Tạo nhóm mới | |
| `sudo usermod -aG devs bob` | Thêm user vào nhóm | **Luôn có `-a`** (*append*), thiếu `-a` là đá khỏi nhóm cũ! |
| `grep -E ':(/bin/bash\|/bin/sh\|/usr/bin/zsh)$' /etc/passwd` | Lọc user có shell đăng nhập thật | |

---

## 2. Quyền file cơ bản (`c2-b2`)

**Chuỗi quyền:** `- rwx r-x r--` = `[loại] [Owner] [Group] [Others]` (`r=4`, `w=2`, `x=1`).

| Quyền | Trên **File** | Trên **Thư mục** |
|---|---|---|
| `r` (4) | Đọc nội dung | Liệt kê tên file bên trong (`ls`) |
| `w` (2) | Sửa nội dung | Tạo / xoá / đổi tên file bên trong |
| `x` (1) | Chạy như chương trình | **Đi vào được** (`cd`) & truy cập file con |

| Số chuẩn | Ý nghĩa hay gặp | Lệnh ví dụ |
|---|---|---|
| `600` | Chỉ chủ đọc/ghi — **khoá SSH, file bí mật** | `chmod 600 ~/.ssh/id_ed25519` |
| `644` | Chủ ghi, mọi người đọc — tài liệu công khai | `chmod 644 notes.txt` |
| `700` | Chỉ chủ toàn quyền — thư mục riêng | `chmod 700 ~/.ssh` |
| `755` | Chủ toàn quyền, mọi người đọc & chạy | `chmod 755 script.sh` |
| Ký hiệu | Thêm/bớt từng phần | `chmod g+w,o-rwx file` |
| `umask` | Quyền bị **trừ đi** khi tạo mới | File = `666 - umask`, Thư mục = `777 - umask` |

---

## 3. Chủ sở hữu & Quyền đặc biệt (`c2-b3`)

| Lệnh / Bit | Giá trị | Tác dụng & Góc bảo mật |
|---|---|---|
| `sudo chown bob:devs file` | | Đổi chủ (`bob`) và nhóm (`devs`) · `chgrp devs file` đổi nhóm |
| **SUID** (`chmod u+s` / `4xxx`) | `4` | Chạy file với **quyền chủ file** (`-rwsr-xr-x`). Binary SUID-root lạ = đường leo thang đặc quyền! |
| **SGID** (`chmod g+s` / `2xxx`) | `2` | Chạy với quyền nhóm; trên thư mục thì file mới **kế thừa nhóm** (`-rwxr-sr-x`) |
| **Sticky bit** (`chmod +t` / `1xxx`) | `1` | Trên thư mục dùng chung (như `/tmp`), **chỉ chủ file** mới xoá được file của mình (`drwxrwxrwt`) |
| `find / -perm /6000 -type f 2>/dev/null` | | **Săn mọi file SUID / SGID** trên toàn máy (`-4000` chỉ SUID, `-2000` chỉ SGID) |

---

## 4. `sudo` & Đặc quyền (`c2-b4`)

| Lệnh / Khái niệm | Tác dụng | Ghi chú |
|---|---|---|
| `su -` vs `sudo <lệnh>` | Chuyển hẳn sang root vs Chạy **1 lệnh** bằng root | `sudo` an toàn hơn, có log lại |
| `sudo -l` | Xem mình **được phép chạy gì** qua `sudo` | Bước đầu tiên khi kiểm tra leo thang đặc quyền! |
| `sudo visudo` | Sửa `/etc/sudoers` an toàn (kiểm cú pháp trước khi lưu) | `sudo visudo -cf file` kiểm tra một file sudoers |
| Cấu trúc rule | `user HOST=(runas) COMMAND` | Vd: `bob ALL=(root) /usr/bin/systemctl restart nginx` |
| **Nguy hiểm kinh điển** | `NOPASSWD: ALL`, hoặc cho chạy `vim`, `less`, `find`, `nano` bằng `sudo` | Có thể thoát ra shell root (**GTFOBins**) |

---

## 5. Mật khẩu & Hash (`c2-b5`)

| File / Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `/etc/shadow` | Lưu hash mật khẩu (chỉ `root` đọc được) | `!` hoặc `*` ở cột 2 = tài khoản bị khoá |
| Tiền tố hash | `$1$` (MD5-crypt, **yếu**) · `$5$` (SHA-256) · `$6$` (SHA-512) · `$y$` (**yescrypt**, mặc định Kali mới) | `$2a$`/`$2b$` = bcrypt |
| `openssl passwd -6 pw` | Tự tạo hash SHA-512-crypt | Thêm `-salt S` để tạo hash lặp lại được |
| `john --wordlist=w h` | Kiểm tra mật khẩu yếu bằng từ điển | Wordlist Kali: `/usr/share/wordlists/rockyou.txt` |
| `john --show h` | Xem các mật khẩu đã phá được (lưu trong `john.pot`) | |
| `chage -l <user>` | Xem hạn đổi mật khẩu | |

---

## 6. Biến môi trường & `PATH` (`c2-b6`)

| Lệnh | Tác dụng | Ví dụ & Lưu ý |
|---|---|---|
| `env` / `printenv VAR` | Xem biến môi trường | `printenv PATH` |
| `export VAR=val` | Đưa biến vào môi trường (tiến trình con thấy được) | Không có dấu cách quanh `=`! `unset VAR` để xoá |
| `echo "$PATH" \| tr ':' '\n'` | Xem từng thư mục tìm lệnh trong `PATH` | Thứ tự từ trên xuống dưới |
| Thêm vào `PATH` an toàn | Giữ nguyên `$PATH` cũ | `export PATH="$PATH:$HOME/tools"` |
| Lưu lâu dài (Kali) | Ghi cuối `~/.zshrc` rồi nạp lại | `echo 'export ...' >> ~/.zshrc && source ~/.zshrc` |
| `tr '\0' '\n' < /proc/<pid>/environ` | Xem biến môi trường của tiến trình đang chạy | Kiểm tra bí mật (API key, password) bị lộ qua env |
| **PATH hijacking** | Script quyền cao (root/cron/SUID) gọi lệnh **không kèm đường dẫn tuyệt đối** | Nếu `PATH` có thư mục ghi được (`777` hoặc `.`), hacker đặt file giả cùng tên để chiếm quyền |
