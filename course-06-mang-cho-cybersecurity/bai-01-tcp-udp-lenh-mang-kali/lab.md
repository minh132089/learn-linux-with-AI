# Lab c6-b1 · Cổng lạ trên máy thực tập

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trên **Kali** (máy ảo của bạn) · Nộp bài vào `bai-lam/c6-b1/`

> **Tình huống:** Ngày đầu làm thực tập sinh SOC ở *Sao Mai*, anh Khoa (trưởng nhóm SOC) giao cho bạn một máy Kali "dùng chung" và dặn: *"Hôm qua có người cài linh tinh lên máy này. Kiểm kê xem nó đang mở cổng nào, cái nào là của mình, cái nào lạ, rồi xử lý."* Danh sách dịch vụ được phép chỉ có **một**: web thử nghiệm ở `127.0.0.1:8080`.

> ⚖️ Mọi dịch vụ trong lab chỉ nghe trên `127.0.0.1`: không ai ngoài Kali của bạn chạm được tới chúng.

## Sơ đồ

```text
Kali (máy ảo của bạn)
├── eth0  10.0.2.15/24 (ví dụ, xem ip -br a) ── gateway NAT ── Internet
└── lo    127.0.0.1
     ├── 8080/tcp   web thử nghiệm (được phép)
     ├── ?????/tcp  cổng lạ do lab tự tạo: bạn phải tìm ra số cổng
     └── 4444/tcp   nc, chỉ mở trong nhiệm vụ 5
```

| Dịch vụ | Mở bằng | Địa chỉ:cổng | Giao thức |
|---|---|---|---|
| Web thử nghiệm | `python3 -m http.server` | 127.0.0.1:8080 | TCP |
| "SM-Agent" (cổng lạ) | đoạn lệnh ở nhiệm vụ 3 | 127.0.0.1:(một số trong 20000–40000) | TCP |
| Thử trạng thái kết nối | `nc` | 127.0.0.1:4444 | TCP |

## Chuẩn bị

Trên Kali, mở terminal:

```bash
mkdir -p ~/lab-mang/c6-b1 && cd ~/lab-mang/c6-b1
```

Mọi file bằng chứng tạo trong thư mục này. Cuối lab chép sang `bai-lam/c6-b1/` trên Windows. Mẹo chép file: [bai-lam/README.md](../../bai-lam/README.md).

## Nhiệm vụ

### Nhiệm vụ 1: Kali đang ở mạng nào

```bash
{ ip -br a; echo; ip route; echo; cat /etc/resolv.conf; } > kali-mang.txt
```

### Nhiệm vụ 2: Kiểm kê lúc đầu

Chạy `ss` liệt kê **mọi** cổng TCP và UDP đang chờ, cổng ở dạng số, kèm tên tiến trình. Lưu vào `ss-truoc.txt`.

<details><summary>💡 Gợi ý</summary>Bốn chữ cái tuỳ chọn, xem mục 7 bài học. Nhớ <code>sudo</code> để thấy tiến trình của mọi user.</details>

### Nhiệm vụ 3: "Hôm qua có người cài linh tinh"

Dán nguyên khối sau. Nó mở web thử nghiệm và một "agent" lạ ở cổng ngẫu nhiên, **không in số cổng ra màn hình**:

```bash
python3 -m http.server 8080 --bind 127.0.0.1 > web.log 2>&1 &
cat > .sm-agent.py <<'EOF'
import random, socket
s = socket.socket()
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(("127.0.0.1", random.randint(20000, 40000)))
s.listen()
while True:
    conn, addr = s.accept()
    conn.sendall(b"SM-Agent 0.1 ready\n")
    conn.close()
EOF
nohup python3 .sm-agent.py > /dev/null 2>&1 &
```

Chạy lại **đúng** lệnh `ss` của nhiệm vụ 2, lưu `ss-sau.txt`. So hai file bằng `diff ss-truoc.txt ss-sau.txt` để thấy cổng mới.

### Nhiệm vụ 4: Điều tra cổng lạ

Với cổng lạ vừa tìm được, trả lời **bằng lệnh**: tiến trình nào (PID), chạy lệnh gì, từ thư mục nào, và nó "nói" gì khi có người kết nối tới. Lưu **cả lệnh lẫn output** vào `dieu-tra.txt`.

