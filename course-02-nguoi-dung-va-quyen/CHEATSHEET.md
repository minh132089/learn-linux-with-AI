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

### 🧩 Một dòng `/etc/passwd`

**Khuôn:** `tên:x:UID:GID:mô-tả:thư-mục-home:shell`

Ví dụ mổ xẻ: `root:x:0:0:root:/root:/bin/bash`

| Mảnh | Nghĩa |
|---|---|
| `root:x:0:0:root:/root:/bin/bash` | Một dòng trong `/etc/passwd` — 7 trường ngăn nhau bằng dấu `:` |
| `root` | Tên đăng nhập |
| `x` | Cột mật khẩu — chữ `x` nghĩa là hash thật nằm ở `/etc/shadow` |
| `0` | UID — số `0` là root; `1`–`999` tài khoản hệ thống; `1000+` người dùng thật |
| `/root` | Thư mục home |
| `/bin/bash` | Shell đăng nhập — shell thật nghĩa là đăng nhập tương tác được |

**Đọc thành câu:** "Tài khoản root, mật khẩu ở shadow, UID 0, home là /root, shell là bash."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: xem thông tin chính mình
id
# Vừa: lấy toàn bộ tên user (cột 1) của hệ thống
cut -d: -f1 /etc/passwd
# Khó: đếm số tài khoản có shell đăng nhập thật
grep -E ':(/bin/bash|/bin/sh|/usr/bin/zsh)$' /etc/passwd | wc -l
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| Thấy nhiều dòng UID `0` mà bỏ qua | Soi kỹ mọi dòng có UID `0` | Bình thường chỉ có đúng một dòng UID 0 (root); thêm dòng nữa là dấu hiệu bị cài tài khoản cửa hậu |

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

### 🧩 Đọc chuỗi quyền `-rwxr-x---`

**Khuôn:** `[loại] [owner] [group] [others]`

Ví dụ mổ xẻ: `-rwxr-x---`

| Mảnh | Nghĩa |
|---|---|
| `-rwxr-x---` | Chuỗi 10 ký tự đầu của `ls -l` — tương đương quyền số `750` |
| `-` | Ký tự đầu: loại file (`-` file thường, `d` thư mục, `l` symlink) |
| `rwx` | Owner (chủ): đọc + sửa + chạy = 4+2+1 = `7` |
| `r-x` | Group (nhóm): đọc + chạy = 4+1 = `5` |
| `---` | Others (mọi người khác): không quyền nào = `0` |

**Đọc thành câu:** "File này chủ sở hữu toàn quyền, nhóm được đọc và chạy, còn mọi người khác không làm gì được."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: xem quyền một file
ls -l notes.txt
# Vừa: khoá SSH riêng chỉ mình chủ đọc/ghi được
chmod 600 id_rsa
# Khó: thêm quyền chạy cho chủ, bỏ quyền ghi của group và others
chmod u+x,go-w deploy.sh
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `chmod 644 id_rsa` | `chmod 600 id_rsa` | Khoá SSH để 644 thì cả máy đọc được, `ssh` từ chối dùng và báo UNPROTECTED PRIVATE KEY FILE |

---

## 3. Chủ sở hữu & Quyền đặc biệt (`c2-b3`)

| Lệnh / Bit | Giá trị | Tác dụng & Góc bảo mật |
|---|---|---|
| `sudo chown bob:devs file` | | Đổi chủ (`bob`) và nhóm (`devs`) · `chgrp devs file` đổi nhóm |
| **SUID** (`chmod u+s` / `4xxx`) | `4` | Chạy file với **quyền chủ file** (`-rwsr-xr-x`). Binary SUID-root lạ = đường leo thang đặc quyền! |
| **SGID** (`chmod g+s` / `2xxx`) | `2` | Chạy với quyền nhóm; trên thư mục thì file mới **kế thừa nhóm** (`-rwxr-sr-x`) |
| **Sticky bit** (`chmod +t` / `1xxx`) | `1` | Trên thư mục dùng chung (như `/tmp`), **chỉ chủ file** mới xoá được file của mình (`drwxrwxrwt`) |
| `find / -perm /6000 -type f 2>/dev/null` | | **Săn mọi file SUID / SGID** trên toàn máy (`-4000` chỉ SUID, `-2000` chỉ SGID) |

### 🧩 `find -perm` săn SUID

**Khuôn:** `find / -perm <CÓ-BIT> -type f 2>/dev/null`

Ví dụ mổ xẻ: `find / -perm -4000 -type f 2>/dev/null`

| Mảnh | Nghĩa |
|---|---|
| `find` | Lệnh tìm file |
| `/` | Quét từ gốc, đi khắp hệ thống |
| `-perm -4000` | Điều kiện quyền: có **ít nhất** bit SUID (số `4` đứng đầu trong `4000`) |
| `-type f` | Chỉ lấy file, bỏ thư mục |
| `2>/dev/null` | Giấu hàng loạt lỗi "Permission denied" khi quét toàn máy |

**Đọc thành câu:** "Liệt kê mọi file có bit SUID trên máy, đừng hiện lỗi quyền."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: mọi file có bit SUID
find / -perm -4000 -type f 2>/dev/null
# Vừa: mọi file có bit SGID
find / -perm -2000 -type f 2>/dev/null
# Khó: cả SUID lẫn SGID, kèm chi tiết từng file tìm được
find / -perm /6000 -type f -exec ls -l {} \; 2>/dev/null
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `find / -perm -4000` | `find / -perm -4000 -type f 2>/dev/null` | Không giấu lỗi quyền thì màn hình ngập "Permission denied", khó đọc kết quả thật |

