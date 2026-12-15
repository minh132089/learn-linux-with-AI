# Cheatsheet · Course 5: Mạng trên Linux cho pentest

> Tổng hợp nhanh 5 bài (`c5-b1` → `c5-b5`) — tra cứu khi làm lab.

> ⚖️ Mọi ví dụ quét/bắt gói trong file này chỉ dùng `127.0.0.1` (loopback) hoặc máy ảo của chính bạn. Chỉ quét những gì bạn sở hữu hoặc được phép.

---

## 1. Cấu hình mạng và DNS (`c5-b1`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `ip a` | Interface và địa chỉ IP | `ip a` là viết tắt của `ip addr show` |
| `ip -br a` | Gọn: mỗi interface một dòng | Tiện xem nhanh |
| `ip route` | Bảng định tuyến, tìm gateway | Dòng `default via ...` là gateway |
| `ip neigh` | Bảng ARP: IP ↔ MAC các máy đã nói chuyện gần đây | |
| `cat /etc/hosts` | Tên miền khai báo tay | Đọc trước khi thêm dòng mới |
| `echo "IP tên-miền" \| sudo tee -a /etc/hosts` | Thêm dòng vào `/etc/hosts` | Thiếu `-a` là ghi đè mất file |
| `getent hosts tên-miền` | Tra tên theo đúng thứ tự hệ thống (hosts rồi DNS) | |
| `dig tên-miền` | Tra DNS chi tiết | Chỉ hỏi DNS, không đọc `/etc/hosts` |
| `host tên-miền` | Tra DNS gọn hơn | |
| `ping -c 4 địa-chỉ` | Gửi đúng 4 gói rồi dừng | Không có `-c` thì chạy mãi |

### 🧩 `ip -4 a show eth0`

**Khuôn:** `ip <TUỲ CHỌN> a show <INTERFACE>`

Ví dụ mổ xẻ: `ip -4 a show eth0`

| Mảnh | Nghĩa |
|---|---|
| `ip` | Lệnh xem và cấu hình mạng hiện đại |
| `-4` | Chỉ hiện IPv4, bỏ IPv6 |
| `a` | Viết tắt của `addr`: làm việc với địa chỉ |
| `show` | Từ khoá hành động: hiện ra |
| `eth0` | Interface (card mạng có dây) cần xem |

**Đọc thành câu:** "Hiện địa chỉ IPv4 của card mạng `eth0`."

**Ví dụ từ dễ tới khó:**

```bash
# xem mọi interface và địa chỉ IP
ip a
# gọn: mỗi interface một dòng
ip -br a
# chỉ IPv4 của eth0
ip -4 a show eth0
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `ifconfig` | `ip a` | `ifconfig` thuộc gói cũ `net-tools`, thường không có sẵn |
| `ip show eth0` | `ip a show eth0` | Phải nói cho `ip` biết muốn xem cái gì: `a` là địa chỉ, `route` là định tuyến, `neigh` là bảng ARP |

### 🧩 `dig`

**Khuôn:** `dig [+short] <TÊN MIỀN> <LOẠI RECORD>`

Ví dụ mổ xẻ: `dig +short kali.org MX`

| Mảnh | Nghĩa |
|---|---|
| `dig` | Tool tra cứu DNS chi tiết |
| `+short` | Chỉ in kết quả, bỏ phần thông tin thừa |
| `kali.org` | Tên miền cần tra |
| `MX` | Loại bản ghi: máy chủ mail (A = IPv4, NS = name server, TXT = văn bản) |

**Đọc thành câu:** "Tra máy chủ mail của `kali.org`, chỉ in kết quả."

**Ví dụ từ dễ tới khó:**

```bash
# tra bản ghi A (IPv4)
dig kali.org
# tra máy chủ mail
dig kali.org MX
# hỏi một DNS server cụ thể
dig @1.1.1.1 kali.org
# tra gọn hơn
host kali.org
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `dig box.htb` để thử dòng vừa thêm vào `/etc/hosts` | `getent hosts box.htb` | `dig` chỉ hỏi DNS, không đọc `/etc/hosts` |
| Ping không thấy là kết luận máy mục tiêu tắt | Thử quét cổng TCP (bài 5) | Tường lửa hay chặn ICMP, ping hụt chưa chắc máy tắt |

