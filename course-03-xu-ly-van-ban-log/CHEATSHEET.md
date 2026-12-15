# Cheatsheet · Course 3: Xử lý văn bản & phân tích log

> Tổng hợp nhanh 5 bài (`c3-b1` → `c3-b5`) — tra cứu khi làm lab.

---

## 1. Chuyển hướng & Pipe (`c3-b1`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `cmd > f` | Ghi đè stdout vào file | File đã có bị xoá trắng, không hỏi |
| `cmd >> f` | Nối thêm stdout vào cuối file | An toàn với file quan trọng |
| `cmd 2> f` | Chỉ stderr (lỗi) vào file | |
| `cmd &> f` | Gộp stdout + stderr vào một file | Cách cũ: `cmd > f 2>&1` |
| `2>/dev/null` | Vứt bỏ mọi thông báo lỗi | Ghi gì vào `/dev/null` cũng biến mất |
| `<` | Lấy stdin từ file | `wc -l < f` chỉ in con số |
| `\|` | Nối stdout của lệnh trái thành stdin lệnh phải | Chỉ stdout đi qua, lỗi vẫn ra màn hình |
| `tee` | Vừa hiện kết quả vừa lưu file | `-a`: nối thêm thay vì ghi đè |
| `xargs` | Biến từng dòng stdin thành đối số | `-n 1` một đối số/lần; `-I {}` đặt vào chỗ `{}` |

> ⚠️ `sort file > file` làm file rỗng: shell xoá file đích trước khi lệnh đọc. Ghi ra file khác rồi `mv` lại.

### 🧩 `>` `2>` — chuyển hướng stdout và lỗi

**Khuôn:** `cmd > <FILE_OUT> 2> <FILE_LOI>`

Ví dụ mổ xẻ: `ls -la /etc > ds.txt 2> loi.txt`

| Mảnh | Nghĩa |
|---|---|
| `ls` | Liệt kê file |
| `-la` | Chi tiết, cả file ẩn |
| `/etc` | Thư mục cần liệt kê |
| `>` | Chuyển stdout (kết quả) vào file, ghi đè |
| `ds.txt` | File chứa kết quả |
| `2>` | Chuyển stderr (lỗi) vào file riêng |
| `loi.txt` | File chứa thông báo lỗi |

**Đọc thành câu:** "Liệt kê chi tiết `/etc`, ghi kết quả vào `ds.txt`, còn lỗi thì ghi vào `loi.txt`."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: lưu danh sách file vào ds.txt (ghi đè)
ls -la /etc > ds.txt
# Vừa: lấy ngày giờ nối thêm vào cuối log
date >> log.txt
# Khó: tìm file .conf, lỗi ghi riêng vào loi.txt, màn hình chỉ còn kết quả
find /etc -name "*.conf" 2> loi.txt
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `cmd 2>&1 > f` | `cmd > f 2>&1` hoặc `cmd &> f` | `2>&1` trỏ stderr tới chỗ stdout đang trỏ; viết sai thứ tự thì lỗi vẫn ra màn hình |
| `ls > ds.txt` khi cần giữ dữ liệu cũ | `ls >> ds.txt` | `>` ghi đè không hỏi, mất dữ liệu cũ |

### 🧩 `|` — pipe nối nhiều lệnh

**Khuôn:** `cmd1 | cmd2 | cmd3`

Ví dụ mổ xẻ: `cat /etc/passwd | grep bash | wc -l`

| Mảnh | Nghĩa |
|---|---|
| `cat` | In nguyên nội dung file |
| `/etc/passwd` | File danh sách user |
| `grep` | Lọc ra các dòng khớp mẫu |
| `bash` | Mẫu tìm: shell là bash |
| `wc` | Đếm |
| `-l` | Đếm số dòng |
| `\|` | Đưa stdout của lệnh trái thành stdin của lệnh phải |

