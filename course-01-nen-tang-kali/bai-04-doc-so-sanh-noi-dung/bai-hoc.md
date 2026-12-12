# Bài 4 · Đọc và so sánh nội dung file

> **Course 1: Nền tảng Kali & Terminal** · Mã bài: `c1-b4` · ⏱ ~2 giờ · Độ khó: ★★☆☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Đọc file theo nhiều cách: cả file (`cat`), từng trang (`less`), phần đầu/cuối (`head`, `tail`).
- Đếm dòng, từ, byte bằng `wc`.
- Nhận ra **loại file thật** bằng `file`, không tin vào phần đuôi.
- Moi chuỗi đọc được ra khỏi file nhị phân bằng `strings`, xem byte thô bằng `xxd`.
- So sánh hai file bằng `diff` và kiểm tra tính toàn vẹn bằng `sha256sum`.

## 🛡️ Vì sao quan trọng với cybersecurity

- **Đuôi file có thể giả.** Mã độc hay đội lốt `invoice.pdf` hoặc `photo.jpg`. Linux không quan tâm đuôi; lệnh `file` đọc **magic bytes** ở đầu file để nói thật nó là gì.
- **`strings` là bước đầu của phân tích mã độc và CTF.** Nhiều chương trình để lộ URL, mật khẩu, API key ngay trong file nhị phân.
- **`diff` giúp phát hiện cấu hình bị sửa trộm**, ví dụ ai đó bật `PermitRootLogin yes` trong `sshd_config`.
- **`sha256sum` xác minh file tải về** đúng là bản gốc, không bị chèn mã độc dọc đường.
- **`tail -f` theo dõi log trực tiếp** trong lúc tấn công hoặc phòng thủ.

## 📘 Lý thuyết

### 1. Đọc nội dung

```bash
cat file.txt            # in toàn bộ (hợp với file ngắn)
cat -n file.txt         # in kèm số dòng
less /var/log/syslog    # xem từng trang: Space/b lên xuống, /từ để tìm, q để thoát
head file.txt           # 10 dòng đầu
head -n 3 file.txt      # 3 dòng đầu
tail -n 5 file.txt      # 5 dòng cuối
tail -f /var/log/x.log  # theo dõi file đang được ghi thêm (Ctrl+C để dừng)
```

### 2. Đếm: `wc`

```bash
wc access.log        #   137  1370 10246 access.log  →  dòng, từ, byte
wc -l access.log     # chỉ số dòng
wc -l < access.log   # chỉ in con số, không kèm tên file (tiện để ghi vào file)
```

### 3. Loại file thật: `file`

```bash
file invoice.pdf
# invoice.pdf: Bourne-Again shell script, ASCII text executable
file report.pdf
# report.pdf: PDF document, version 1.4
```

`file` đọc vài byte đầu (**magic bytes**) để nhận dạng:

| Loại | Magic bytes đầu file |
|---|---|
| PDF | `%PDF` |
| PNG | `89 50 4E 47` (`.PNG`) |
| ZIP / docx / apk | `50 4B 03 04` (`PK..`) |
| gzip | `1F 8B` |
| ELF (chương trình Linux) | `7F 45 4C 46` (`.ELF`) |
| Script | `#!` (shebang) |

Xem byte thô bằng `xxd`:

```bash
xxd readme.txt | head -n 2
# 00000000: 8950 4e47 0d0a 1a0a 0000 000d 4948 4452  .PNG........IHDR
```

### 4. Chuỗi đọc được trong file nhị phân: `strings`

```bash
strings blob.bin             # in mọi chuỗi in được dài từ 4 ký tự trở lên
strings -n 8 blob.bin        # chỉ chuỗi dài từ 8 ký tự
strings blob.bin | grep -i key
```

> 💡 Đừng `cat` một file nhị phân: terminal sẽ in ra ký tự rác, có khi làm rối cả cửa sổ (gõ `reset` để sửa).

### 5. So sánh: `diff`

