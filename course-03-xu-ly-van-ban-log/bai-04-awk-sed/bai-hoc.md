# Bài 4 · awk và sed

> **Course 3: Xử lý văn bản & phân tích log** · Mã bài: `c3-b4` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Hiểu cách `awk` đọc từng dòng, tách cột (`$1`, `$NF`) và chạy theo mẫu `điều-kiện { hành-động }`.
- Lọc dòng theo điều kiện số và chữ, tính tổng, đếm, gom nhóm bằng mảng trong `awk`.
- Đổi định dạng output của công cụ (ví dụ kết quả nmap) sang CSV.
- Dùng `sed` để thay thế (`s///g`), xoá dòng (`/mẫu/d`), in một khoảng dòng (`-n '5,10p'`).
- Sửa file tại chỗ an toàn với `sed -i.bak`.

## 🛡️ Vì sao quan trọng với cybersecurity

`cut` và `sort` trả lời được "cái gì xuất hiện nhiều nhất", nhưng nhiều câu hỏi điều tra cần **tính toán**: IP nào đã tải về tổng cộng bao nhiêu MB (dấu hiệu rò rỉ dữ liệu)? Có bao nhiêu request lỗi từ mỗi IP? Đó là việc của `awk`. Còn `sed` là "bút xoá" của người làm bảo mật: **che mật khẩu, token** trước khi gửi log hay báo cáo cho bên thứ ba, sửa hàng loạt file cấu hình khi hardening (ví dụ đổi `PermitRootLogin yes` thành `no`). Pentester cũng dùng `awk` để biến output của nmap, gobuster thành danh sách mục tiêu cho công cụ tiếp theo.

## 📘 Lý thuyết

### 1. Cách awk làm việc

```text
awk 'điều-kiện { hành-động }' file
```

awk đọc file **từng dòng**. Mỗi dòng được tách thành các cột theo khoảng trắng:

| Biến | Ý nghĩa |
|---|---|
| `$0` | Cả dòng |
| `$1`, `$2`... | Cột 1, cột 2... |
| `$NF` | Cột cuối cùng (NF = số cột) |
| `NR` | Số thứ tự dòng hiện tại |
| `-F':'` | Đổi dấu phân cách (ở đây là `:`) |

Khác với `cut`, awk coi **nhiều dấu cách liền nhau là một**, nên dữ liệu căn lề kiểu bảng (như output nmap) vẫn tách đúng.

> ℹ️ Kali dùng **mawk** làm `awk` mặc định. Mọi ví dụ trong giáo trình đều chạy được trên mawk. Một số hàm chỉ có ở gawk (như `gensub`, `strftime`) thì không dùng được.

### 2. In cột và lọc dòng

```bash
awk '{ print $1, $4 }' traffic.log            # in cột 1 và 4 (dấu phẩy = 1 dấu cách)
awk -F: '{ print $1, $7 }' /etc/passwd        # user và shell
awk '$4 >= 400' traffic.log                   # chỉ dòng có cột 4 >= 400 (không cần { })
awk '$1 == "10.0.0.20"' traffic.log           # so sánh chuỗi
awk '/admin/' traffic.log                     # dòng chứa "admin" (giống grep)
awk '$3 ~ /\.php$/' traffic.log               # cột 3 khớp regex
awk 'NR >= 5 && NR <= 8' traffic.log          # dòng 5 tới 8
awk '{ printf "%-12s %s\n", $1, $3 }' f       # in có căn lề
```

### 3. Tính toán: biến, END, mảng

```bash
# Tổng bytes (cột 5) của mọi request
awk '{ s += $5 } END { print s }' traffic.log

# Đếm request lỗi
awk '$4 >= 400 { n++ } END { print n }' traffic.log

# Tổng bytes theo TỪNG IP: dùng mảng (key = IP)
awk '{ t[$1] += $5 } END { for (ip in t) print ip, t[ip] }' traffic.log
```

- `END { ... }` chạy **một lần** sau khi đọc hết file.
- `BEGIN { ... }` chạy một lần **trước** khi đọc dòng đầu, hay dùng để in tiêu đề.
- Biến chưa gán có giá trị 0 hoặc rỗng, không cần khai báo.
- `for (k in mảng)` duyệt theo thứ tự **ngẫu nhiên**. Cần thứ tự thì nối thêm `| sort`.

### 4. Ghi nhớ trạng thái giữa các dòng

Output nmap ghi IP ở một dòng, cổng ở các dòng sau. awk xử lý bằng cách **nhớ IP vào biến**:

```bash
awk '/^Nmap scan report/ { ip = $NF }
     $2 == "open"        { split($1, a, "/"); print ip "," a[1] "," $3 }' scan.txt
```

`split($1, a, "/")` tách `22/tcp` thành `a[1]="22"`, `a[2]="tcp"`.