**Đọc thành câu:** "In `/etc/passwd`, lọc các dòng có bash, rồi đếm số dòng — ra số user dùng bash."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: xem tiến trình nào liên quan ssh
ps aux | grep ssh
# Vừa: đếm số dòng chứa 404 trong log web
grep "404" access.log | wc -l
# Khó: quét localhost, vừa xem kết quả vừa lưu file báo cáo
nmap -sV 127.0.0.1 | tee scan.txt
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| Nghĩ pipe bắt cả lỗi: `cmd \| grep x` muốn lọc lỗi | `cmd 2>&1 \| grep x` | Pipe chỉ chuyển stdout; stderr vẫn tràn ra màn hình |
| `cat list.txt \| xargs rm` với tên file có dấu cách | `find . -name "*.tmp" -print0 \| xargs -0 rm` | `xargs` tách theo dấu cách thường; `-print0`/`-0` xử lý tên an toàn |

---

## 2. grep & regex (`c3-b2`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `grep -i "từ" f` | Không phân biệt hoa/thường | |
| `grep -v "từ" f` | In các dòng KHÔNG khớp | `grep -v '^#'` bỏ dòng chú thích |
| `grep -c "từ" f` | Đếm số dòng khớp | Một dòng có 3 lần khớp vẫn tính 1 |
| `grep -n "từ" f` | Kèm số thứ tự dòng | |
| `grep -o "mẫu" f` | Chỉ in phần khớp, mỗi phần một dòng | Kết hợp `-E` và `sort -u` để trích IOC |
| `grep -E "a\|b" f` | Regex mở rộng (ERE) | `+ ? { } \| ( )` viết thẳng, không cần `\` |
| `grep -w "từ" f` | Khớp nguyên từ | `root` không khớp `chroot` |
| `grep -r "từ" THƯ_MỤC` | Tìm đệ quy | Thêm `2>/dev/null` giấu lỗi |
| `grep -A2 / -B1 / -C3` | Kèm 2 dòng sau / 1 dòng trước / cả hai | Đọc ngữ cảnh quanh dòng lỗi |

> 💡 Luôn đặt mẫu regex trong nháy đơn `'...'` để shell không "ăn" mất `*`, `$`, `?`.

### 🧩 `grep -Eo` — trích IP ra khỏi file lộn xộn

**Khuôn:** `grep -Eo '<REGEX>' <FILE> | sort -u`

Ví dụ mổ xẻ: `grep -Eo '([0-9]{1,3}\.){3}[0-9]{1,3}' leak.txt | sort -u`

| Mảnh | Nghĩa |
|---|---|
| `grep` | Lọc dòng theo mẫu |
| `-Eo` | Hai tuỳ chọn gộp: `-E` regex mở rộng, `-o` chỉ in phần khớp |
| `'([0-9]{1,3}\.){3}[0-9]{1,3}'` | Mẫu IPv4: 1–3 chữ số + dấu chấm, lặp 3 lần, rồi nhóm số cuối |
| `leak.txt` | File cần trích |
| `sort` | Sắp xếp các kết quả |
| `-u` | Bỏ trùng, chỉ giữ một bản |
| `\|` | Nối kết quả của `grep` sang `sort` |

**Đọc thành câu:** "Trích mọi chuỗi dạng IP trong `leak.txt`, sắp xếp rồi bỏ trùng."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: đếm số dòng có chứa 404
grep -c "404" access.log
# Vừa: in dòng không phải chú thích và không trống
grep -Ev '^[[:space:]]*(#|$)' app.conf
# Khó: trích email không trùng từ bản dump
grep -Eo '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' leak.txt | sort -u
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `grep '[0-9]+' f` | `grep -E '[0-9]+' f` | Không có `-E` thì `+` chỉ là dấu cộng bình thường: lệnh đi tìm "một chữ số rồi tới dấu `+`", không phải "một hay nhiều chữ số" |
| `grep example.com f` | `grep 'example\.com' f` | Dấu chấm trong regex khớp MỌI ký tự; phải thoát bằng `\.` |
| `grep -c` để đếm số lần xuất hiện IP | `grep -o ... \| wc -l` | `-c` đếm số DÒNG khớp, một dòng 3 IP vẫn là 1 |

### 🧩 `grep -v` — loại bỏ dòng nhiễu

**Khuôn:** `grep -v '<MẪU>' <FILE>`

Ví dụ mổ xẻ: `grep -vn "^#" app.conf`

| Mảnh | Nghĩa |
|---|---|
| `grep` | Lọc dòng theo mẫu |
| `-vn` | Hai tuỳ chọn gộp: `-v` đảo ngược (dòng KHÔNG khớp), `-n` kèm số dòng |
| `"^#"` | Mẫu: dòng BẮT ĐẦU bằng dấu `#` (dòng chú thích) |
| `app.conf` | File cấu hình cần lọc |