<details><summary>💡 Gợi ý 1</summary>PID nằm ở cột Process của <code>ss-sau.txt</code>. Mục 9 bài học có hai lệnh để hỏi về một PID.</details>
<details><summary>💡 Gợi ý 2</summary>Ghi cả lệnh lẫn kết quả theo mẫu: <code>{ echo '$ ps ...'; ps -o pid,user,etime,cmd -p &lt;PID&gt;; } &gt;&gt; dieu-tra.txt</code>. Để nghe nó nói: <code>nc -v -w 2 127.0.0.1 &lt;cổng&gt;</code>.</details>

### Nhiệm vụ 5: Nhìn trạng thái TCP tận mắt

Mở ba terminal, cùng `cd ~/lab-mang/c6-b1`:

| Terminal | Việc |
|---|---|
| A (server) | `nc -lvnp 4444 -s 127.0.0.1` |
| B (client) | `nc -v 127.0.0.1 4444`, gõ vài chữ rồi Enter: chữ hiện bên A |
| C (quan sát) | Liệt kê kết nối TCP có cổng 4444, kèm tiến trình, lưu `trang-thai.txt` |

Sau đó bấm `Ctrl+C` ở terminal **B**, rồi **trong vòng 60 giây** chạy lại lệnh quan sát ở C, **nối thêm** vào `trang-thai.txt` (dùng `>>`).

<details><summary>💡 Gợi ý</summary><code>ss -tanp | grep 4444</code>. Lần hai bỏ <code>-p</code> cũng được: kết nối đã đóng thì không còn tiến trình nào giữ.</details>

### Nhiệm vụ 6: curl, dig và danh bạ cổng

1. `curl -v` tới web thử nghiệm, bỏ phần thân trang, lưu phần curl kể chuyện vào `curl.txt` (curl in phần này ra **stderr**).
2. `dig.txt` gồm: kết quả `dig example.com`, `dig +short example.com`, và dòng `SERVER` của `dig +tcp example.com`.
3. `cong.txt`: tra `/etc/services` xem `ssh`, `domain`, `https`, `ntp`, `snmp`, `syslog` dùng cổng và giao thức nào.

<details><summary>💡 Gợi ý</summary>stderr là luồng số 2: <code>curl -v ... -o /dev/null 2&gt; curl.txt</code>. Với <code>/etc/services</code>: <code>grep -E '^(ssh|domain)\s' /etc/services</code> rồi thêm các tên còn lại vào trong ngoặc.</details>

### Nhiệm vụ 7: Xử lý và kiểm kê lại

Tắt tiến trình agent (chỉ nó, **không** tắt nhầm web 8080). Chạy lại lệnh `ss` của nhiệm vụ 2, lưu `ss-cuoi.txt`. Rồi dọn dẹp:

```bash
pkill -f "http.server 8080"; rm -f .sm-agent.py web.log
```

> Ngoài đời, đừng xoá file đáng ngờ ngay: giữ lại làm bằng chứng và báo trưởng nhóm trước. Ở lab thì xoá cho sạch máy.

### Nhiệm vụ 8: Trả lời câu hỏi

Tạo `bai-lam/c6-b1/cau-hoi.md`:

1. Trong `ss-sau.txt`, web thử nghiệm nghe ở `127.0.0.1:8080`. Nếu nó nghe ở `0.0.0.0:8080` thì khác gì về bảo mật?
2. Cổng lạ là số mấy, PID bao nhiêu, chạy file nào, từ thư mục nào? Bạn chứng minh bằng những lệnh nào?
3. Trong `trang-thai.txt`: vì sao lần đầu có **hai** dòng `ESTAB`? Dòng `TIME-WAIT` thuộc phía client hay server, vì sao lại là phía đó?
4. Viết ba bước bắt tay khi curl mở kết nối tới cổng 8080: ai gửi cho ai, cờ gì.
5. Theo `dig.txt`, Kali hỏi DNS ở máy chủ nào, cổng nào, TCP hay UDP? Khi nào DNS dùng TCP?
6. Một máy chủ web chỉ nên mở cổng 443. `ss -tulpn` thấy thêm `0.0.0.0:23` và `0.0.0.0:4444`. Bạn đánh giá hai cổng đó thế nào, và làm gì tiếp (theo thứ tự)?

