# Bài 3 · Chủ sở hữu và quyền đặc biệt

> **Course 2: Người dùng, quyền & kiểm soát truy cập** · Mã bài: `c2-b3` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Đổi chủ sở hữu và nhóm của file bằng `chown` / `chgrp`.
- Hiểu ba bit đặc biệt: **SUID**, **SGID**, **sticky bit**.
- Nhận ra chúng trong `ls -l` (chữ `s`, `t`) và đặt chúng bằng `chmod`.
- Dùng `find -perm` để **săn** mọi file SUID/SGID trên máy — bước kinh điển khi audit leo thang đặc quyền.
- Hiểu vì sao một binary SUID-root là mục tiêu hàng đầu của kẻ tấn công.

## 🛡️ Vì sao quan trọng với cybersecurity

Khi một kẻ tấn công đã vào được máy với quyền user thường, mục tiêu tiếp theo là **leo thang lên root**. Một trong những đường phổ biến nhất là tìm **binary có bit SUID thuộc root**: khi chạy, nó mang quyền của chủ (root) chứ không phải của người gọi. Nếu binary đó có thể bị "lợi dụng" để chạy lệnh tuỳ ý, user thường bỗng có quyền root.

Vì vậy, cả hai phía đều làm cùng một việc đầu tiên: **liệt kê toàn bộ file SUID/SGID**. Blue team so sánh với danh sách "bình thường" để phát hiện file lạ; pentester đối chiếu với **GTFOBins** (gtfobins.github.io) — thư viện ghi lại binary nào có thể bị lạm dụng. Bài này dạy bạn *tìm và nhận diện*; việc khai thác là chủ đề nâng cao ở các course sau.

## 📘 Lý thuyết

### 1. Chủ sở hữu và nhóm

Mỗi file có **một chủ (owner)** và **một nhóm (group)**.

```bash
ls -l secret.txt
# -rw-r----- 1 alice devs 1024 ... secret.txt
#               │     │
#               │     └─ nhóm: devs
#               └─────── chủ: alice
```

```bash
sudo chown bob file            # đổi chủ thành bob
sudo chown bob:devs file       # đổi chủ thành bob, nhóm thành devs
chgrp devs file                # chỉ đổi nhóm (được nếu bạn là thành viên nhóm đó)
sudo chown -R alice:alice dir/ # đệ quy cả thư mục
```

> ℹ️ Đổi **chủ** cần `sudo`. Đổi **nhóm** sang một nhóm **bạn đang là thành viên** thì không cần sudo.

### 2. Bit đặc biệt: SUID (4)

- Đặt trên **file thực thi**. Khi chạy, tiến trình mang quyền của **chủ file**, không phải người chạy.
- Hiện trong `ls -l` bằng chữ `s` ở vị trí `x` của owner: `-rwsr-xr-x`.
- Ví dụ hợp lệ: `/usr/bin/passwd` là SUID-root để user thường đổi được mật khẩu của mình (ghi vào `/etc/shadow`).

```bash
chmod u+s file      # bật SUID (ký hiệu)
chmod 4755 file     # bật SUID (số: 4 đứng trước)
```

### 3. Bit đặc biệt: SGID (2)

- Trên **file thực thi**: chạy với quyền của **nhóm** chủ file.
- Trên **thư mục**: file mới tạo bên trong **kế thừa nhóm** của thư mục (rất tiện cho thư mục làm việc nhóm).
- Hiện bằng chữ `s` ở vị trí `x` của group: `-rwxr-sr-x`.

```bash
chmod g+s thu_muc_nhom
chmod 2770 team_dir
```

### 4. Bit đặc biệt: sticky bit (1)

- Đặt trên **thư mục dùng chung**. Khi có sticky, **chỉ chủ của file** (hoặc root) mới xoá được file đó, dù thư mục mở quyền ghi cho mọi người.
- Kinh điển: `/tmp` có quyền `1777` — ai cũng tạo file, nhưng không xoá được file của người khác.
- Hiện bằng chữ `t` ở cuối: `drwxrwxrwt`.