```bash
diff sshd_config.bak sshd_config
# 10c10
# < PermitRootLogin no
# ---
# > PermitRootLogin yes
```

- Dòng bắt đầu bằng `<` là của **file thứ nhất**, `>` là của **file thứ hai**.
- `10c10` nghĩa là dòng 10 bị **thay đổi** (`c` = change; `a` = thêm; `d` = xoá).
- `diff -u` cho kiểu hiển thị `-`/`+` quen thuộc (giống git). `diff -q` chỉ cho biết có khác hay không.

### 6. Kiểm tra toàn vẹn: hash

Hàm băm biến nội dung file thành một chuỗi cố định. Chỉ cần đổi **một byte**, hash đổi hoàn toàn.

```bash
sha256sum tool.sh
# 3f1c9e...a7  tool.sh
md5sum tool.sh          # cũ, đã bị phá, chỉ dùng để so nhanh, không dùng cho bảo mật
sha256sum -c SHA256SUMS # kiểm tra hàng loạt theo file danh sách
```

Quy trình: tải file → tính `sha256sum` → so với hash **công bố trên trang chính thức**. Khớp thì dùng, lệch thì vứt.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `cat -n` | In file kèm số dòng | `cat -n notes.txt` |
| `less` | Xem từng trang | `less /var/log/syslog` |
| `head` / `tail` | Đầu / cuối file | `tail -n 20 auth.log` |
| `tail -f` | Theo dõi log trực tiếp | `tail -f app.log` |
| `wc -l` | Đếm dòng | `wc -l < access.log` |
| `file` | Loại file thật | `file *` |
| `xxd` | Xem byte dạng hex | `xxd file \| head` |
| `strings` | Chuỗi đọc được | `strings app.bin \| grep http` |
| `diff` | So sánh 2 file | `diff -u old new` |
| `sha256sum` | Tính hash | `sha256sum file.iso` |

## ⚠️ Lỗi hay gặp

- **`cat` file nhị phân**: ra ký tự rác. Dùng `file` trước, rồi `strings` hoặc `xxd`.
- **Đọc nhầm chiều `diff`**: `<` là file **trước** trong lệnh, `>` là file **sau**.
- **`wc -l` lệch 1**: `wc` đếm ký tự xuống dòng. Dòng cuối không có `\n` sẽ không được đếm.
- **So hash bằng mắt**: dễ sót. Dùng `sha256sum -c` hoặc so bằng lệnh (`grep`, `[ "$a" = "$b" ]`).
- **Tin vào đuôi file**: luôn dùng `file` khi phân tích thứ gì lạ.

## ✅ Tự kiểm tra nhanh

1. Một file tên `photo.jpg` nhưng `file` báo `Zip archive data`. Nghĩa là gì?
   <details><summary>Đáp án</summary>Đuôi chỉ là tên, nội dung thật là file ZIP. Có thể là cố tình nguỵ trang.</details>
2. Lệnh nào in 15 dòng cuối của `auth.log`?
   <details><summary>Đáp án</summary><code>tail -n 15 auth.log</code></details>
3. Trong output `diff a b`, dòng `> Port 2222` thuộc file nào?
   <details><summary>Đáp án</summary>File thứ hai, tức <code>b</code>.</details>
4. Vì sao không nên dùng MD5 để xác minh file tải về?
   <details><summary>Đáp án</summary>MD5 đã bị phá: người ta có thể tạo hai file khác nhau có cùng MD5. Dùng SHA-256.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 3 – Hashing (tính toàn vẹn); Lesson 12 – Preservation (hash chứng cứ)
- LabEx: *File Contents and Comparing*
- `man file`, `man strings`, `man diff`, `man sha256sum`
- Danh sách magic bytes: <https://en.wikipedia.org/wiki/List_of_file_signatures>

---

➡️ **Tiếp theo:** làm [KALI-LAB/c1-b4/lab.md](../../KALI-LAB/c1-b4/lab.md) (trên Kali: `cd ~/learn-linux/c1-b4`)