**Đọc thành câu:** "In các dòng không phải chú thích của `app.conf`, kèm số dòng."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: bỏ các dòng chứa 404, chỉ xem phần còn lại
grep -v "404" access.log
# Vừa: tìm ERROR kèm 2 dòng phía sau để đọc ngữ cảnh
grep -n -A 2 "ERROR" server.log
# Khó: đếm số user dùng bash trong /etc/passwd
grep bash /etc/passwd | grep -vc '^#'
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `grep "^ERROR" f` mong thấy mọi chỗ có ERROR | `grep "ERROR" f` | `^` neo vào ĐẦU dòng; dòng `WARN ... ERROR count` không bắt đầu bằng ERROR |

---

## 3. cut, sort, uniq: thống kê (`c3-b3`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `cut -d: -f1 f` | Lấy cột theo dấu phân cách | `-f1,7` lấy 2 cột |
| `cut -c1-15 f` | Lấy theo vị trí ký tự | 15 ký tự đầu mỗi dòng |
| `sort f` | Sắp theo thứ tự chữ | Mặc định |
| `sort -n` / `sort -nr` | Sắp theo GIÁ TRỊ số / giảm dần | Không `-n` thì `100` đứng trước `9` |
| `sort -u f` | Sắp xếp và bỏ trùng | |
| `sort -t' ' -k10,10n f` | Sắp theo cột 10, kiểu số | `-k10` là "từ cột 10 tới hết dòng" |
| `sort \| uniq -c` | Đếm tần suất mỗi dòng | `uniq` chỉ gộp dòng TRÙNG LIỀN KỀ nên phải sort trước |
| `sort \| uniq -d` | Chỉ in các dòng bị trùng | |
| `tr -d '\r'` | Xoá ký tự `\r` (file từ Windows) | `tr -s ' '` gộp dấu cách thừa |
| `paste -sd, f` | Nối mọi dòng thành một, cách bởi dấu phẩy | |
| `wc -l f` | Đếm dòng | `-w`: từ, `-c`: byte |

### 🧩 `cut -d -f` — lấy cột từ log

**Khuôn:** `cut -d'<DẤU_PHÂN_CÁCH>' -f<SỐ_CỘT> <FILE>`

Ví dụ mổ xẻ: `cut -d: -f1,7 /etc/passwd`

| Mảnh | Nghĩa |
|---|---|
| `cut` | Lệnh cắt lấy cột |
| `-d:` | Dấu phân cách giữa các cột là dấu hai chấm |
| `-f1,7` | Lấy cột 1 (user) và cột 7 (shell) |
| `/etc/passwd` | File cần cắt |

**Đọc thành câu:** "Cắt `/etc/passwd` theo dấu `:`, lấy cột 1 và 7."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: chỉ lấy cột user trong /etc/passwd
cut -d: -f1 /etc/passwd
# Vừa: lấy cột 7 (URL) và 9 (mã trạng thái) từ log web, phân cách là dấu cách
cut -d' ' -f7,9 access.log
# Khó: lấy 15 ký tự đầu mỗi dòng log xác thực
cut -c1-15 auth.log
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `cut -d' ' -f9` khi log có nhiều dấu cách liền nhau | `tr -s ' ' \| cut -d' ' -f9` hoặc dùng `awk` | `cut` coi MỖI dấu cách là một lần phân cách, dữ liệu căn lề sẽ lệch cột |

### 🧩 `sort | uniq -c | sort -nr` — công thức thống kê kinh điển

