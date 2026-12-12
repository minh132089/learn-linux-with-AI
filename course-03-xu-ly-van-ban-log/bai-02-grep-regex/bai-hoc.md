# Bài 2 · grep và biểu thức chính quy

> **Course 3: Xử lý văn bản & phân tích log** · Mã bài: `c3-b2` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Dùng thành thạo các tuỳ chọn hay gặp của `grep`: `-i`, `-v`, `-c`, `-n`, `-o`, `-r`, `-w`, `-A/-B/-C`.
- Đọc và viết được biểu thức chính quy (regex) cơ bản: `.`, `*`, `+`, `?`, `[ ]`, `^`, `$`, `{n,m}`, `|`, `( )`.
- Phân biệt regex cơ bản (BRE, `grep`) và regex mở rộng (ERE, `grep -E`).
- Trích **IP, email, URL** ra khỏi một file lộn xộn và loại bỏ trùng lặp.

## 🛡️ Vì sao quan trọng với cybersecurity

`grep` là công cụ bạn dùng nhiều nhất trong nghề, ở cả hai phía:

- **Red team**: săn mật khẩu để quên trong mã nguồn, cấu hình (`grep -ri "password" /var/www 2>/dev/null`), lọc kết quả của nmap hay gobuster.
- **Blue team**: lọc log tìm dấu hiệu tấn công, trích **IOC** (Indicator of Compromise: IP, domain, URL độc hại) từ báo cáo hay dữ liệu rò rỉ để đưa vào firewall/SIEM.
- **OSINT**: rút email nhân viên từ một bản dump để đánh giá rủi ro phishing.

Regex cho phép bạn tìm theo **hình dạng** ("bốn nhóm số cách nhau bởi dấu chấm") thay vì một chuỗi cố định, nên một lệnh xử lý được cả file hàng triệu dòng.

## 📘 Lý thuyết

### 1. grep cơ bản

```bash
grep "Failed" auth.log          # dòng chứa "Failed" (phân biệt hoa/thường)
grep -i "password" dump.txt     # không phân biệt hoa/thường
grep -v "^#" app.conf           # đảo ngược: dòng KHÔNG khớp
grep -c "404" access.log        # đếm số dòng khớp
grep -n "CRITICAL" server.log   # kèm số thứ tự dòng
grep -o "[0-9]\+" file          # chỉ in phần khớp, mỗi phần một dòng
grep -w "root" /etc/passwd      # khớp nguyên từ (không khớp "chroot")
grep -r "api_key" /etc 2>/dev/null   # tìm đệ quy trong thư mục
grep -l "secret" *.conf         # chỉ in tên file có khớp
grep -A 2 "CRITICAL" server.log # kèm 2 dòng SAU (After)
grep -B 1 -C 3 ...              # -B: dòng TRƯỚC, -C: cả trước lẫn sau
```

Output mẫu của `grep -n`:

```text
10:CRITICAL 2026-12-01 08:17:03 integrity check failed ...
```

### 2. Ký hiệu regex

| Ký hiệu | Nghĩa | Ví dụ khớp |
|---|---|---|
| `.` | Một ký tự bất kỳ | `a.c` → `abc`, `a-c` |
| `*` | Ký tự trước lặp **0 lần trở lên** | `ab*c` → `ac`, `abbbc` |
| `+` | Lặp **1 lần trở lên** (ERE) | `ab+c` → `abc`, không khớp `ac` |
| `?` | **0 hoặc 1 lần** (ERE) | `https?` → `http`, `https` |
| `[abc]` | Một ký tự trong tập | `[Pp]assword` |
| `[0-9]` `[a-z]` | Khoảng ký tự | `[0-9]` → một chữ số |
| `[^...]` | Ký tự **không** thuộc tập | `[^ ]+` → chuỗi không có dấu cách |
| `^` / `$` | Đầu dòng / cuối dòng | `^ERROR`, `\.php$` |
| `{n}` `{n,m}` | Lặp đúng n / từ n tới m lần (ERE) | `[0-9]{1,3}` |
| `a\|b` | Hoặc (ERE) | `ERROR\|CRITICAL` |
| `( )` | Nhóm (ERE) | `(ab)+` |
| `\.` | Dấu chấm thật (thoát ký tự đặc biệt) | `example\.com` |
| `[[:digit:]]` `[[:space:]]` | Lớp ký tự POSIX | `^[[:space:]]*#` |

### 3. BRE và ERE

