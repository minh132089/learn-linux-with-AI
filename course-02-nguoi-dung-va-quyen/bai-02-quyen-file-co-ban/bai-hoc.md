# Bài 2 · Quyền file cơ bản

> **Course 2: Người dùng, quyền & kiểm soát truy cập** · Mã bài: `c2-b2` · ⏱ ~1,5 giờ · Độ khó: ★★☆☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Đọc được chuỗi quyền kiểu `-rwxr-xr--` và dịch sang số (`754`).
- Dùng `chmod` cả hai cách: **số** (octal) và **ký hiệu** (symbolic).
- Hiểu bit `x` trên **thư mục** khác với trên file.
- Hiểu `umask` quyết định quyền mặc định của file mới.
- Đặt quyền theo nguyên tắc *least privilege* cho khoá bí mật, script, thư mục riêng.

## 🛡️ Vì sao quan trọng với cybersecurity

Quyền sai là một trong những lỗi cấu hình phổ biến nhất dẫn tới rò rỉ. Một **khoá SSH riêng** để quyền `644` thì cả máy đọc được; `ssh` còn từ chối dùng nó. Một file chứa mật khẩu để `777` là mời gọi tấn công. Khi audit một máy, bạn sẽ liên tục hỏi: *file nhạy cảm này ai đọc được, ai ghi được?* Nắm chắc quyền là kỹ năng nền để sau này dò file cấu hình lỏng lẻo và leo thang đặc quyền.

## 📘 Lý thuyết

### 1. Đọc chuỗi quyền

`ls -l` in ra 10 ký tự đầu:

```text
-rwxr-xr--
│└┬┘└┬┘└┬┘
│ │  │  └── others (mọi người khác): r--
│ │  └───── group (nhóm): r-x
│ └──────── owner (chủ): rwx
└────────── loại: - file thường, d thư mục, l liên kết
```

Ba quyền cơ bản:

| Ký tự | Giá trị số | Trên file | Trên thư mục |
|-------|-----------|-----------|--------------|
| `r` | 4 | đọc nội dung | liệt kê tên file bên trong (`ls`) |
| `w` | 2 | sửa nội dung | tạo/xoá/đổi tên file bên trong |
| `x` | 1 | chạy như chương trình | **đi vào** được (`cd`), truy cập file bên trong |

### 2. Quyền dạng số (octal)

Cộng giá trị cho mỗi nhóm:

```text
rwx = 4+2+1 = 7      r-x = 4+0+1 = 5      r-- = 4 = 4
rw- = 4+2   = 6      r-- = 4     = 4      --- = 0 = 0
```

Nên `-rwxr-xr--` = **`754`**. Vài mức hay dùng:

| Số | Ý nghĩa thường gặp |
|----|---------------------|
| `600` | Chỉ chủ đọc/ghi — **khoá riêng, file bí mật** |
| `644` | Chủ ghi, mọi người đọc — file công khai, tài liệu |
| `700` | Chỉ chủ toàn quyền — **thư mục riêng** |
| `750` | Chủ toàn quyền, nhóm đọc+chạy — script dùng chung nội bộ |
| `755` | Chủ ghi, mọi người đọc+chạy — chương trình công khai |
| `770` | Chủ + nhóm toàn quyền — thư mục làm việc nhóm |

### 3. `chmod` — hai cách

**Cách số** (đặt tuyệt đối):

```bash
chmod 600 id_rsa          # đặt đúng rw-------
chmod 750 deploy.sh
```

**Cách ký hiệu** (thêm/bớt tương đối):

```bash
chmod u+x script.sh       # thêm execute cho owner (u)
chmod go-w file.txt       # bỏ write của group (g) và others (o)
chmod a+r public.txt      # a = all = u+g+o
chmod u=rw,go=r file      # đặt chính xác từng nhóm
```

| Ký hiệu | Nghĩa |
|---------|-------|
| `u` `g` `o` `a` | owner / group / others / all |
| `+` `-` `=` | thêm / bớt / đặt đúng bằng |
| `r` `w` `x` | các quyền |

### 4. Bit `x` trên thư mục — điểm hay nhầm

Trên **thư mục**, `x` không phải "chạy" mà là "**đi vào / truy cập**". Hệ quả:

- Thư mục có `r` nhưng không `x`: bạn `ls` thấy **tên** file nhưng không mở được file nào bên trong.
- Thư mục có `x` nhưng không `r`: bạn **không** `ls` được, nhưng nếu biết chính xác tên file thì vẫn truy cập được.
- Muốn dùng bình thường một thư mục cần cả `r` và `x` → `5` hoặc `7`.

### 5. `umask` — quyền mặc định

Khi tạo file mới, hệ thống lấy quyền gốc rồi **trừ** đi umask:

```text
File mới:     666 - umask
Thư mục mới:  777 - umask
```

```bash
umask            # xem umask hiện tại, thường là 022
umask 077        # từ giờ file mới chỉ mình chủ đọc được
```

Với `umask 022`: file mới = `666 - 022` = **`644`**, thư mục mới = `777 - 022` = **`755`**.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `ls -l` | Xem quyền | `ls -l id_rsa` |
| `stat -c '%a %n'` | Quyền dạng số | `stat -c '%a' id_rsa` |
| `chmod` (số) | Đặt quyền tuyệt đối | `chmod 600 id_rsa` |
| `chmod` (ký hiệu) | Thêm/bớt quyền | `chmod u+x,go-rwx s.sh` |
| `chmod -R` | Đệ quy cả thư mục | `chmod -R 700 secret/` |
| `umask` | Xem/đặt quyền mặc định | `umask 077` |

## ⚠️ Lỗi hay gặp

- **Để khoá riêng `644`**: `ssh` báo *"UNPROTECTED PRIVATE KEY FILE"* và từ chối. Khoá riêng phải `600`.
- **`chmod -R 777` cho "cho nhanh"**: mở toang mọi quyền, rất nguy hiểm. Đừng bao giờ.
- **Quên bit `x` của thư mục**: đặt thư mục `644` rồi không `cd` vào được. Thư mục cần `x`.
- **Nhầm `chmod u-x` với `chmod -x`**: `chmod -x` bỏ execute của **tất cả**; `u-x` chỉ bỏ của owner.

## ✅ Tự kiểm tra nhanh

1. `-rw-r-----` là số mấy?
   <details><summary>Đáp án</summary>owner rw=6, group r=4, others ---=0 → <b>640</b>.</details>
2. Với `umask 027`, thư mục mới có quyền số nào?
   <details><summary>Đáp án</summary>777 − 027 = <b>750</b>.</details>
3. Một thư mục `r--` (4) — bạn `cd` vào được không?
   <details><summary>Đáp án</summary>Không. Thiếu bit <code>x</code> nên không đi vào được dù đọc được tên file.</details>
4. Khoá SSH riêng nên để quyền nào?
   <details><summary>Đáp án</summary><code>600</code> (chỉ chủ đọc/ghi).</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 10 – Access Control List & File Permissions; Lesson 4 – DAC
- LabEx: *Permissions of Files*
- `man chmod`, `man umask`, `man stat`

---

➡️ **Tiếp theo:** làm [KALI-LAB/c2-b2/lab.md](../../KALI-LAB/c2-b2/lab.md) (trên Kali: `cd ~/learn-linux/c2-b2`)