**Khuôn:** `sort <FILE> | uniq -c | sort -nr`

Ví dụ mổ xẻ: `sort ips.txt | uniq -c | sort -nr`

| Mảnh | Nghĩa |
|---|---|
| `sort` | Đưa các dòng giống nhau lại cạnh nhau |
| `ips.txt` | File dữ liệu cần đếm, mỗi dòng một IP |
| `uniq` | Lệnh gộp các dòng trùng LIỀN KỀ |
| `-c` | In số lần xuất hiện trước mỗi dòng |
| `sort` | Sắp xếp lần hai kết quả đếm |
| `-nr` | Theo GIÁ TRỊ số (n), giảm dần (r) — nhiều nhất đứng đầu |
| `\|` | Nối stdout của lệnh trái thành stdin lệnh phải |

**Đọc thành câu:** "Sắp file IP, đếm mỗi IP xuất hiện bao nhiêu lần, rồi xếp từ nhiều xuống ít."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: sắp xếp và bỏ trùng IP
sort ips.txt | uniq
# Vừa: đếm tần suất mỗi dòng, giảm dần
sort ips.txt | uniq -c | sort -nr
# Khó: top 3 URL bị request nhiều nhất trong log web
cut -d' ' -f7 access.log | sort | uniq -c | sort -nr | head -3
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `uniq -c ips.txt` (quên `sort`) | `sort ips.txt \| uniq -c` | `uniq` chỉ gộp dòng trùng liền nhau; không sort thì một IP bị đếm nhiều lần |
| `sort -r` để xếp số | `sort -nr` | Sắp theo chữ thì `9` đứng trên `70` |

---

## 4. awk & sed (`c3-b4`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `awk '{print $1}' f` | In cột 1 của từng dòng | `$0` cả dòng, `$NF` cột cuối |
| `awk -F: '{print $1}' f` | Đổi dấu phân cách thành `:` | |
| `awk '$4 >= 400' f` | Lọc dòng có cột 4 ≥ 400 | Điều kiện đơn có thể bỏ `{ }` |
| `awk '/admin/' f` | Dòng chứa "admin" | Giống grep |
| `awk '{s+=$5} END{print s}' f` | Tính tổng cột 5 | `END` chạy một lần sau khi đọc hết file |
| `awk '{t[$1]+=$5} END{...}' f` | Gom nhóm theo cột 1 bằng mảng | `for (k in t)` duyệt thứ tự ngẫu nhiên |
| `sed 's/cũ/mới/g' f` | Thay thế, `g` = tất cả trong mỗi dòng | Mặc định chỉ in ra, không sửa file |
| `sed '/^#/d' f` | Xoá dòng bắt đầu bằng `#` | |
| `sed -n '5,10p' f` | Chỉ in dòng 5 đến 10 | |
| `sed -i.bak 's/x/y/' f` | Sửa tại chỗ, giữ bản gốc `.bak` | Luôn chạy không `-i` để xem trước trước khi sửa thật |

> ℹ️ Kali dùng `mawk` mặc định; các hàm chỉ có ở gawk (`gensub`, `strftime`) không dùng được.

### 🧩 `awk` — lọc theo điều kiện rồi tính toán

**Khuôn:** `awk '<ĐIỀU_KIỆN> { <HÀNH_ĐỘNG> } END { <IN_KẾT_QUẢ> }' <FILE>`

Ví dụ mổ xẻ: `awk '$4 >= 400 { n++ } END { print n }' traffic.log`

| Mảnh | Nghĩa |
|---|---|
| `awk` | Chương trình đọc file từng dòng và xử lý |
| `'$4 >= 400'` | Điều kiện: chỉ xử lý dòng có cột 4 (mã trạng thái) từ 400 trở lên |
| `{ n++ }` | Hành động cho dòng khớp: cộng 1 vào biến đếm `n` |
| `END { print n }'` | Sau khi đọc hết file, in giá trị `n`; dấu `'` là nháy đơn đóng chương trình awk |
| `traffic.log` | File log cần xử lý |

