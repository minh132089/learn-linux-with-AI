# Cheatsheet · Course 5: Mạng trên Linux

> Tổng hợp nhanh 3 bài (`c5-b1` → `c5-b3`) — tra cứu khi làm lab.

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
| Ping không thấy là kết luận máy mục tiêu tắt | Thử kết nối thẳng tới cổng dịch vụ | Tường lửa hay chặn ICMP, ping hụt chưa chắc máy tắt |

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
