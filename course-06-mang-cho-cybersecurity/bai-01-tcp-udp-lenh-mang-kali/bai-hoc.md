# Bài 1 · TCP, UDP, cổng và lệnh mạng trên Kali

> **Course 6: Mạng cho cybersecurity trên Kali** · Mã bài: `c6-b1` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Giải thích **bắt tay ba bước** của TCP, ý nghĩa các cờ SYN, ACK, FIN, RST và các trạng thái LISTEN, ESTABLISHED, TIME-WAIT.
- So sánh **TCP** với **UDP**, biết giao thức quen thuộc nào chạy trên cái nào, ở cổng bao nhiêu.
- Dùng `ss` để liệt kê cổng đang mở, kết nối đang có và **tiến trình** đứng sau mỗi cổng.
- Dùng `ip`, `dig`, `curl -v` trên Kali để xem cấu hình mạng, hỏi DNS và soi một yêu cầu HTTP.
- Lần ra một cổng lạ trên máy và tắt đúng tiến trình mở nó.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Mỗi cổng đang mở là một **cánh cửa** vào máy. Khi điều tra một máy nghi bị xâm nhập, người trực SOC (Security Operations Center, trung tâm giám sát an ninh) hỏi ngay ba câu: máy đang **lắng nghe** cổng nào, đang **kết nối** tới đâu, và **tiến trình** nào giữ các kết nối đó. Backdoor hay mở một cổng lạ (4444, 31337...) hoặc tự gọi ra máy chủ điều khiển (C2, command and control). Ở chiều tấn công, quét cổng (bài c6-b4) chỉ là đi gõ từng cửa theo đúng luật bắt tay của TCP mà bạn học ở đây.

- CCNA mục 1.5: so sánh TCP và UDP. Bạn đã xem trước cổng và bắt tay ba bước trong Simulation ở c1-b2.
- Từ bài này tới hết Course 6, bạn là **thực tập sinh SOC** của Sao Mai, làm việc trên Kali.

## 📘 Lý thuyết

### 1. Tầng giao vận và cổng

Tầng 3 (IP) đưa gói tới đúng **máy**. Tầng 4 (TCP, UDP) đưa dữ liệu tới đúng **chương trình** trong máy, nhờ **số cổng** (port) dài 16 bit, từ 0 tới 65535.

Một kết nối được nhận diện bằng năm thứ: giao thức, IP nguồn, cổng nguồn, IP đích, cổng đích.

```text
TCP   10.0.2.15:51514   →   203.0.113.80:443
      (Kali, cổng tạm)      (máy chủ web, HTTPS)
```

Ba dải cổng: **0–1023** (well-known, dịch vụ chuẩn, trên Linux phải là root mới mở được), **1024–49151** (registered: 3306 MySQL, 8080 web phụ...), **49152–65535** (dynamic, cổng tạm cho phía client; Linux mặc định dùng 32768–60999).

### 2. TCP: bắt tay ba bước

TCP **hướng kết nối và tin cậy**: trước khi gửi dữ liệu, hai bên bắt tay; mỗi byte được đánh **số thứ tự** (sequence number); bên nhận báo đã nhận (ACK); mất thì gửi lại.

```text
Client (curl)                                  Server (web :8080)
   │ ── SYN          seq=100 ─────────────────────► │  "Mở kết nối nhé?"
   │ ◄─ SYN, ACK     seq=500, ack=101 ───────────── │  "Được, tôi cũng mở"
   │ ── ACK          ack=501 ─────────────────────► │  → cả hai ESTABLISHED
   │ ── dữ liệu: GET / HTTP/1.1 ──────────────────► │
```

| Cờ | Nghĩa | tcpdump ghi (bài c6-b2) |
|---|---|---|
| SYN | Xin mở kết nối, gửi số thứ tự đầu | `[S]` |
| SYN + ACK | Đồng ý mở | `[S.]` |
| ACK | Xác nhận đã nhận | `[.]` |
| PSH + ACK | Có dữ liệu, đẩy lên ứng dụng ngay | `[P.]` |
| FIN + ACK | Tôi gửi xong, muốn đóng | `[F.]` |
| RST | Huỷ ngay, hoặc "cổng này không có ai" | `[R]`, `[R.]` |

