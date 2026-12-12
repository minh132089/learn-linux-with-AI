# Bài 4 · Netcat: con dao đa năng

> **Course 5: Mạng trên Linux cho pentest** · Mã bài: `c5-b4` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Biết trên Kali có những bản netcat nào và cú pháp khác nhau ra sao.
- Dùng `nc` để kết nối tới một dịch vụ, đọc **banner**, gõ lệnh trực tiếp với dịch vụ.
- Dùng `nc -l` để lắng nghe và nhận dữ liệu gửi tới.
- Kiểm tra nhanh cổng mở bằng `nc -z` và chuyển file qua TCP, xác minh bằng `sha256sum`.

## 🛡️ Vì sao quan trọng với cybersecurity

Netcat được gọi là "con dao quân đội Thuỵ Sĩ" của mạng: nó chỉ làm một việc là **đọc/ghi dữ liệu thô qua TCP/UDP**, nhưng từ đó làm được rất nhiều thứ. Pentester dùng nó để **banner grabbing** (dịch vụ tự khai tên và phiên bản, giúp tra lỗ hổng), để nói chuyện trực tiếp với dịch vụ khi không có client chuyên dụng, để kiểm tra cổng nhanh, và để chuyển file giữa các máy trong lab.

Blue team cũng cần hiểu netcat, vì kẻ tấn công rất hay dùng nó. Một tiến trình `nc` lạ đang lắng nghe hoặc kết nối ra ngoài là dấu hiệu cần điều tra ngay (xem lại bài 2).

## 📘 Lý thuyết

### 1. Các phiên bản netcat trên Kali

| Lệnh | Bản | Ghi chú |
|---|---|---|
| `nc` | **netcat-traditional** (mặc định trên Kali) | Lắng nghe: `nc -l -p PORT`, có `-q` |
| `nc.openbsd` | netcat-openbsd | Lắng nghe: `nc -l PORT`, có `-N` |
| `ncat` | Bản của Nmap | Có `-k` (nhận nhiều kết nối), `--ssl` (mã hoá) |

Kiểm tra bản bạn đang dùng:

```bash
nc -h 2>&1 | head -n 3
ls -l /etc/alternatives/nc
```

```text
[v1.10-50]
connect to somewhere:   nc [-options] hostname port[s] [ports] ...
listen for inbound:     nc -l -p port [-options] [hostname] [port]
```

Các tuỳ chọn hay dùng (bản traditional):

| Tuỳ chọn | Ý nghĩa |
|---|---|
| `-v` | In thông tin kết nối (verbose) |
| `-n` | Không phân giải tên miền, chỉ dùng IP (nhanh hơn) |
| `-l -p PORT` | Lắng nghe ở cổng PORT |
| `-z` | Chỉ kiểm tra cổng mở hay không, không gửi dữ liệu |
| `-w GIÂY` | Thời gian chờ tối đa |
| `-q GIÂY` | Hết dữ liệu gửi (EOF) thì đợi GIÂY rồi đóng kết nối |
| `-u` | Dùng UDP thay vì TCP |

### 2. Kết nối tới dịch vụ và đọc banner

```bash
nc -nv 10.0.0.5 21
```

```text
(UNKNOWN) [10.0.0.5] 21 (ftp) open
220 (vsFTPd 3.0.3)
```

Dòng `220 (vsFTPd 3.0.3)` là **banner**: dịch vụ tự khai tên và phiên bản. Sau đó bạn **gõ trực tiếp** lệnh của giao thức (ví dụ `USER anonymous`) và Enter. Thoát bằng `Ctrl+C`.

Gửi một dòng rồi tự thoát:

```bash
echo "USER anonymous" | nc -nv -q 2 10.0.0.5 21
```

Nói chuyện HTTP "bằng tay":

```bash
printf 'GET / HTTP/1.0\r\nHost: 10.0.0.5\r\n\r\n' | nc -q 2 10.0.0.5 80
```

### 3. Lắng nghe: `nc -l`

```bash
nc -lvnp 9001          # traditional: chờ kết nối tới cổng 9001
```

```text
listening on [any] 9001 ...
connect to [127.0.0.1] from (UNKNOWN) [127.0.0.1] 51234
<dữ liệu bên kia gửi sẽ hiện ở đây>
```

Chat giữa 2 terminal (thử ngay trên một máy):

```bash
# Terminal A
nc -lvnp 9001
# Terminal B
nc 127.0.0.1 9001
```

Gõ ở terminal nào, chữ hiện ở terminal kia. Bản traditional chỉ nhận **một** kết nối rồi thoát.

### 4. Kiểm tra cổng nhanh: `nc -z`