---

## 2. Cổng và kết nối (`c5-b2`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `ss -tln` | Cổng TCP đang lắng nghe, hiện số cổng | |
| `ss -tlnp` | Thêm cột tiến trình giữ cổng | Cần `sudo` mới thấy tiến trình của user khác |
| `ss -tulpn` | Cả TCP lẫn UDP | |
| `ss -tn` | Các kết nối TCP đang hoạt động | |
| `lsof -i :CỔNG` | Ai đang dùng cổng đó | |
| `getent services ssh` | Tra tên dịch vụ ↔ cổng | Bảng `/etc/services` chỉ là quy ước |
| `ps -p PID -o pid,user,args` | Xem user và lệnh đầy đủ của một PID | |
| `ls -l /proc/PID/cwd` | Thư mục làm việc của tiến trình | |
| `kill PID` | Gửi SIGTERM, dừng lịch sự | |
| `kill -9 PID` | SIGKILL, buộc dừng | Đối chiếu PID với cổng hai lần trước khi kill |

### 🧩 `ss -tulpn`

**Khuôn:** `ss <TỔ HỢP TUỲ CHỌN>`

Ví dụ mổ xẻ: `ss -tulpn`

| Mảnh | Nghĩa |
|---|---|
| `ss` | Lệnh xem socket, thay thế `netstat` |
| `-tulpn` | Năm tuỳ chọn viết gộp: `-t` TCP, `-u` UDP, `-l` chỉ cổng đang lắng nghe, `-p` hiện tiến trình, `-n` hiện số thay vì tên |

**Đọc thành câu:** "Liệt kê mọi cổng TCP/UDP đang lắng nghe kèm tiến trình giữ chúng, cổng hiện dạng số."

**Ví dụ từ dễ tới khó:**

```bash
# TCP đang lắng nghe, cổng hiện số
ss -tln
# thêm -p: tiến trình nào giữ cổng
ss -tlnp
# cả TCP và UDP
ss -tulpn
# thấy cả tiến trình của root và dịch vụ hệ thống
sudo ss -tulpn
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| Kết luận cổng không có chủ khi cột Process trống | Chạy lại `sudo ss -tulpn` | Không có `sudo` thì `ss -p` chỉ hiện tiến trình của chính bạn |
| `netstat -tulpn` | `ss -tulpn` | `netstat` thuộc gói cũ `net-tools`, hay không có sẵn |

### 🧩 `lsof -i :8000`

**Khuôn:** `lsof -i :<CỔNG>`

Ví dụ mổ xẻ: `lsof -i :8000`

| Mảnh | Nghĩa |
|---|---|
| `lsof` | List open files: liệt kê file đang mở, socket cũng là file |
| `-i` | Chỉ xem các mục liên quan mạng (socket, kết nối) |
| `:8000` | Dấu `:` trước số = chọn cổng 8000 |

**Đọc thành câu:** "Tiến trình nào đang dùng cổng 8000?"

**Ví dụ từ dễ tới khó:**

```bash
# ai đang dùng cổng 8000
lsof -i :8000
# mọi kết nối mạng, hiện số: -P cổng dạng số, -n IP dạng số
lsof -i -P -n
# mọi socket đang lắng nghe
sudo lsof -i TCP -s TCP:LISTEN
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `lsof -i 8000` | `lsof -i :8000` | Thiếu dấu `:` thì không phải chọn cổng |

---

## 3. curl và wget với dịch vụ web (`c5-b3`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `curl http://địa-chỉ/` | Chỉ in body | |
| `curl -I http://địa-chỉ/` | Chỉ header (gửi HEAD) | Header `Server` lộ phiên bản phần mềm |
| `curl -i` / `curl -v` | Header + body / chi tiết request | Dòng `>` là request, `<` là response |
| `curl -d "a=1&b=2" URL` | Gửi POST dạng form | `-d` tự chuyển sang POST |
| `curl -H "Header: Giá trị" URL` | Thêm header tuỳ ý | `-H "Content-Type: application/json"` khi gửi JSON |
| `curl -A "Mozilla/5.0" URL` | Đổi User-Agent | Header do client tự khai, giả được |
| `curl -c cookies.txt URL` | LƯU cookie server gửi | |
| `curl -b cookies.txt URL` | GỬI cookie đã lưu | |
| `curl -L URL` | Tự đi theo redirect 301/302 | |
| `curl -o ten.txt URL` / `curl -O URL` | Lưu ra file tên tự chọn / tên gốc | |
| `wget URL` | Tải file về thư mục hiện tại | `wget -P thu-muc URL` chọn nơi lưu |