Vì sao quan trọng: gửi SYN tới một cổng, nhận **SYN-ACK** thì cổng **mở**; nhận **RST** thì cổng **đóng**; **không nhận gì** thì có thể tường lửa đang chặn. Đó chính là nguyên lý của nmap.

### 3. Đóng kết nối

**Đóng êm (FIN)**: mỗi bên gửi FIN và nhận ACK, tổng cộng bốn bước; bên **đóng trước** rơi vào **TIME-WAIT** khoảng 60 giây trên Linux (đã đóng, tự biến mất), để gói đến trễ không lẫn vào kết nối mới. **Đóng gắt (RST)**: huỷ ngay, gặp khi gửi tới cổng đóng, khi ứng dụng bị giết, hoặc khi tường lửa trả lời kiểu `reject`.

### 4. Trạng thái kết nối

| Trạng thái (`ss` ghi) | Ở đâu | Nghĩa |
|---|---|---|
| `LISTEN` | Server | Đang chờ kết nối tới |
| `SYN-SENT` | Client | Đã gửi SYN, chờ trả lời |
| `SYN-RECV` | Server | Nhận SYN, đã trả SYN-ACK, chờ ACK. Hàng trăm dòng cùng lúc là dấu hiệu **SYN flood** |
| `ESTAB` | Cả hai | Đã thông, đang trao đổi |
| `FIN-WAIT-1/2`, `CLOSE-WAIT` | | Đang đóng. `CLOSE-WAIT` kéo dài là ứng dụng quên đóng socket |
| `TIME-WAIT` | Bên đóng trước | Đã đóng, chờ một lúc cho chắc |

Một kết nối trong cùng một máy (ví dụ tới `127.0.0.1`) hiện **hai dòng** `ESTAB`: một của phía client, một của phía server.

### 5. UDP

UDP **không bắt tay, không đánh số, không gửi lại**: gói được gửi đi luôn. Nhanh, nhẹ, hợp với truy vấn ngắn (DNS), dữ liệu thời gian thực (gọi thoại, video), hoặc giao thức tự lo phần tin cậy.

| | TCP | UDP |
|---|---|---|
| Kết nối | Bắt tay ba bước | Không |
| Tin cậy | Đánh số, ACK, gửi lại | Không bảo đảm |
| Thứ tự | Đúng thứ tự | Có thể lộn xộn |
| Header | Từ 20 byte | 8 byte |
| Ví dụ | HTTP/HTTPS, SSH, SMTP, RDP | DNS, DHCP, NTP, SNMP, syslog, TFTP |
| Gửi tới cổng đóng | Nhận RST | Nhận ICMP *port unreachable*, hoặc im lặng |

UDP không có trạng thái, nên `ss` ghi socket UDP đang chờ là `UNCONN` thay vì `LISTEN`. Quét UDP cũng khó hơn TCP (bài c6-b4).

### 6. Cổng nên thuộc lòng

| Cổng | Giao thức | Dịch vụ | Ghi chú bảo mật |
|---|---|---|---|
| 20/21 | TCP | FTP | Mật khẩu đi dạng chữ rõ |
| 22 | TCP | SSH | Quản trị từ xa có mã hoá (c3-b1) |
| 23 | TCP | Telnet | Chữ rõ, phải tắt |
| 53 | UDP, TCP | DNS | TCP khi câu trả lời lớn hoặc chuyển vùng (zone transfer) |
| 67/68 | UDP | DHCP | 67 là server, 68 là client |
| 80 / 443 | TCP | HTTP / HTTPS | 443 có TLS; HTTP/3 chạy trên UDP 443 |
| 123 | UDP | NTP | Giờ chuẩn cho log |
| 161/162 | UDP | SNMP | v1/v2c gửi community dạng chữ rõ |
| 445 | TCP | SMB | Chia sẻ file Windows, mục tiêu ưa thích của mã độc tống tiền |
| 3389 | TCP | RDP | Bị dò mật khẩu rất nhiều |
| 4444, 31337 | TCP | (không chuẩn) | Cổng mặc định của nhiều công cụ tấn công: thấy là nghi ngay |

