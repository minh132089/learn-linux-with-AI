# Bài 3 · cut, sort, uniq: thống kê dữ liệu

> **Course 3: Xử lý văn bản & phân tích log** · Mã bài: `c3-b3` · ⏱ ~1,5 giờ · Độ khó: ★★☆☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Cắt lấy đúng cột cần thiết bằng `cut -d -f`.
- Sắp xếp theo chữ, theo số, theo cột bằng `sort` (`-n`, `-r`, `-u`, `-k`, `-t`).
- Đếm tần suất bằng `uniq -c` và hiểu vì sao **phải `sort` trước `uniq`**.
- Biến đổi ký tự bằng `tr`, nối dòng bằng `paste`, đếm bằng `wc`.
- Thuộc lòng công thức thống kê kinh điển: `sort | uniq -c | sort -nr | head`.

## 🛡️ Vì sao quan trọng với cybersecurity

Khi một web server bị quét hay bị tấn công, log truy cập có thể dài hàng trăm nghìn dòng. Câu hỏi đầu tiên của người điều tra luôn là **thống kê**: IP nào gửi nhiều request nhất? Bao nhiêu request trả về 404 (dấu hiệu dò đường dẫn)? Có user agent nào là công cụ quét như `gobuster`, `sqlmap`, `nikto` không? URL nào bị nhắm nhiều nhất? Bộ ba `cut | sort | uniq` trả lời những câu đó trong vài giây, không cần SIEM hay Excel. Pentester cũng dùng chúng để tổng hợp kết quả quét từ nhiều máy.

## 📘 Lý thuyết

### 1. Giải phẫu một dòng log web (định dạng Apache/Nginx "combined")

```text
45.33.32.156 - - [10/Dec/2026:09:16:31 +0700] "GET /.env HTTP/1.1" 404 209 "-" "gobuster/3.6"
```

Nếu cắt theo **dấu cách**:

| Cột | Giá trị | Ý nghĩa |
|---|---|---|
| 1 | `45.33.32.156` | IP người gửi |
| 4 | `[10/Dec/2026:09:16:31` | Thời gian |
| 6 | `"GET` | Phương thức |
| 7 | `/.env` | URL |
| 9 | `404` | Mã trạng thái |
| 10 | `209` | Dung lượng phản hồi (bytes) |

User agent chứa dấu cách nên không cắt theo dấu cách được. Cắt theo **dấu nháy kép** `"` thì nó là **cột 6**.

### 2. cut: lấy cột

```bash
cut -d' ' -f1 access.log         # cột 1 (IP), phân cách bằng dấu cách
cut -d' ' -f7,9 access.log       # cột 7 và 9
cut -d':' -f1,7 /etc/passwd      # user và shell
cut -d'"' -f6 access.log         # user agent (phân cách bằng ")
cut -c1-15 auth.log              # 15 ký tự đầu (theo vị trí ký tự)
```

> ⚠️ `cut` coi **mỗi** dấu cách là một lần phân cách. Nếu dữ liệu có nhiều dấu cách liền nhau thì cột bị lệch. Khi đó dùng `tr -s ' '` trước, hoặc dùng `awk` (bài sau).

### 3. sort: sắp xếp

```bash
sort ips.txt                 # theo thứ tự chữ (mặc định)
sort -n so.txt               # theo GIÁ TRỊ số (10 đứng sau 9)
sort -nr so.txt              # số, giảm dần
sort -u ips.txt              # sắp xếp và bỏ trùng
sort -t' ' -k10,10n log      # theo cột 10, kiểu số, phân cách dấu cách
sort -t: -k3,3n /etc/passwd  # theo UID (cột 3, phân cách bởi :)
```

Vì sao cần `-n`: sắp theo chữ thì `100` đứng trước `9` (vì ký tự `1` < `9`).

### 4. uniq: gộp dòng trùng **liền kề**

```bash
sort ips.txt | uniq        # bỏ trùng (giống sort -u)
sort ips.txt | uniq -c     # đếm số lần mỗi dòng xuất hiện
sort ips.txt | uniq -d     # chỉ những dòng bị trùng
```

> 💡 `uniq` chỉ gộp các dòng **giống nhau và nằm sát nhau**. Không `sort` trước thì `A B A` vẫn còn hai chữ `A`. Vì vậy luôn `sort | uniq`.

