# Bài 1 · Người dùng và nhóm

> **Course 2: Người dùng, quyền & kiểm soát truy cập** · Mã bài: `c2-b1` · ⏱ ~1,5 giờ · Độ khó: ★★☆☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Đọc được từng trường trong `/etc/passwd` và `/etc/group`.
- Phân biệt tài khoản người dùng, tài khoản hệ thống và tài khoản dịch vụ.
- Xem được UID, GID và các nhóm của chính mình bằng `id`.
- Tạo user và nhóm mới, thêm user vào nhóm.
- Soi ra một tài khoản bất thường (ví dụ UID 0 thứ hai) trong file passwd.

## 🛡️ Vì sao quan trọng với cybersecurity

Khi điều tra một máy bị xâm nhập, một trong những việc đầu tiên là **kiểm kê tài khoản**. Kẻ tấn công hay tạo một tài khoản ẩn để quay lại (*persistence*), hoặc nâng một tài khoản thường lên **UID 0** để có quyền ngang root. Chỉ cần đọc `/etc/passwd` cẩn thận là bạn phát hiện ra. Người làm blue team dùng đúng kỹ năng này để rà tài khoản lạ; người pentest dùng nó để hiểu mình đang là ai và có thể mạo danh ai.

## 📘 Lý thuyết

### 1. File `/etc/passwd`

File này liệt kê mọi tài khoản trên máy. Mỗi dòng có **7 trường** ngăn bởi dấu `:`

```text
kali:x:1000:1000:Kali User,,,:/home/kali:/usr/bin/zsh
 │   │  │    │        │            │           │
 │   │  │    │        │            │           └─ shell đăng nhập
 │   │  │    │        │            └───────────── thư mục home
 │   │  │    │        └────────────────────────── GECOS (mô tả, tên thật)
 │   │  │    └─────────────────────────────────── GID (nhóm chính)
 │   │  └──────────────────────────────────────── UID (mã số user)
 │   └─────────────────────────────────────────── mật khẩu (x = nằm ở /etc/shadow)
 └─────────────────────────────────────────────── tên đăng nhập
```

Quy ước UID trên hệ Debian/Kali:

| UID | Loại tài khoản |
|-----|----------------|
| `0` | **root** — toàn quyền. Chỉ nên có **đúng một** dòng UID 0 |
| `1`–`999` | Tài khoản hệ thống / dịch vụ (daemon, www-data...) |
| `1000`+ | Người dùng thật |

> 🚩 **Dấu hiệu đáng ngờ:** có **hai** dòng UID 0, hoặc một user "người thật" lại có UID 0, hoặc tài khoản dịch vụ (lẽ ra `nologin`) lại có shell `/bin/bash`.

### 2. Shell đăng nhập nói lên điều gì

Trường cuối là shell. Tài khoản **đăng nhập tương tác được** có shell thật:

```text
/bin/bash   /usr/bin/zsh   /bin/sh
```

Tài khoản **không đăng nhập được** (dịch vụ) thường có:

```text
/usr/sbin/nologin   /bin/false
```

Đếm số tài khoản có shell thật là một bước audit nhanh:

```bash
grep -E ':(/bin/bash|/bin/sh|/usr/bin/zsh)$' /etc/passwd | wc -l
```

### 3. File `/etc/group`

Mỗi dòng có 4 trường:

```text
sudo:x:27:kali,alice
 │   │  │   │
 │   │  │   └─ danh sách thành viên phụ (ngăn bởi dấu phẩy)
 │   │  └───── GID
 │   └──────── mật khẩu nhóm (hầu như luôn là x)
 └──────────── tên nhóm
```

- Nhóm **`sudo`** đặc biệt quan trọng: ai ở trong đó được chạy `sudo`. Trên Kali, user mặc định đã nằm trong nhóm `sudo`.
- Một user còn thuộc **nhóm chính** (GID ở passwd) dù tên họ không xuất hiện trong dòng group.

### 4. Xem thông tin của chính mình