## 🏆 Thử thách thêm (không chấm điểm)

1. Mở lại web 8080, chạy 20 yêu cầu liên tiếp `for i in $(seq 20); do curl -s 127.0.0.1:8080 > /dev/null; done` rồi đếm: `ss -tan state time-wait | wc -l`. Vì sao số TIME-WAIT tăng?
2. Đọc `/proc/net/tcp`: đây là nơi `ss` lấy dữ liệu. Cổng hiện dạng hex: 8080 là `1F90`.

## 📤 Nộp bài

Trong `bai-lam/c6-b1/`:

| File | Nội dung |
|---|---|
| `kali-mang.txt` | `ip -br a`, `ip route`, `/etc/resolv.conf` |
| `ss-truoc.txt`, `ss-sau.txt`, `ss-cuoi.txt` | Kiểm kê cổng: lúc đầu, sau khi "cài linh tinh", sau khi xử lý |
| `dieu-tra.txt` | Lệnh và output điều tra cổng lạ |
| `trang-thai.txt` | Kết nối 4444 lúc đang thông và sau khi đóng |
| `curl.txt`, `dig.txt`, `cong.txt` | Output nhiệm vụ 6 |
| `cau-hoi.md` | Trả lời 6 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Có `ip -br a`, dòng `default via ...` và dòng `nameserver` thật của Kali | `kali-mang.txt` | 5 |
| 2 | Lệnh `ss` lấy đủ TCP, UDP, tiến trình; `ss-sau.txt` có `127.0.0.1:8080` LISTEN của `python3` và một cổng TCP 20000–40000 trên 127.0.0.1 mà `ss-truoc.txt` không có | `ss-truoc.txt`, `ss-sau.txt` | 15 |
| 3 | PID khớp `ss-sau.txt`; `ps` thấy `python3 .sm-agent.py`; thư mục chạy là `.../lab-mang/c6-b1`; nhận được dòng `SM-Agent 0.1 ready` | `dieu-tra.txt` | 15 |
| 4 | Lần 1 có hai dòng `ESTAB` giữa `127.0.0.1:4444` và một cổng tạm (hai chiều); lần 2 có dòng đang đóng (`TIME-WAIT`, hoặc `FIN-WAIT-2`/`CLOSE-WAIT` nếu chạy quá sớm) | `trang-thai.txt` | 15 |
| 5 | Thấy `Connected to 127.0.0.1 ... port 8080`, `> GET / HTTP/1.1`, `< HTTP/1.0 200 OK`, `Server: SimpleHTTP` | `curl.txt` | 10 |
| 6 | `dig.txt` có ANSWER SECTION, dòng `SERVER: ...#53` kèm `(UDP)` và dòng kèm `(TCP)`, có kết quả `+short`; `cong.txt` đủ 6 dịch vụ | `dig.txt`, `cong.txt` | 10 |
| 7 | Không còn cổng lạ, web `127.0.0.1:8080` vẫn còn (chưa tắt nhầm) | `ss-cuoi.txt` | 10 |
| 8 | Câu 1–3: `0.0.0.0` nghe trên mọi card nên máy khác vào được; số cổng, PID, file khớp bằng chứng; hai socket ở hai đầu kết nối; TIME-WAIT ở phía client vì client (B) đóng trước | `cau-hoi.md` | 10 |
| 9 | Câu 4–6: SYN (client → server), SYN-ACK (server → client), ACK (client → server); DNS UDP 53 tới máy chủ trong `resolv.conf`, TCP khi câu trả lời lớn hoặc chuyển vùng; 23 là Telnet chữ rõ, 4444 nghi backdoor: ghi bằng chứng, tìm tiến trình, báo cáo, rồi mới tắt hoặc chặn | `cau-hoi.md` | 10 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Nếu bạn còn lúng túng khi dùng nhiều terminal hay chạy nền (`&`, `jobs`, `kill`), ghi lại: cả Course 6 dùng những thứ này liên tục.