### 5. Công thức thống kê kinh điển

```bash
cut -d' ' -f1 access.log | sort | uniq -c | sort -nr | head -5
```

Output mẫu (từ một log khác, không phải log trong lab):

```text
    812 185.191.171.4
    233 66.249.66.1
     97 10.0.0.21
     41 172.16.5.9
     12 192.168.1.77
```

Đọc từ trái sang phải: **lấy cột → gom nhóm → đếm → xếp giảm dần → lấy top**. Thay `-f1` bằng `-f7` là ra top URL, bằng `-f9` là ra thống kê mã trạng thái.

### 6. tr, wc, paste

```bash
tr 'a-z' 'A-Z' < f          # đổi chữ thường thành hoa
tr -d '\r' < win.txt        # xoá ký tự \r (file từ Windows)
tr -s ' ' < f               # gộp nhiều dấu cách thành một
wc -l f                     # đếm dòng (-w: từ, -c: byte)
paste -sd, list.txt         # nối mọi dòng thành một, ngăn bởi dấu phẩy
```

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `cut -d -f` | Lấy cột theo dấu phân cách | `cut -d: -f1 /etc/passwd` |
| `cut -c` | Lấy theo vị trí ký tự | `cut -c1-15 log` |
| `sort -n / -r` | Sắp theo số / đảo ngược | `sort -nr` |
| `sort -u` | Sắp xếp + bỏ trùng | `sort -u ips.txt` |
| `sort -t -k` | Sắp theo cột | `sort -t' ' -k10,10n` |
| `uniq -c` | Đếm dòng trùng liền kề | `sort \| uniq -c` |
| `tr` | Đổi/xoá ký tự | `tr -d '\r'` |
| `paste -sd,` | Nối dòng | `paste -sd, f` |
| `wc -l` | Đếm dòng | `wc -l < f` |

## ⚠️ Lỗi hay gặp

- **`uniq -c` mà quên `sort`**: số đếm bị chia nhỏ, cùng một IP xuất hiện nhiều lần trong kết quả.
- **Sắp số mà quên `-n`**: `sort -r` xếp `9` trên `70`. Dùng `sort -nr`.
- **Đếm sai cột**: in thử `head -1 access.log | cut -d' ' -f9` để chắc chắn mình lấy đúng cột trước khi thống kê.
- **`-k10` khác `-k10,10`**: `-k10` nghĩa là "từ cột 10 tới hết dòng". Viết `-k10,10` để chỉ dùng đúng cột 10.
- **Kết quả `uniq -c` có dấu cách ở đầu**: muốn lấy riêng giá trị thì thêm `awk '{print $2}'` (hoặc `tr -s ' ' | cut -d' ' -f3`).

## ✅ Tự kiểm tra nhanh

1. Vì sao phải `sort` trước `uniq -c`?
   <details><summary>Đáp án</summary><code>uniq</code> chỉ gộp các dòng trùng nằm liền nhau. <code>sort</code> đưa các dòng giống nhau lại cạnh nhau.</details>
2. Lệnh nào cho ra 3 URL bị request nhiều nhất trong `access.log`?
   <details><summary>Đáp án</summary><code>cut -d' ' -f7 access.log | sort | uniq -c | sort -nr | head -3</code></details>
3. Một IP có rất nhiều request trả về 404 và user agent `gobuster/3.6`. Đó là dấu hiệu gì?
   <details><summary>Đáp án</summary>Có người đang dùng công cụ dò thư mục/file ẩn (directory brute-force) để tìm trang quản trị, file backup, file <code>.env</code>...</details>
4. Lấy user agent từ log combined bằng `cut` thế nào?
   <details><summary>Đáp án</summary><code>cut -d'"' -f6 access.log</code></details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 13 – Phân tích Web Server Log (nhiều 404, 401, 403)
- LabEx: *Linux Commands Practice Online*
- `man cut`, `man sort`, `man uniq`, `man tr`

---

➡️ **Tiếp theo:** làm [KALI-LAB/c3-b3/lab.md](../../KALI-LAB/c3-b3/lab.md) (trên Kali: `cd ~/learn-linux/c3-b3`)