### 🧩 `curl -I`

**Khuôn:** `curl <-I|-i|-v> http://<ĐỊA CHỈ>:<CỔNG>/`

Ví dụ mổ xẻ: `curl -I http://127.0.0.1:8080/`

| Mảnh | Nghĩa |
|---|---|
| `curl` | Tool gửi request HTTP |
| `-I` | Chữ HOA: gửi method HEAD, chỉ lấy header |
| `http://127.0.0.1:8080/` | URL đích: giao thức, địa chỉ loopback, cổng 8080 |

**Đọc thành câu:** "Lấy header của trang chủ tại `127.0.0.1:8080`, không lấy body."

**Ví dụ từ dễ tới khó:**

```bash
# chỉ in body
curl http://127.0.0.1:8080/
# chỉ header, xem Server là phần mềm gì
curl -I http://127.0.0.1:8080/
# header + body cùng lúc
curl -i http://127.0.0.1:8080/
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| Tin tuyệt đối kết quả `curl -I` | `curl -i` để kiểm chứng | Một số server xử lý HEAD khác GET, kết quả có thể khác nhau |

### 🧩 `curl -d`

**Khuôn:** `curl -d "<DỮ LIỆU FORM>" <URL>`

Ví dụ mổ xẻ: `curl -d "username=alice&password=123" http://127.0.0.1:8080/login`

| Mảnh | Nghĩa |
|---|---|
| `curl` | Tool gửi request HTTP |
| `-d` | Gửi dữ liệu, tự chuyển method sang POST |
| `"username=alice&password=123"` | Nội dung form, bắt buộc trong nháy kép vì có dấu `&` |
| `http://127.0.0.1:8080/login` | URL nhận form |

**Đọc thành câu:** "Gửi POST dạng form với username và password tới trang login ở `127.0.0.1:8080`."

**Ví dụ từ dễ tới khó:**

```bash
# POST form, luôn bọc dữ liệu trong nháy
curl -d "username=alice&password=123" http://127.0.0.1:8080/login
# gửi JSON: khai báo Content-Type, nháy đơn bên ngoài
curl -H "Content-Type: application/json" -d '{"username":"alice"}' http://127.0.0.1:8080/api/login
# đổi User-Agent cho giả app di động
curl -A "Mobile" http://127.0.0.1:8080/
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `curl -d a=1&b=2 URL` | `curl -d "a=1&b=2" URL` | Không có nháy thì shell hiểu `&` là chạy nền |
| `-d "{"user":"a"}"` | `-d '{"user":"a"}'` | Nháy kép bên trong bị shell nuốt mất, dùng nháy đơn |

---

## 4. Netcat (`c5-b4`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `nc HOST CỔNG` | Kết nối, gõ dữ liệu trực tiếp | Đọc banner dịch vụ tự khai |
| `echo "dòng" \| nc -q 2 HOST CỔNG` | Gửi một dòng rồi tự đóng | |
| `nc -lvnp CỔNG` | Lắng nghe (bản traditional) | Bản openbsd dùng `nc -l CỔNG` |
| `nc -zvn -w 1 HOST DẢI-CỔNG` | Kiểm tra cổng mở, không gửi dữ liệu | |
| `nc -lvnp CỔNG > f` | Nhận dữ liệu, ghi vào file | |
| `nc -nv -q 1 HOST CỔNG < f` | Gửi nội dung file qua TCP | |
| `sha256sum a b` | So sánh hash hai file | Xác minh file chuyển đi nguyên vẹn |
| `ncat` | Bản netcat của Nmap | Có `-k` nhiều kết nối, `--ssl` mã hoá |

> ⚠️ Netcat KHÔNG mã hoá. Ai bắt gói tin cũng đọc được nội dung. Không chuyển dữ liệu nhạy cảm qua nc trên mạng thật.

### 🧩 `nc -lvnp 9001`

**Khuôn:** `nc -lvnp <CỔNG>`

Ví dụ mổ xẻ: `nc -lvnp 9001`

| Mảnh | Nghĩa |
|---|---|
| `nc` | Netcat bản traditional (mặc định trên Kali) |
| `-lvnp` | Bốn tuỳ chọn viết gộp: `-l` lắng nghe, `-v` in thông tin kết nối, `-n` không phân giải tên, `-p` chỉ cổng (bản traditional bắt buộc có) |
| `9001` | Số cổng cần nghe, phải ≥ 1024 nếu không có root |

**Đọc thành câu:** "Lắng nghe kết nối tới cổng 9001, hiện thông tin, không phân giải tên."

**Ví dụ từ dễ tới khó:**

```bash
# lắng nghe ở cổng 9001, chờ máy kia kết nối
nc -lvnp 9001
# kết nối tới dịch vụ để đọc banner, gõ trực tiếp, Ctrl+C để thoát
nc -nv 127.0.0.1 9001
# kiểm tra vài cổng mở mà không gửi dữ liệu
nc -zvn -w 1 127.0.0.1 20-25
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `nc -l 9001` (bản traditional) | `nc -lvnp 9001` | Bản traditional cần `-p` để chỉ cổng |
| Lắng nghe ở cổng 80 | Lắng nghe ở cổng 9001 | Cổng dưới 1024 cần quyền root |