```bash
id                 # uid=1000(kali) gid=1000(kali) groups=1000(kali),27(sudo),...
whoami             # tên user
id -u              # chỉ UID dạng số
id -gn             # tên nhóm chính
id -nG             # tên tất cả các nhóm
groups             # tương tự id -nG
```

### 5. Tạo user và nhóm

```bash
sudo useradd -m -s /bin/bash alice   # -m: tạo home, -s: đặt shell
sudo passwd alice                    # đặt mật khẩu cho alice
sudo groupadd labteam                # tạo nhóm mới
sudo usermod -aG labteam alice       # thêm alice vào labteam (-a: thêm, đừng quên!)
getent passwd alice                  # tra tài khoản alice
getent group labteam                 # xem thành viên nhóm
```

> ⚠️ **Luôn dùng `-aG`, không dùng `-G` một mình.** `usermod -G labteam alice` sẽ **thay thế** toàn bộ nhóm phụ của alice bằng mỗi `labteam`, vô tình đá alice ra khỏi nhóm `sudo`.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `id` | UID/GID/nhóm của bạn | `id -nG` |
| `getent passwd` | Tra tài khoản | `getent passwd kali` |
| `getent group` | Tra nhóm | `getent group sudo` |
| `useradd` | Tạo user | `sudo useradd -m -s /bin/bash bob` |
| `groupadd` | Tạo nhóm | `sudo groupadd devs` |
| `usermod -aG` | Thêm vào nhóm | `sudo usermod -aG devs bob` |
| `userdel -r` | Xoá user (và home) | `sudo userdel -r bob` |
| `cut -d: -f1` | Lấy cột 1 của passwd | `cut -d: -f1 /etc/passwd` |

## ⚠️ Lỗi hay gặp

- **Dùng `-G` thay vì `-aG`**: đá user khỏi các nhóm cũ. Luôn nhớ chữ `a` (append).
- **Tưởng user không ở trong nhóm vì tên không có trong `/etc/group`**: user luôn thuộc nhóm chính của mình (GID ở passwd) dù tên không liệt kê.
- **Thay đổi nhóm chưa có hiệu lực**: thêm user vào nhóm xong phải **đăng xuất rồi đăng nhập lại** (hoặc `newgrp`) thì phiên mới thấy nhóm mới.
- **Đọc nhầm tài khoản hệ thống là người dùng**: nhìn UID và shell để phân loại.

## ✅ Tự kiểm tra nhanh

1. UID của root là bao nhiêu, và nên có mấy dòng UID 0?
   <details><summary>Đáp án</summary>UID 0; chỉ nên có đúng <b>một</b> dòng. Nhiều hơn là dấu hiệu bị cài cửa hậu.</details>
2. Shell `/usr/sbin/nologin` nghĩa là gì?
   <details><summary>Đáp án</summary>Tài khoản đó <b>không đăng nhập tương tác được</b> — thường là tài khoản dịch vụ.</details>
3. Vì sao phải dùng `usermod -aG` chứ không phải `-G`?
   <details><summary>Đáp án</summary><code>-G</code> thay thế toàn bộ nhóm phụ; thiếu <code>-a</code> sẽ xoá user khỏi các nhóm cũ như <code>sudo</code>.</details>
4. Lệnh nào in ra tất cả tên nhóm của bạn?
   <details><summary>Đáp án</summary><code>id -nG</code> hoặc <code>groups</code>.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 4 – Các loại tài khoản cần quản lý; Xác thực cục bộ (/etc/shadow)
- LabEx: *Display User and Group Information*, *Managing Users and Permissions in Kali*
- `man 5 passwd`, `man 5 group`, `man useradd`
- Tài liệu Kali: <https://www.kali.org/docs/>

---

➡️ **Tiếp theo:** làm [KALI-LAB/c2-b1/lab.md](../../KALI-LAB/c2-b1/lab.md) (trên Kali: `cd ~/learn-linux/c2-b1`)