- `grep` mặc định dùng **BRE**: các ký hiệu `+ ? { } | ( )` phải viết kèm `\` (ví dụ `\+`, `\{1,3\}`).
- `grep -E` dùng **ERE**: viết thẳng `+ ? { } | ( )`, dễ đọc hơn nhiều. **Hãy quen dùng `grep -E`.**

```bash
grep "[0-9]\{1,3\}\.[0-9]\{1,3\}" f     # BRE: rối mắt
grep -E "[0-9]{1,3}\.[0-9]{1,3}" f     # ERE: cùng ý nghĩa, dễ đọc
```

> 💡 Luôn đặt mẫu regex trong **dấu nháy đơn** `'...'` để shell không "ăn" mất các ký tự `*`, `$`, `?` trước khi grep nhận được.

### 4. Mẫu regex thực chiến

```bash
# IPv4 (đơn giản, đủ dùng để trích xuất)
grep -Eo '([0-9]{1,3}\.){3}[0-9]{1,3}' leak.txt | sort -u

# Email
grep -Eo '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' leak.txt | sort -u

# URL http/https
grep -Eo 'https?://[^ "]+' leak.txt | sort -u

# Dòng không phải chú thích và không trống
grep -Ev '^[[:space:]]*(#|$)' app.conf
```

Đọc mẫu IPv4: `([0-9]{1,3}\.){3}` là "1 tới 3 chữ số rồi một dấu chấm, lặp 3 lần", sau đó `[0-9]{1,3}` là nhóm số cuối. Mẫu này vẫn khớp cả `999.1.1.1` (không phải IP hợp lệ). Để trích IOC thì chấp nhận được, còn kiểm tra chặt chẽ thì cần mẫu dài hơn.

Kết hợp `-o` với `sort -u` là công thức chuẩn: **trích → sắp xếp → bỏ trùng**.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `grep -i` | Không phân biệt hoa/thường | `grep -i pass f` |
| `grep -v` | Dòng không khớp | `grep -v '^#' f` |
| `grep -c` | Đếm dòng khớp | `grep -c 404 log` |
| `grep -n` | Kèm số dòng | `grep -n ERROR log` |
| `grep -o` | Chỉ phần khớp | `grep -Eo '[0-9]+' f` |
| `grep -E` | Regex mở rộng | `grep -E 'a\|b' f` |
| `grep -w` | Khớp nguyên từ | `grep -w root f` |
| `grep -r` | Đệ quy thư mục | `grep -r key /etc` |
| `grep -A/-B/-C` | Dòng ngữ cảnh | `grep -A2 CRITICAL log` |

## ⚠️ Lỗi hay gặp

- **Quên `-E` nên `+`, `{}`, `|` không có tác dụng**: `grep '[0-9]+'` tìm chữ số theo sau bởi dấu `+` thật. Dùng `grep -E`.
- **Quên thoát dấu chấm**: `example.com` khớp cả `exampleXcom`. Viết `example\.com`.
- **Không đặt nháy**: `grep -E [0-9]* f` bị shell mở rộng `*` thành tên file. Luôn dùng `'...'`.
- **Nhầm `grep -c` với số lần xuất hiện**: `-c` đếm **số dòng** khớp. Một dòng có 3 IP vẫn tính là 1. Muốn đếm từng lần thì `grep -o ... | wc -l`.
- **`^ERROR` khác `ERROR`**: dòng `WARN ... ERROR count reset` chứa chữ ERROR nhưng không *bắt đầu* bằng ERROR.

## ✅ Tự kiểm tra nhanh

1. Khác nhau giữa `grep 'ab+c'` và `grep -E 'ab+c'`?
   <details><summary>Đáp án</summary>Không có <code>-E</code>, dấu <code>+</code> là ký tự thường, nên mẫu tìm chuỗi "ab+c" theo nghĩa đen. Với <code>-E</code>, <code>+</code> nghĩa là "b lặp 1 lần trở lên".</details>
2. Mẫu nào khớp dòng bắt đầu bằng `#`, kể cả khi có khoảng trắng phía trước?
   <details><summary>Đáp án</summary><code>^[[:space:]]*#</code></details>
3. Làm sao lấy danh sách email **không trùng** từ một file?
   <details><summary>Đáp án</summary><code>grep -Eo 'mẫu-email' file | sort -u</code></details>
4. Vì sao blue team cần trích IOC thành danh sách?
   <details><summary>Đáp án</summary>Để chặn trên firewall, tìm trong log các máy khác, hoặc chia sẻ cho đội khác. Danh sách sạch (mỗi dòng một giá trị, không trùng) đưa thẳng vào công cụ được.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 13 – TTP và IoC, Phân tích URL; Lesson 12 – Detection Rules
- LabEx: *Extract Findings from Tool Output*
- `man grep`, `man 7 regex`
- Luyện regex trực quan: <https://regex101.com> (chọn chế độ POSIX/ERE gần giống grep nhất)

---

➡️ **Tiếp theo:** làm [KALI-LAB/c3-b2/lab.md](../../KALI-LAB/c3-b2/lab.md) (trên Kali: `cd ~/learn-linux/c3-b2`)