Trên Kali, file `/etc/services` là "danh bạ" tên dịch vụ và cổng: `grep -w 443/tcp /etc/services`.

### 7. `ss`: ai đang mở cổng nào

`ss` (socket statistics) thay cho lệnh `netstat` cũ. Lệnh hay dùng nhất: `sudo ss -tulpn`.

Tuỳ chọn: `-t` TCP, `-u` UDP, `-l` chỉ socket đang chờ (`LISTEN`, `UNCONN`), `-p` hiện tiến trình (cần `sudo` để thấy tiến trình của user khác), `-n` giữ dạng số (`8080` thay vì `http-alt`), `-a` mọi trạng thái.

```text
Netid State  Recv-Q Send-Q Local Address:Port Peer Address:Port Process
tcp   LISTEN 0      5          127.0.0.1:8080      0.0.0.0:*     users:(("python3",pid=2345,fd=3))
tcp   LISTEN 0      128          0.0.0.0:22        0.0.0.0:*     users:(("sshd",pid=701,fd=3))
```

Đọc cột **Local Address**: `127.0.0.1:8080` chỉ nghe trên loopback, **máy khác không vào được**; `0.0.0.0:22` (hoặc `*:22`, `[::]:22`) nghe trên **mọi card mạng**, máy khác trong mạng vào được.

Xem kết nối: `ss -tan` (mọi kết nối TCP), `ss -tan state established`, `ss -tan state time-wait`.

### 8. Ba lệnh quen tay: `ip`, `dig`, `curl -v`

Ôn lại: `ip -br a` (địa chỉ, c1-b5), `ip route` (gateway), `ip neigh` (ARP, c1-b6), `cat /etc/resolv.conf` (máy chủ DNS Kali đang dùng). `dig` hỏi DNS và in đủ chi tiết:

```text
$ dig example.com
;; ->>HEADER<<- opcode: QUERY, status: NOERROR, id: 41275
;; QUESTION SECTION:
;example.com.                   IN      A

;; ANSWER SECTION:
example.com.            300     IN      A       23.192.228.80
;; Query time: 24 msec
;; SERVER: 10.0.2.3#53(10.0.2.3) (UDP)
```

(IP của `example.com` và máy chủ DNS của bạn có thể khác.) `dig +short` chỉ in đáp án; `dig +tcp` ép hỏi qua TCP, dòng `SERVER` đổi thành `(TCP)`; `dig -x 1.1.1.1` hỏi ngược từ IP ra tên (bản ghi PTR).

`curl -v` cho thấy cả kết nối TCP lẫn header HTTP (in ra **stderr**):

```text
$ curl -v http://127.0.0.1:8080/ -o /dev/null
*   Trying 127.0.0.1:8080...
* Connected to 127.0.0.1 (127.0.0.1) port 8080
> GET / HTTP/1.1
> Host: 127.0.0.1:8080
> User-Agent: curl/8.11.1
>
< HTTP/1.0 200 OK
< Server: SimpleHTTP/0.6 Python/3.12.8
```

Dòng `*` là curl kể việc, `>` là bạn gửi đi, `<` là server trả về. `Connected` nghĩa là bắt tay ba bước đã xong.

### 9. Mở thử một dịch vụ, tìm lại và tắt nó

```bash
python3 -m http.server 8080 --bind 127.0.0.1 &    # web thử, chỉ trên loopback
nc -lvnp 4444 -s 127.0.0.1                        # chờ một kết nối TCP ở cổng 4444
```

`&` cho chạy nền (`jobs` xem, `kill %1` tắt job số 1). `nc` (netcat) là "dao đa năng" của mạng: chờ kết nối (`-l`) hoặc kết nối tới (`nc -v 127.0.0.1 4444`). Kali dùng bản *netcat-traditional*. Nếu `nc` báo sai cú pháp (bản OpenBSD), dùng `nc -lvn 127.0.0.1 4444`.

Lần từ cổng ra tiến trình rồi tắt:

```bash
sudo ss -tlpn | grep 4444            # thấy pid=3456
ps -o pid,user,etime,cmd -p 3456     # chạy lệnh gì, của ai, bao lâu rồi
ls -l /proc/3456/cwd                 # chạy từ thư mục nào
kill 3456                            # xin tắt êm; cứng đầu mới dùng kill -9
```