---

## 4. `sudo` & Đặc quyền (`c2-b4`)

| Lệnh / Khái niệm | Tác dụng | Ghi chú |
|---|---|---|
| `su -` vs `sudo <lệnh>` | Chuyển hẳn sang root vs Chạy **1 lệnh** bằng root | `sudo` an toàn hơn, có log lại |
| `sudo -l` | Xem mình **được phép chạy gì** qua `sudo` | Bước đầu tiên khi kiểm tra leo thang đặc quyền! |
| `sudo visudo` | Sửa `/etc/sudoers` an toàn (kiểm cú pháp trước khi lưu) | `sudo visudo -cf file` kiểm tra một file sudoers |
| Cấu trúc rule | `user HOST=(runas) COMMAND` | Vd: `bob ALL=(root) /usr/bin/systemctl restart nginx` |
| **Nguy hiểm kinh điển** | `NOPASSWD: ALL`, hoặc cho chạy `vim`, `less`, `find`, `nano` bằng `sudo` | Có thể thoát ra shell root (**GTFOBins**) |

### 🧩 Một dòng sudoers

**Khuôn:** `ai HOST=(chạy-dưới-quyền) LỆNH`

Ví dụ mổ xẻ: `alice ALL=(root) /usr/bin/systemctl restart nginx`

| Mảnh | Nghĩa |
|---|---|
| `alice` | User được áp quy tắc này |
| `ALL=(root)` | Trên mọi host, được chạy dưới quyền user `root` |
| `/usr/bin/systemctl` | Lệnh được phép chạy — phải là **đường dẫn tuyệt đối** |
| `restart` | Tham số thứ nhất, ghi rõ để tránh mở rộng ngoài ý muốn |
| `nginx` | Tham số thứ hai — dịch vụ được phép restart |

**Đọc thành câu:** "Alice, trên mọi máy, được chạy đúng lệnh systemctl restart nginx với quyền root."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: xem mình được phép chạy gì qua sudo
sudo -l
# Vừa: chạy một lệnh với quyền root
sudo whoami
# Khó: kiểm tra cú pháp một file sudoers trước khi áp dụng
sudo visudo -cf /etc/sudoers.d/nginx-ops
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| Mở thẳng `/etc/sudoers` bằng editor thường | `sudo visudo` | Sai một dấu câu là mất sudo của cả máy; `visudo` chặn lưu khi cú pháp sai |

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

### 🧩 Tạo hash `$6$...` bằng openssl

**Khuôn:** `openssl passwd -6 "<MẬT KHẨU>"`

Ví dụ mổ xẻ: `openssl passwd -6 "MatKhau123"`

| Mảnh | Nghĩa |
|---|---|
| `openssl` | Bộ công cụ mã khoá đa dụng |
| `passwd` | Chế độ tạo hash mật khẩu |
| `-6` | Chọn thuật toán SHA-512-crypt — hash kết quả có tiền tố `$6$` |
| `"MatKhau123"` | Mật khẩu cần băm, đặt trong ngoặc kép cho chắc |

**Đọc thành câu:** "Băm mật khẩu này bằng SHA-512-crypt, cho ra hash bắt đầu bằng `$6$`."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: tạo hash SHA-512-crypt, salt ngẫu nhiên
openssl passwd -6 "MatKhau123"
# Vừa: salt cố định — cùng mật khẩu luôn cho cùng hash, kiểm chứng được
openssl passwd -6 -salt abcd1234 "kali"
# Khó: phá hash yếu bằng wordlist rồi xem kết quả khôi phục
john --wordlist=wordlist.txt hashes.txt
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| Coi cột hash bắt đầu bằng `!` hoặc `*` là hash thật | Đó là tài khoản bị **khoá** | Không đăng nhập bằng mật khẩu; hash thật do hệ thống sinh theo cấu trúc `$id$salt$hash` |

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

### 🧩 `export PATH=` thêm thư mục an toàn

**Khuôn:** `export PATH="$PATH:<THƯ_MỤC MỚI>"`

Ví dụ mổ xẻ: `export PATH="$PATH:$HOME/tools"`

| Mảnh | Nghĩa |
|---|---|
| `export` | Đưa biến vào môi trường, tiến trình con thấy được |
| `PATH="$PATH:$HOME/tools"` | Giữ nguyên danh sách cũ `$PATH`, nối thêm `$HOME/tools` vào **cuối** — ưu tiên của lệnh hệ thống không bị che |

**Đọc thành câu:** "Thêm thư mục tools của tôi vào cuối PATH, không bỏ mất các lệnh hệ thống."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: xem PATH từng dòng cho dễ đọc
echo "$PATH" | tr ':' '\n'
# Vừa: kiểm tra lệnh nào sẽ thực sự được chạy
type -a ls
# Khó: đặt biến chỉ cho riêng một lệnh, không ảnh hưởng shell
LANG=C ls
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `export PATH=~/tools` | `export PATH="$PATH:$HOME/tools"` | Ghi đè PATH làm mất hết đường dẫn lệnh hệ thống, gõ lệnh gì cũng `command not found` |