```bash
nc -zvn -w 1 127.0.0.1 20-25
```

```text
(UNKNOWN) [127.0.0.1] 22 (ssh) open
(UNKNOWN) [127.0.0.1] 21 (ftp) : Connection refused
```

Tiện để kiểm tra vài cổng, nhưng **không thay được nmap** (bài 5).

### 5. Chuyển file qua TCP

```bash
# Máy nhận: lắng nghe và ghi mọi thứ nhận được vào file
nc -lvnp 9002 > nhan.txt

# Máy gửi: đẩy nội dung file vào kết nối, -q 1 để tự đóng khi gửi xong
nc -nv -q 1 127.0.0.1 9002 < gui.txt

# Kiểm tra file nguyên vẹn: hai hash phải giống hệt nhau
sha256sum gui.txt nhan.txt
```

> 💡 Netcat **không mã hoá** gì cả. Ai bắt gói tin trên đường truyền (bài 5) cũng đọc được nội dung. Cần mã hoá thì dùng `ncat --ssl` hoặc `scp` (Course 6).

### 6. Vì sao `nc` "treo" sau khi gửi xong?

Bản traditional đọc hết stdin xong vẫn **giữ kết nối** để chờ phía bên kia trả lời. Nếu bên kia cũng đang chờ bạn đóng, hai bên chờ nhau mãi. Cách xử lý:

- Bản traditional: thêm `-q 1` (đóng sau 1 giây kể từ khi hết dữ liệu).
- Bản openbsd: thêm `-N`.
- Hoặc bấm `Ctrl+C` khi đã chắc dữ liệu đi hết.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `nc HOST PORT` | Kết nối, gõ dữ liệu trực tiếp | `nc -nv 127.0.0.1 21` |
| `echo ... \| nc` | Gửi một dòng | `echo QUIT \| nc -q 1 host 21` |
| `nc -lvnp PORT` | Lắng nghe (traditional) | `nc -lvnp 9001` |
| `nc -zv` | Kiểm tra cổng | `nc -zvn -w 1 host 20-25` |
| `nc ... > file` | Nhận file | `nc -lvnp 9002 > f` |
| `nc ... < file` | Gửi file | `nc -q 1 host 9002 < f` |
| `sha256sum` | Xác minh file | `sha256sum a b` |
| `ncat` | Netcat của Nmap | `ncat -lvnp 9001 -k` |

## ⚠️ Lỗi hay gặp

- **`nc -l 9001` báo lỗi hoặc không lắng nghe**: bản traditional cần `-p`: `nc -lvnp 9001`.
- **Gửi file xong `nc` không thoát**: thêm `-q 1` (xem mục 6).
- **`Connection refused`**: cổng đó không có dịch vụ nào lắng nghe. Kiểm tra lại số cổng bằng `ss -tln`.
- **Mở listener ở cổng < 1024 bị `Permission denied`**: cổng thấp cần root. Dùng cổng ≥ 1024.
- **Dùng `>` nhầm thành `<`** lúc nhận file: bạn sẽ ghi đè file nguồn. Đọc lại lệnh trước khi Enter.

## ✅ Tự kiểm tra nhanh

1. Banner là gì và vì sao pentester quan tâm?
   <details><summary>Đáp án</summary>Dòng chào dịch vụ tự gửi khi có kết nối, thường kèm tên và phiên bản phần mềm. Biết phiên bản thì tra được lỗ hổng đã công bố.</details>
2. Lắng nghe ở cổng 9001 với netcat-traditional thì gõ lệnh gì?
   <details><summary>Đáp án</summary><code>nc -lvnp 9001</code></details>
3. Sau khi chuyển file bằng nc, làm sao chắc file không bị hỏng?
   <details><summary>Đáp án</summary>So sánh <code>sha256sum</code> của file gốc và file nhận. Hai hash phải giống hệt nhau.</details>
4. Chuyển file mật khẩu bằng nc qua mạng công ty có an toàn không?
   <details><summary>Đáp án</summary>Không. Netcat không mã hoá, ai bắt gói tin cũng đọc được. Dùng <code>scp</code> hoặc <code>ncat --ssl</code>.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 11 – Giao thức không an toàn (bản rõ); Lesson 13 – Backdoor, RAT (listener lạ)
- LabEx: *Using Netcat for Simple Network Communication*, *Receive Messages Using Netcat*
- `man nc` (bản traditional), `man ncat`

---

➡️ **Tiếp theo:** làm [KALI-LAB/c5-b4/lab.md](../../KALI-LAB/c5-b4/lab.md) (trên Kali: `cd ~/learn-linux/c5-b4`)