Ngoài đời, trước khi `kill` một tiến trình đáng ngờ, SOC **ghi lại bằng chứng** (output `ss`, `ps`, đường dẫn file) và báo trưởng nhóm: tắt vội có thể làm mất dấu vết.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Ở đâu | Tác dụng |
|---|---|---|
| `sudo ss -tulpn` | Kali | Cổng TCP/UDP đang chờ và tiến trình |
| `ss -tan`, `ss -tan state established` | Kali | Mọi kết nối TCP / chỉ kết nối đã thông |
| `ps -o pid,user,etime,cmd -p <pid>`, `kill <pid>` | Kali | Tiến trình đó là gì, tắt nó |
| `dig <tên>`, `dig +short`, `dig +tcp`, `dig -x <ip>` | Kali | Hỏi DNS |
| `curl -v <url> -o /dev/null` | Kali | Soi kết nối và header HTTP |
| `nc -lvnp <cổng> -s 127.0.0.1` / `nc -v <ip> <cổng>` | Kali | Chờ / mở một kết nối TCP thử |
| `grep -w <cổng>/tcp /etc/services` | Kali | Cổng đó thường là dịch vụ gì |

## ⚠️ Lỗi hay gặp

- **Chạy `ss -p` không có `sudo`**: cột Process trống với tiến trình của user khác (sshd, dịch vụ hệ thống). Kết luận "không có gì lạ" là vội.
- **Thiếu `-n`**: `ss` đổi cổng thành tên (`http-alt`, `ssh`), đọc chậm và dễ lẫn. Khi điều tra, luôn dùng `-n`.
- **Mở dịch vụ thử trên `0.0.0.0`**: `python3 -m http.server 8080` không có `--bind` sẽ nghe trên mọi card, máy khác trong mạng xem được thư mục của bạn. Lab luôn dùng `--bind 127.0.0.1`.
- **`Address already in use`**: cổng đang có tiến trình giữ (thường là chính dịch vụ bạn mở lần trước). Tìm bằng `ss -tlpn | grep <cổng>` rồi tắt.
- **Tin tên tiến trình**: mã độc có thể tự đặt tên giống tiến trình hệ thống. Xem thêm lệnh đầy đủ (`cmd`) và thư mục chạy (`/proc/<pid>/cwd`, `/proc/<pid>/exe`).

## ✅ Tự kiểm tra nhanh

1. Gửi SYN tới một cổng và nhận về RST. Cổng đó mở hay đóng?
2. `ss` hiện `0.0.0.0:3306` và `127.0.0.1:5432`. Cổng nào máy khác kết nối tới được?
3. DNS, DHCP, SSH, NTP: cái nào chạy trên TCP, cái nào trên UDP?
4. Thấy hàng trăm dòng `SYN-RECV` tới cổng 80 từ nhiều IP lạ. Bạn nghĩ tới gì?
5. Vì sao kết nối từ Kali tới chính nó ở `127.0.0.1:4444` hiện hai dòng `ESTAB`?

<details><summary>Đáp án</summary>

1. Đóng: hệ điều hành trả RST vì không có ai nghe ở cổng đó.
2. 3306 (nghe trên mọi card). 5432 chỉ nghe loopback, chỉ chính máy đó vào được.
3. SSH: TCP. DHCP, NTP: UDP. DNS: chủ yếu UDP 53, dùng TCP 53 khi câu trả lời lớn hoặc chuyển vùng.
4. SYN flood: kẻ tấn công gửi SYN rồi không bao giờ trả ACK, làm đầy hàng chờ của server.
5. Mỗi đầu kết nối là một socket: một dòng của phía client (cổng tạm → 4444), một dòng của phía server (4444 → cổng tạm).

</details>

## 🔗 Tham khảo thêm

- LabEx: *Network+ › Inspect Ports and Connections with netstat*; *Query DNS with dig and nslookup*.
- CCNA 200-301: mục 1.5.
- Trên Kali: `man ss`, `man dig`, `curl --help all`.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