### 5. sed: thay thế

```bash
sed 's/cũ/mới/' f            # thay lần xuất hiện ĐẦU TIÊN trên mỗi dòng
sed 's/cũ/mới/g' f           # thay TẤT CẢ (g = global)
sed 's#/var/www#/srv/www#g' f   # đổi dấu phân cách khi mẫu có dấu /
sed -E 's/(password=).*/\1****/' f   # -E: regex mở rộng; \1 = nhóm đầu tiên
```

Mặc định sed **chỉ in kết quả ra màn hình**, không đụng vào file.

### 6. sed: xoá và in dòng

```bash
sed '/^#/d' f                # xoá dòng bắt đầu bằng #
sed '/^$/d' f                # xoá dòng trống
sed -e '/^#/d' -e '/^$/d' f  # nhiều lệnh cùng lúc
sed -n '5,10p' f             # chỉ in dòng 5 tới 10 (-n: không in mặc định)
sed -n '/ERROR/p' f          # chỉ in dòng chứa ERROR (giống grep)
```

### 7. Sửa file tại chỗ, an toàn

```bash
sed -i.bak 's/PermitRootLogin yes/PermitRootLogin no/' sshd_config
```

- `-i` sửa thẳng vào file. `-i.bak` sửa và **giữ bản gốc** ở `sshd_config.bak`.
- Quy trình an toàn: chạy **không có `-i`** để xem trước kết quả, đúng rồi mới thêm `-i.bak`.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `awk '{print $1}'` | In cột | `awk '{print $1,$NF}' f` |
| `awk -F:` | Đổi dấu phân cách | `awk -F: '{print $1}' /etc/passwd` |
| `awk 'đk'` | Lọc dòng | `awk '$4 >= 400' f` |
| `awk '{s+=$5} END{print s}'` | Tính tổng | |
| `awk '{t[$1]+=$5} END{...}'` | Gom nhóm bằng mảng | |
| `sed 's/a/b/g'` | Thay thế tất cả | `sed 's/http:/https:/g' f` |
| `sed '/mẫu/d'` | Xoá dòng khớp | `sed '/^#/d' f` |
| `sed -n 'a,bp'` | In khoảng dòng | `sed -n '1,5p' f` |
| `sed -i.bak` | Sửa tại chỗ + sao lưu | `sed -i.bak 's/x/y/' f` |

## ⚠️ Lỗi hay gặp

- **Dùng nháy kép cho chương trình awk**: shell sẽ thay `$1` bằng đối số của chính shell. Luôn viết `awk '...'` trong **nháy đơn**.
- **Quên cờ `g`**: dòng có hai chỗ cần thay thì chỉ chỗ đầu được đổi.
- **Xoá nhầm vì mẫu thiếu `^`**: `sed '/#/d'` xoá cả dòng `smtp_password=MailPass#2024`. Chú thích là dòng **bắt đầu** bằng `#`: `/^#/d`.
- **Chạy `sed -i` ngay mà không xem trước**: sai là mất dữ liệu. Xem trước, hoặc luôn dùng `-i.bak`.
- **So sánh chuỗi không có nháy kép trong awk**: `$1 == 10.0.0.5` sai cú pháp. Viết `$1 == "10.0.0.5"`.

## ✅ Tự kiểm tra nhanh

1. `$NF` trong awk là gì?
   <details><summary>Đáp án</summary>Giá trị của cột cuối cùng trên dòng hiện tại (NF là số cột).</details>
2. Viết lệnh awk đếm số dòng có cột 4 bằng 404.
   <details><summary>Đáp án</summary><code>awk '$4 == 404 { n++ } END { print n }' file</code></details>
3. `sed 's/a/b/'` và `sed 's/a/b/g'` khác nhau thế nào?
   <details><summary>Đáp án</summary>Không có <code>g</code> chỉ thay lần xuất hiện đầu tiên trên mỗi dòng. Có <code>g</code> thì thay tất cả.</details>
4. Vì sao nên che mật khẩu bằng `sed` trước khi gửi log cho bên ngoài?
   <details><summary>Đáp án</summary>Log và file cấu hình hay chứa mật khẩu, token, API key. Gửi nguyên văn là tự tạo ra một vụ rò rỉ mới.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 11 – Lab 4 Phân tích log nhạy cảm (không ghi mật khẩu, token vào log)
- LabEx: *Shell for Beginners*
- `man awk` (trên Kali là `man mawk`), `man sed`
- *The AWK Programming Language* (Aho, Kernighan, Weinberger), sách gốc của awk

---

➡️ **Tiếp theo:** làm [KALI-LAB/c3-b4/lab.md](../../KALI-LAB/c3-b4/lab.md) (trên Kali: `cd ~/learn-linux/c3-b4`)
