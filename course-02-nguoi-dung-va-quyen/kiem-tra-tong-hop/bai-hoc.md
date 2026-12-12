# Course 2 · Ôn tập và kiểm tra tổng hợp

Trang này giúp bạn **ôn nhanh** toàn bộ Course 2 (người dùng, quyền & kiểm soát truy cập) trước khi làm [bài lab kiểm tra tổng hợp](../../KALI-LAB/c2-kt/lab.md). Đọc lướt bản đồ kiến thức, tự trả lời các câu hỏi, rồi vào làm lab. Đạt từ **80%** là qua course.

## 🗺️ Bản đồ kiến thức

### c2-b1 · Người dùng và nhóm

| Lệnh | Dùng để làm gì |
|---|---|
| `awk -F: '{...}' /etc/passwd` | Tách 7 trường của passwd (tên, UID, GID, shell...) |
| `grep -E ':(/bin/bash\|/bin/sh)$'` | Lọc tài khoản có shell đăng nhập thật |
| `id -u` / `id -gn` / `id -nG` | UID / nhóm chính / mọi nhóm của bạn |
| `getent passwd` / `getent group` | Tra tài khoản / nhóm |

- ⚠️ **Lỗi hay gặp:** tưởng user không thuộc một nhóm vì tên không có trong `/etc/group` — nhưng user luôn thuộc **nhóm chính** (GID ở passwd). Và có **hai** dòng UID 0 là dấu hiệu cửa hậu.

### c2-b2 · Quyền file cơ bản

| Lệnh | Dùng để làm gì |
|---|---|
| `ls -l` / `stat -c '%a %n'` | Xem quyền dạng ký hiệu / dạng số |
| `chmod 600 f` | Đặt quyền tuyệt đối (số) |
| `chmod g+w,o-rwx f` | Thêm/bớt quyền (ký hiệu) |
| `umask` | Xem/đặt quyền mặc định của file mới |

- ⚠️ **Lỗi hay gặp:** để khoá riêng `644` (phải `600`); quên bit `x` của thư mục nên `cd` không vào được. Nhớ: thư mục mới = `777 − umask`, file mới = `666 − umask`.

### c2-b3 · Chủ sở hữu và quyền đặc biệt

| Lệnh | Dùng để làm gì |
|---|---|
| `chown bob:devs f` / `chgrp devs f` | Đổi chủ / đổi nhóm |
| `chmod u+s` / `4xxx` | Bật SUID (chạy với quyền chủ file) |
| `chmod g+s` / `2xxx` | Bật SGID (file/thư mục kế thừa nhóm) |
| `chmod +t` / `1xxx` | Bật sticky bit (chỉ chủ file xoá được) |
| `find / -perm /6000 -type f 2>/dev/null` | Săn file SUID/SGID |

- ⚠️ **Lỗi hay gặp:** nhầm `s` của SUID (cột owner) với `s` của SGID (cột group); quên `2>/dev/null` khi `find /`. Binary SUID-root lạ ở `/home`, `/tmp`, `/opt` là đáng nghi.

### c2-b4 · sudo và đặc quyền

| Lệnh | Dùng để làm gì |
|---|---|
| `sudo -l` | Xem mình được chạy gì với quyền root |
| `sudo visudo -cf f` | Kiểm cú pháp một file sudoers |
| đọc dòng `user host=(runas) CMD` | Hiểu một quy tắc sudoers |

- ⚠️ **Lỗi hay gặp:** coi `NOPASSWD: ALL`, hay cho chạy editor/pager (`vim`, `less`) dưới root, là vô hại — đó là đường leo thang kinh điển. Least privilege = đúng một lệnh, đường dẫn tuyệt đối.

### c2-b6 · Biến môi trường và PATH

| Lệnh | Dùng để làm gì |
|---|---|
| `env` / `printenv VAR` | Xem biến môi trường |
| `export VAR=val` / `unset VAR` | Đưa vào môi trường / xoá |
| `echo "$PATH" \| tr ':' '\n'` | Tách PATH thành từng dòng |
| `type -a cmd` / `command -v cmd` | Lệnh nào sẽ thật sự chạy |

- ⚠️ **Lỗi hay gặp:** để thư mục ai cũng ghi được (hoặc `.`, phần tử rỗng) đứng đầu PATH của script chạy bằng root → PATH hijacking. Vá bằng PATH cố định (`/usr/sbin:/usr/bin:/sbin:/bin`) hoặc gọi lệnh bằng đường dẫn tuyệt đối.