### 🧩 `nc -nv -q 1 127.0.0.1 9002 < gui.txt`

**Khuôn:** `nc -nv -q <GIÂY> <ĐÍCH> <CỔNG> < <FILE GỬI>`

Ví dụ mổ xẻ: `nc -nv -q 1 127.0.0.1 9002 < gui.txt`

| Mảnh | Nghĩa |
|---|---|
| `nc` | Netcat bản traditional |
| `-nv` | Hai tuỳ chọn gộp: `-n` không phân giải tên, `-v` in thông tin |
| `-q 1` | Hết dữ liệu gửi thì đợi 1 giây rồi tự đóng kết nối |
| `127.0.0.1` | Địa chỉ máy nhận |
| `9002` | Cổng máy nhận đang lắng nghe |
| `<` | Nối stdin: lấy nội dung từ file thay vì từ bàn phím |
| `gui.txt` | File cần gửi đi |

**Đọc thành câu:** "Đẩy nội dung `gui.txt` tới cổng 9002 của chính máy này, gửi xong thì chờ 1 giây rồi tự đóng."

**Ví dụ từ dễ tới khó:**

```bash
# tạo file thử để gửi
echo "hello" > gui.txt
# mở terminal A: lắng nghe, ghi mọi thứ nhận được vào nhan.txt
nc -lvnp 9002 > nhan.txt
# mở terminal B: gửi file, -q 1 để tự đóng khi gửi xong
nc -nv -q 1 127.0.0.1 9002 < gui.txt
# kiểm tra file nguyên vẹn: hai hash phải giống hệt nhau
sha256sum gui.txt nhan.txt
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| Gửi file xong `nc` treo mãi không thoát | Thêm `-q 1` | Bản traditional đọc xong stdin vẫn giữ kết nối chờ bên kia |
| Nhận file mà gõ `>` nhầm chỗ `<` | Đọc kỹ hướng mũi tên trước khi Enter | `>` là ghi ra, dùng nhầm sẽ ghi đè file nguồn |

---

## 5. Nmap và tcpdump (`c5-b5`)

> ⚖️ Chỉ quét máy mình sở hữu hoặc có văn bản cho phép. Ví dụ dưới đây chỉ dùng `127.0.0.1`.

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `nmap 127.0.0.1` | Quét 1000 cổng phổ biến nhất | |
| `nmap -p 22,80 127.0.0.1` | Quét cổng chỉ định | Dải cổng: `-p 8000-8100`, toàn bộ: `-p-` |
| `nmap -sT` / `sudo nmap -sS` | Connect scan / SYN scan | `-sS` nhanh hơn nhưng cần root |
| `nmap -sV -p CỔNG 127.0.0.1` | Dò dịch vụ và phiên bản | Phiên bản đoán từ banner, có thể bị giả |
| `nmap ... -oN scan.txt` | Lưu kết quả dạng đọc được | `-oX` XML, `-oA` cả ba |
| `sudo tcpdump -i INTERFACE -n` | Bắt gói tin trên interface | Interface `lo` cho traffic tới `127.0.0.1` |
| `tcpdump ... -A` | In nội dung gói dạng chữ | Bắt được cả HTTP không mã hoá |
| `tcpdump ... -c 20` | Bắt 20 gói rồi tự dừng | |
| `tcpdump ... -w cap.pcap` / `-r cap.pcap` | Ghi / đọc lại file pcap | `-r` không cần sudo |

### 🧩 `nmap -sV -p 22,80,443 127.0.0.1`

**Khuôn:** `nmap <-sV> -p <DANH SÁCH CỔNG> <ĐÍCH>`

Ví dụ mổ xẻ: `nmap -sV -p 22,80,443 127.0.0.1`

| Mảnh | Nghĩa |
|---|---|
| `nmap` | Tool quét cổng kinh điển |
| `-sV` | Dò dịch vụ và phiên bản: đọc banner, gửi probe |
| `-p` | Chỉ định cổng sẽ quét |
| `22,80,443` | Danh sách cổng: SSH, HTTP, HTTPS |
| `127.0.0.1` | Mục tiêu quét: loopback, chỉ là máy mình |

**Đọc thành câu:** "Quét ba cổng 22, 80, 443 trên chính máy này và dò xem sau mỗi cổng là dịch vụ gì, phiên bản nào."

**Ví dụ từ dễ tới khó:**

```bash
# quét 1000 cổng phổ biến nhất
nmap 127.0.0.1
# chỉ ba cổng chỉ định
nmap -p 22,80,443 127.0.0.1
# dò dịch vụ + phiên bản
nmap -sV -p 22,80 127.0.0.1
# quét rồi lưu kết quả dạng đọc được
nmap -p 1-1000 127.0.0.1 -oN scan.txt
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `nmap -sS 127.0.0.1` khi không có quyền root | `sudo nmap -sS 127.0.0.1` hoặc `nmap -sT 127.0.0.1` | SYN scan phải tạo gói thô, cần root |
| Quét IP bất kỳ thấy trong mạng công ty | Chỉ quét `127.0.0.1` hoặc máy lab của mình | Quét ngoài phạm vi cho phép có thể vi phạm pháp luật |