**Đọc thành câu:** "Trong `traffic.log`, đếm số dòng có mã trạng thái từ 400 trở lên rồi in kết quả."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: in cột 1 (IP) và cột 4 (mã trạng thái)
awk '{ print $1, $4 }' traffic.log
# Vừa: tổng bytes (cột 5) của mọi request
awk '{ s += $5 } END { print s }' traffic.log
# Khó: tổng bytes THEO TỪNG IP bằng mảng, key là $1
awk '{ t[$1] += $5 } END { for (ip in t) print ip, t[ip] }' traffic.log
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `awk "$4 >= 400" f` | `awk '$4 >= 400' f` | Trong nháy kép, shell thay `$4` bằng đối số của chính shell trước khi awk chạy; luôn dùng nháy đơn |
| `awk '$1 == 10.0.0.5' f` | `awk '$1 == "10.0.0.5"' f` | So sánh chuỗi bắt buộc có nháy kép bên trong |

### 🧩 `sed` — thay thế và sửa file an toàn

**Khuôn:** `sed -i.bak 's/<CŨ>/<MỚI>/g' <FILE>`

Ví dụ mổ xẻ: `sed -i.bak 's/PermitRootLogin yes/PermitRootLogin no/' sshd_config`

| Mảnh | Nghĩa |
|---|---|
| `sed` | Chương trình xử lý văn bản theo dòng |
| `-i.bak` | Sửa thẳng vào file, đồng thời giữ bản gốc ở file `.bak` |
| `'s/PermitRootLogin yes/PermitRootLogin no/'` | Lệnh thay thế `s/cũ/mới`: đổi dòng cấu hình cho phép root đăng nhập thành không cho phép |
| `sshd_config` | File cấu hình SSH cần sửa |

**Đọc thành câu:** "Trong `sshd_config`, đổi `PermitRootLogin yes` thành `PermitRootLogin no`, sửa tại chỗ và giữ bản sao lưu."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: đổi mọi http: thành https: trên màn hình (chưa sửa file)
sed 's/http:/https:/g' links.txt
# Vừa: xoá các dòng chú thích bắt đầu bằng #
sed '/^#/d' app.conf
# Khó: che phần sau dấu = của password, sửa tại chỗ có backup
sed -i.bak -E 's/(password=).*/\1****/' app.conf
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `sed -i 's/x/y/' f` khi chưa xem trước | Chạy không `-i` trước, đúng rồi mới dùng `-i.bak` | `-i` sửa ngay vào file, sai là mất dữ liệu |
| `sed '/#/d' f` muốn bỏ chú thích | `sed '/^#/d' f` | Không có `^` thì dòng `smtp_password=Mail#2024` cũng bị xoá |
| `sed 's/cũ/mới/' f` mong thay mọi chỗ | `sed 's/cũ/mới/g' f` | Thiếu `g` chỉ thay lần đầu tiên trên mỗi dòng |

---

## 5. Dự án: điều tra auth.log bị brute-force (`c3-b5`)

| Lệnh / vị trí | Tác dụng | Ghi chú |
|---|---|---|
| `/var/log/auth.log` | Log xác thực trên Debian/Ubuntu có rsyslog | RHEL: `/var/log/secure` |
| `journalctl -u ssh` | Log SSH trên Kali mới | Kali mặc định không có `auth.log` |
| `zgrep` / `zcat` | Đọc log cũ nén `.gz` | Thay cho `grep` / `cat` |
| `grep -c 'Failed password'` | Đếm lần đăng nhập thất bại | Mỗi lần thử user lạ sinh 2 dòng, chỉ đếm dòng này |
| `grep -F 'IP'` | Lọc theo IP nguyên văn | `-F`: dấu chấm là chữ thường, không phải regex |
| `grep -E 'a\|b\|c'` | Lọc nhiều loại sự kiện một lần | Dòng thời gian: `Accepted\|sudo:\|useradd\|usermod` |
| `sort \| uniq -c \| sort -nr` | Xếp hạng top IP tấn công, top user bị nhắm | Công thức bài 3 |
| `awk` tìm theo `from` | Bền vững hơn cột cố định | IP đứng NGAY SAU `from`, username đứng NGAY TRƯỚC |