<!-- PHAN-B:BAT-DAU -->
### c2-b5 · Mật khẩu và hash

| Lệnh | Dùng để làm gì |
|---|---|
| đọc tiền tố `$1$`/`$5$`/`$6$`/`$y$` | Nhận diện thuật toán băm (MD5 / SHA-256 / SHA-512 / yescrypt) |
| `openssl passwd -6 -salt S pw` | Tạo hash SHA-512-crypt (salt cố định → lặp lại được) |
| `john --wordlist=w h` / `john --show h` | Phá / xem mật khẩu yếu khôi phục được |
| đọc trường 2 của `/etc/shadow` | `!`/`*` = khoá; rỗng = không mật khẩu |

- ⚠️ **Lỗi hay gặp:** nhầm hash bị khoá (`!`/`*`) là hash thật; quên đúng salt nên không so khớp được; chạy `john` rồi tưởng "không ra" trong khi kết quả nằm sẵn trong `john.pot` (dùng `john --show`).
<!-- PHAN-B:KET-THUC -->

## ✅ Tự hỏi mình trước khi làm

1. Lệnh nào đếm số tài khoản có shell đăng nhập thật trong một file passwd?
   <details><summary>Đáp án</summary><code>grep -E ':(/bin/bash|/bin/sh|/usr/bin/zsh)$' passwd | wc -l</code></details>
2. Có hai dòng UID 0 nghĩa là gì?
   <details><summary>Đáp án</summary>Dấu hiệu bất thường — có thể là tài khoản cửa hậu được nâng lên ngang root.</details>
3. Với `umask 027`, file mới và thư mục mới có quyền số nào?
   <details><summary>Đáp án</summary>File = 666 − 027 = <b>640</b>; thư mục = 777 − 027 = <b>750</b>.</details>
4. Khoá SSH riêng nên để quyền nào, và vì sao?
   <details><summary>Đáp án</summary><code>600</code> — chỉ chủ đọc/ghi; để lỏng thì cả máy đọc được và <code>ssh</code> từ chối dùng.</details>
5. `-rwsr-xr-x` và `-rwxr-sr-x` khác nhau ở đâu?
   <details><summary>Đáp án</summary>Cái đầu là <b>SUID</b> (chữ s ở cột owner); cái sau là <b>SGID</b> (chữ s ở cột group).</details>
6. Lệnh nào liệt kê mọi file SUID/SGID trên toàn máy?
   <details><summary>Đáp án</summary><code>find / -perm /6000 -type f 2>/dev/null</code></details>
7. Vì sao cho chạy `less` dưới quyền root trong sudoers lại nguy hiểm?
   <details><summary>Đáp án</summary>Từ pager có thể thoát ra một shell — shell đó mang quyền root.</details>
8. Một script của root có PATH là `/opt/chung:/usr/bin` với `/opt/chung` quyền 777 gọi `tar` trần — rủi ro gì?
   <details><summary>Đáp án</summary>PATH hijacking: ai cũng đặt được file <code>/opt/chung/tar</code>, lần sau root chạy file đó.</details>
9. Làm sao biến một biến shell thành biến mà tiến trình con nhìn thấy?
   <details><summary>Đáp án</summary><code>export</code> nó; tiến trình con chỉ nhận <b>biến môi trường</b>.</details>
<!-- PHAN-B:BAT-DAU -->
10. Vì sao salt khiến rainbow table kém hiệu quả?
    <details><summary>Đáp án</summary>Mỗi mật khẩu băm kèm salt riêng, nên bảng tra tính sẵn cho mật khẩu không salt không dùng được.</details>
11. Trường hash là `!` trong `/etc/shadow` nghĩa là gì?
    <details><summary>Đáp án</summary>Tài khoản <b>bị khoá</b> — không đăng nhập bằng mật khẩu được.</details>
<!-- PHAN-B:KET-THUC -->

## 🧪 Bài lab kiểm tra

Sẵn sàng rồi thì vào làm: [KALI-LAB/c2-kt/lab.md](../../KALI-LAB/c2-kt/lab.md).

- Một tình huống xuyên suốt (tiếp nhận máy chủ của nhóm `devteam`).
- Đạt từ **80%** số câu là qua Course 2.
- Lần đầu đừng mở lại bài học; kẹt thì dùng gợi ý trong lab và mã bài ở mục ✗ để biết ôn lại bài nào.