```bash
chmod +t /du_lieu_chung
chmod 1777 shared
```

### 5. Săn file SUID/SGID — kỹ năng audit cốt lõi

```bash
# Mọi file có SUID trên toàn máy
find / -perm -4000 -type f 2>/dev/null

# Mọi file có SGID
find / -perm -2000 -type f 2>/dev/null

# Cả SUID lẫn SGID, kèm chi tiết
find / -perm /6000 -type f -exec ls -l {} \; 2>/dev/null
```

| Mẫu `-perm` | Nghĩa |
|-------------|-------|
| `-4000` | có **ít nhất** bit SUID |
| `-2000` | có **ít nhất** bit SGID |
| `/6000` | có SUID **hoặc** SGID |

> `2>/dev/null` để bỏ qua hàng loạt lỗi "Permission denied" khi quét toàn hệ thống.

Quy trình audit: liệt kê → so với danh sách "bình thường" của bản Kali sạch → bất cứ file nào **lạ** (nhất là ở `/home`, `/tmp`, `/opt`) đều đáng nghi.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `chown` | Đổi chủ (:nhóm) | `sudo chown bob:devs f` |
| `chgrp` | Đổi nhóm | `chgrp devs f` |
| `chmod u+s` / `4xxx` | Bật SUID | `chmod 4755 f` |
| `chmod g+s` / `2xxx` | Bật SGID | `chmod 2770 dir` |
| `chmod +t` / `1xxx` | Bật sticky | `chmod 1777 dir` |
| `find -perm -4000` | Săn SUID | `find / -perm -4000 -type f 2>/dev/null` |
| `stat -c '%a %U %G'` | Quyền + chủ + nhóm | `stat -c '%a %U %G' f` |

## ⚠️ Lỗi hay gặp

- **Nhầm `s` của SUID với `s` của SGID**: SUID ở cột owner, SGID ở cột group. Nhìn kỹ vị trí.
- **Chữ `S` viết hoa**: xuất hiện khi có bit đặc biệt nhưng **thiếu bit `x`** tương ứng — thường là cấu hình sai.
- **Đặt SUID lên shell script**: trên Linux hiện đại kernel **bỏ qua** SUID với script để chống lạm dụng; chỉ có tác dụng với binary biên dịch.
- **Quên `2>/dev/null` khi `find /`**: màn hình ngập lỗi permission denied, khó đọc kết quả thật.

## ✅ Tự kiểm tra nhanh

1. `-rwsr-xr-x` có bit đặc biệt nào?
   <details><summary>Đáp án</summary><b>SUID</b> (chữ <code>s</code> ở cột owner). Khi chạy sẽ mang quyền của chủ file.</details>
2. Vì sao `/tmp` để `1777` lại an toàn hơn `0777`?
   <details><summary>Đáp án</summary>Sticky bit (số 1) khiến chỉ chủ file mới xoá được file của mình, dù ai cũng ghi vào <code>/tmp</code>.</details>
3. Lệnh nào liệt kê mọi file SUID trên máy?
   <details><summary>Đáp án</summary><code>find / -perm -4000 -type f 2>/dev/null</code></details>
4. Vì sao binary SUID-root đáng chú ý khi audit?
   <details><summary>Đáp án</summary>Nó chạy với quyền root; nếu bị lợi dụng, user thường có thể leo thang lên root. Đối chiếu với GTFOBins để biết binary nào rủi ro.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 13 – Privilege Escalation; Lesson 8 – Bề mặt tấn công Linux (sudo, quyền file)
- LabEx: *Change File Ownership*
- GTFOBins: <https://gtfobins.github.io> (tra cứu binary nào có thể bị lạm dụng)
- `man chown`, `man find`, `man 1 chmod`

---

➡️ **Tiếp theo:** làm [KALI-LAB/c2-b3/lab.md](../../KALI-LAB/c2-b3/lab.md) (trên Kali: `cd ~/learn-linux/c2-b3`)