### 🧩 `sudo tcpdump -i lo -n -A 'tcp port 8080'`

**Khuôn:** `sudo tcpdump -i <INTERFACE> -n <-A|-c N|-w FILE> '<BỘ LỌC>'`

Ví dụ mổ xẻ: `sudo tcpdump -i lo -n -A 'tcp port 8080'`

| Mảnh | Nghĩa |
|---|---|
| `sudo` | Bắt gói tin cần quyền root |
| `tcpdump` | Tool bắt và phân tích gói tin |
| `-i lo` | Bắt trên interface loopback; traffic tới `127.0.0.1` đi qua đây |
| `-n` | Không đổi IP/cổng thành tên |
| `-A` | In nội dung gói dạng ASCII, thấy được chữ của HTTP |
| `'tcp port 8080'` | Bộ lọc BPF: chỉ bắt gói TCP đi qua cổng 8080 |

**Đọc thành câu:** "Trên loopback, bắt mọi gói TCP ở cổng 8080 và in luôn nội dung dạng chữ ra màn hình."

**Ví dụ từ dễ tới khó:**

```bash
# xem tên interface trước khi bắt
ip -br a
# bắt mọi gói trên loopback
sudo tcpdump -i lo -n
# bắt đúng 20 gói rồi tự dừng
sudo tcpdump -i lo -n -c 20
# in nội dung chữ để thấy request HTTP
sudo tcpdump -i lo -n -A 'tcp port 8080'
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| Bắt traffic tới `127.0.0.1` trên `eth0` | `sudo tcpdump -i lo -n 'tcp port 8080'` | Loopback không đi qua `eth0` |
| Dùng `-w cap.pcap` mà file không tạo được | Thêm `-Z "$USER"` | Kali cho tcpdump bỏ quyền root sau khi mở interface, mất quyền ghi file |