> Quy trình 6 bước: phạm vi → ai tấn công → nhắm vào đâu → có `Accepted` thành công không → sau khi vào làm gì (`sudo`, `useradd`, `wget`...) → báo cáo (tóm tắt, dòng thời gian, IOC, khuyến nghị).

### 🧩 `grep -c` — đếm sự kiện điều tra

**Khuôn:** `grep -c '<MẪU>' <FILE>`

Ví dụ mổ xẻ: `grep -c 'Failed password' auth.log`

| Mảnh | Nghĩa |
|---|---|
| `grep` | Lọc dòng theo mẫu |
| `-c` | Chỉ in SỐ DÒNG khớp, không in nội dung |
| `'Failed password'` | Mẫu: các dòng báo sai mật khẩu SSH |
| `auth.log` | File log xác thực cần đếm |

**Đọc thành câu:** "Đếm xem có bao nhiêu lần ai đó nhập sai mật khẩu trong `auth.log`."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: đếm số lần thất bại
grep -c 'Failed password' auth.log
# Vừa: xem toàn bộ dòng của một IP cụ thể, dấu chấm là chấm thật
grep -F '1.2.3.4' auth.log
# Khó: dựng dòng thời gian các sự kiện quan trọng (giữ nguyên thứ tự trong log)
grep -E 'Accepted|sudo:|useradd|usermod' auth.log
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `grep 185.220.101.47 auth.log` | `grep -F '185.220.101.47' auth.log` | Không có `-F` thì dấu chấm trong IP khớp MỌI ký tự, có thể dính IP khác |
| Đếm cả `Invalid user` lẫn `Failed password for invalid user` | Chỉ đếm `'Failed password'` | Mỗi lần thử user không tồn tại sinh 2 dòng, đếm cả hai bị nhân đôi |

### 🧩 `awk` tìm theo từ khoá `from` — lấy IP kẻ tấn công

**Khuôn:** `awk '/<MẪU>/ { for (i = 1; i < NF; i++) if ($i == "from") print $(i+1) }' <FILE>`

Ví dụ mổ xẻ: `awk '/Failed password/ { for (i = 1; i < NF; i++) if ($i == "from") print $(i+1) }' auth.log`

| Mảnh | Nghĩa |
|---|---|
| `awk` | Chương trình đọc file từng dòng |
| `'/Failed password/'` | Chỉ xử lý các dòng báo sai mật khẩu |
| `{ ... }'` | Khối hành động cho mỗi dòng khớp; `'` là nháy đơn đóng chương trình awk |
| `for (i = 1; i < NF; i++)` | Duyệt từng cột từ 1 tới cột cuối (NF = số cột) |
| `if ($i == "from")` | Tìm đúng cột có giá trị là chữ `from` |
| `print $(i+1)` | In cột ngay sau `from` — chính là IP của lần thất bại |
| `auth.log` | File log cần đọc |

**Đọc thành câu:** "Với mọi dòng thất bại, tìm chữ `from` rồi in IP đứng ngay sau nó."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: liệt kê mọi lần thất bại (thông điệp đầy đủ)
grep 'Failed password' auth.log
# Vừa: lấy IP của mọi lần thất bại, mỗi IP một dòng
awk '/Failed password/ { for (i = 1; i < NF; i++) if ($i == "from") print $(i+1) }' auth.log
# Khó: xếp hạng IP thất bại nhiều nhất
awk '/Failed password/ { for (i = 1; i < NF; i++) if ($i == "from") print $(i+1) }' auth.log | sort | uniq -c | sort -nr
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `awk '{print $9}'` cố định lấy username | Dùng cách tìm theo `from` như trên | Dòng có `invalid user` thì cột dịch chuyển, `$9` lúc ra username lúc ra chữ `invalid` |
| Coi mọi IP có `Failed password` là kẻ tấn công | Kiểm tra xem IP đó có `Accepted` hợp lệ ngay sau đó không | Nhân viên gõ nhầm rồi vào bằng khoá là chuyện bình thường |
