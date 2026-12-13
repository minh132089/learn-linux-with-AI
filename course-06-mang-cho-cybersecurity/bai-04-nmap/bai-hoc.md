# Bài 4 · Nmap: khám phá host và quét cổng

> **Course 6: Mạng cho cybersecurity trên Kali** · Mã bài: `c6-b4` · ⏱ ~2,5 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Nêu rõ **được quét ở đâu, không được quét ở đâu**, và vì sao quét cổng trái phép là chuyện pháp lý.
- Dùng `nmap -sn` tìm máy đang sống trong một dải mạng của mình.
- Chọn kiểu quét phù hợp: `-sS` (SYN), `-sT` (connect), `-sU` (UDP), và chọn cổng bằng `-p`, `--top-ports`, `-p-`.
- Đọc đúng các trạng thái `open`, `closed`, `filtered`, `open|filtered` và giải thích chúng bằng bắt tay TCP (c6-b1).
- Dùng `-sV` để đoán dịch vụ và phiên bản, `-O` để đoán hệ điều hành, lưu kết quả bằng `-oN`, `-oX`.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Nmap là bước **trinh sát** (reconnaissance) của mọi cuộc kiểm thử xâm nhập, và cũng là công cụ kiểm kê của người phòng thủ: quét chính mạng của mình để biết đang lộ những cổng nào trước khi kẻ xấu biết. Hiểu nmap gửi gói gì cũng giúp SOC **nhận ra** một cuộc quét trong log hay pcap: một IP gửi SYN tới hàng trăm cổng trong vài giây.

- CCNA mục 5.1: mối đe doạ, lỗ hổng và cách giảm thiểu. Kiểm kê cổng mở là bước đầu của giảm thiểu.
- Quét **không xin phép** máy, mạng của người khác có thể bị coi là hành vi tấn công. Ở Việt Nam, xâm nhập trái phép vào mạng máy tính của người khác có thể bị xử lý hình sự (Bộ luật Hình sự, Điều 289). Pentester luôn có **giấy phép bằng văn bản** ghi rõ phạm vi.

## 📘 Lý thuyết

### 1. Được quét ở đâu

| Mục tiêu | Được phép? |
|---|---|
| `127.0.0.1` và các dịch vụ bạn tự mở | ✅ |
| Kali của bạn, mạng ảo NAT của máy ảo (mạng riêng do VirtualBox/VMware tạo) | ✅ |
| `scanme.nmap.org` | ✅ quét **nhẹ** (vài chục cổng, không dồn dập), đây là máy Nmap dựng ra cho người học |
| Nền tảng luyện tập hợp pháp (LabEx, TryHackMe, Hack The Box) | ✅ theo luật của nền tảng |
| Mạng nhà (máy của người thân), mạng công ty, quán cà phê, IP "thử xem" trên Internet | ❌ |

Kali để chế độ **Bridged** thì nằm chung dải với mạng nhà: khi đó **không** quét cả dải, chỉ quét IP của chính Kali.

### 2. Chỉ định mục tiêu và cổng

```bash
nmap 127.0.0.1                 # một IP
nmap 10.0.2.0/24               # cả dải (chỉ khi là mạng NAT của bạn)
nmap scanme.nmap.org           # tên miền
nmap -sL 10.0.2.0/24           # chỉ liệt kê mục tiêu, không gửi gói nào
```

| Chọn cổng | Nghĩa |
|---|---|
| (không ghi) | 1000 cổng TCP phổ biến nhất |
| `-p 22,80,443` | Đúng các cổng này |
| `-p 1-1024` | Một dải |
| `-p-` | Cả 65535 cổng |
| `--top-ports 20` / `-F` | 20 / 100 cổng phổ biến nhất |

### 3. Khám phá host: `-sn`

`-sn` chỉ hỏi "máy có sống không", **không quét cổng**:

- Trong **cùng mạng LAN**, chạy bằng root: gửi **ARP request** (c1-b6). Máy nào có IP thì phải trả lời ARP, kể cả khi tường lửa chặn ping.
- Mạng khác: gửi ICMP echo, TCP SYN tới 443, TCP ACK tới 80, ICMP timestamp.

```text
$ sudo nmap -sn 10.0.2.0/24
Nmap scan report for 10.0.2.2
Host is up (0.00030s latency).
MAC Address: 52:54:00:12:35:02 (QEMU virtual NIC)
Nmap scan report for 10.0.2.15
Host is up.
Nmap done: 256 IP addresses (2 hosts up) scanned in 2.05 seconds
```

`-Pn` làm ngược lại: bỏ bước khám phá, coi như máy sống và quét cổng luôn (dùng khi máy chặn mọi kiểu ping).

### 4. Các kiểu quét cổng

| Kiểu | Cờ | Gửi gì | Cần root | Ghi chú |
|---|---|---|---|---|
| SYN scan | `-sS` | SYN; nhận SYN-ACK thì gửi **RST**, không hoàn tất bắt tay | Có | Mặc định khi chạy bằng root. Nhanh, "nửa mở" (half-open) |
| Connect scan | `-sT` | Bắt tay **đủ ba bước** qua hệ điều hành rồi đóng | Không | Mặc định khi không có root. Dễ bị ứng dụng ghi log hơn |
| UDP scan | `-sU` | Gói UDP (rỗng hoặc đúng giao thức) | Có | Rất chậm vì phải chờ; chỉ quét vài cổng |

Bằng tcpdump (c6-b2) trên `lo`, một cổng mở trông thế này:

```text
-sS:  [S] →   ← [S.]   [R] →                 (không bao giờ ESTABLISHED)
-sT:  [S] →   ← [S.]   [.] →   [R.] →        (bắt tay xong rồi mới huỷ)
```

### 5. Đọc trạng thái cổng

| Trạng thái | TCP: nmap nhận được | UDP: nmap nhận được |
|---|---|---|
| `open` | SYN-ACK | Một gói UDP trả lời |
| `closed` | RST | ICMP *port unreachable* |
| `filtered` | Không gì cả, hoặc ICMP *unreachable* khác | ICMP *unreachable* khác |
| `open\|filtered` | | Không gì cả: có thể mở mà dịch vụ im lặng, có thể bị chặn |

`filtered` gần như luôn là dấu hiệu có **tường lửa** chặn kiểu `drop` (bài c6-b6). Thêm `--reason` để nmap ghi lý do: `syn-ack`, `reset`, `no-response`.

### 6. Dịch vụ, phiên bản, hệ điều hành

Không có `-sV`, cột SERVICE chỉ là **đoán theo số cổng** (bảng `nmap-services`). Có `-sV`, nmap kết nối, đọc **banner** và gửi thử các câu hỏi để nhận ra phần mềm thật:

```text
$ nmap -sV -p 2222,8080 127.0.0.1
PORT     STATE SERVICE VERSION
2222/tcp open  ssh     OpenSSH 8.9p1 Ubuntu 3ubuntu0.10 (Ubuntu Linux; protocol 2.0)
8080/tcp open  http    SimpleHTTPServer 0.6 (Python 3.12.8)
```

-sV tin vào banner: một dịch vụ giả gửi banner giả thì nmap báo sai (đó cũng là cách các **honeypot** đánh lừa kẻ tấn công). Bạn sẽ tự thấy trong lab.

| Tuỳ chọn | Tác dụng | Lưu ý |
|---|---|---|
| `-sV` | Dò dịch vụ và phiên bản | Gửi nhiều gói hơn |
| `-O` | Đoán hệ điều hành qua "dấu vân tay" TCP/IP | Cần root |
| `-sC` | Chạy các script NSE mặc định | Có script khá "mạnh tay" |
| `-A` | Gộp `-O -sV -sC --traceroute` | **Ồn**, không dùng với `scanme.nmap.org` |
| `-T0` … `-T5` | Tốc độ, mặc định `-T3` | `-T4`, `-T5` dồn dập, dễ bị chặn |
| `-v`, `--reason` | Kể chi tiết, ghi lý do của từng trạng thái | |

### 7. Lưu kết quả

| Tuỳ chọn | Định dạng | Dùng để |
|---|---|---|
| `-oN file.txt` | Chữ, giống màn hình | Đọc, nộp báo cáo |
| `-oX file.xml` | XML | Nhập vào công cụ khác, so sánh |
| `-oG file.gnmap` | Mỗi máy một dòng | `grep` nhanh |
| `-oA ten` | Cả ba cùng lúc | Thói quen tốt khi quét thật |

### 8. Đọc một kết quả quét đầy đủ

```text
$ sudo nmap -sS -p- 127.0.0.1
Starting Nmap 7.95 ( https://nmap.org ) at 2026-12-13 10:20 +07
Nmap scan report for localhost (127.0.0.1)
Host is up (0.0000060s latency).
Not shown: 65533 closed tcp ports (reset)
PORT     STATE SERVICE
2222/tcp open  EtherNetIP-1
8080/tcp open  http-proxy

Nmap done: 1 IP address (1 host up) scanned in 1.05 seconds
```

- `Not shown: 65533 closed tcp ports (reset)`: các cổng còn lại đều trả RST, nmap không in ra cho gọn.
- SERVICE `EtherNetIP-1`, `http-proxy` chỉ là đoán theo bảng cổng (tên có thể khác trên máy bạn). Muốn biết thật: `-sV`.
- So kết quả với `ss -tlpn` (c6-b1): quét từ bên ngoài phải khớp với cái máy tự khai.

### 9. Phía phòng thủ thấy gì

- Trong pcap: một IP nguồn gửi `[S]` tới rất nhiều cổng khác nhau trong thời gian ngắn, phần lớn nhận `[R.]`.
- Display filter Wireshark: `tcp.flags.syn == 1 && tcp.flags.ack == 0`, rồi xem **Statistics › Conversations**.
- Cách giảm thiểu: tắt dịch vụ không cần (c6-b1), tường lửa `drop` cổng không dùng (c6-b6), IDS như Snort/Suricata cảnh báo quét, và kiểm kê định kỳ bằng chính nmap.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Ở đâu | Tác dụng |
|---|---|---|
| `sudo nmap -sn <dải của bạn>` | Kali | Tìm máy đang sống |
| `sudo nmap -sS -p- 127.0.0.1` | Kali | SYN scan mọi cổng TCP |
| `nmap -sT -p 1-10000 127.0.0.1` | Kali | Connect scan, không cần root |
| `sudo nmap -sU -p 53,161,5005 127.0.0.1` | Kali | UDP scan vài cổng |
| `nmap -sV -p <cổng> <đích>` | Kali | Dịch vụ và phiên bản |
| `sudo nmap -O 127.0.0.1` | Kali | Đoán hệ điều hành |
| `nmap -sV --top-ports 20 scanme.nmap.org -oN f.txt` | Kali | Quét nhẹ máy được phép, lưu kết quả |
| `--reason`, `-v` | Kali | Lý do của từng trạng thái, kể chi tiết |

## ⚠️ Lỗi hay gặp

- **Quét nhầm phạm vi**: gõ `192.168.1.0/24` khi Kali ở chế độ Bridged là đang quét mạng nhà, có cả máy của người khác. Xem `ip route` trước khi quét dải.
- **Quên `sudo` với `-sS`, `-sU`, `-O`**: nmap báo `You requested a scan type which requires root privileges` và dừng.
- **Kết luận "máy chết" vì `-sn` không thấy**: máy ở mạng khác có thể chặn mọi kiểu ping. Thử `-Pn` với vài cổng.
- **Đọc `open|filtered` thành `open`**: với UDP, im lặng không chứng minh cổng mở.
- **Dùng `-A`, `-T5`, `-p-` với `scanme.nmap.org`**: trái luật chơi của máy đó. Chỉ quét nhẹ: `--top-ports 20 -sV`.
- **Tin cột SERVICE khi không có `-sV`**: đó chỉ là tên thường gặp của số cổng, không phải dịch vụ thật.

## ✅ Tự kiểm tra nhanh

1. `-sS` và `-sT` khác nhau ở gói thứ ba thế nào? Kiểu nào dễ bị ứng dụng ghi log hơn?
2. Cổng TCP trả RST thì nmap ghi gì? Không trả gì thì ghi gì?
3. Vì sao quét UDP chậm và hay ra `open|filtered`?
4. `nmap 127.0.0.1` không có `-sV` báo `8080/tcp open http-proxy`. Có chắc 8080 đang chạy proxy không?
5. Kali ở chế độ Bridged, IP `192.168.1.23/24`. Bạn được quét gì?

<details><summary>Đáp án</summary>

1. `-sS` gửi RST thay cho ACK nên bắt tay không bao giờ xong; `-sT` gửi ACK hoàn tất rồi mới đóng. `-sT` dễ bị ghi log hơn vì ứng dụng thấy một kết nối thật.
2. RST: `closed`. Không trả gì: `filtered`.
3. UDP không bắt tay: cổng mở thường im lặng (không có câu hỏi đúng giao thức thì không trả lời), nmap phải chờ hết thời gian, và Linux giới hạn tốc độ gửi ICMP unreachable.
4. Không. Đó là tên đoán theo số cổng. Dùng `-sV` hoặc `ss -tlpn` để biết thật (trong lab là web Python).
5. Chỉ IP của chính Kali (và máy Windows của bạn). Không quét cả dải vì có máy của người khác.

</details>

## 🔗 Tham khảo thêm

- LabEx: *Nmap for Beginners* (cả khoá); trang luyện *Nmap Practice*.
- CCNA 200-301: mục 5.1.
- `man nmap`; sách miễn phí *Nmap Network Scanning* trên nmap.org (chương Port Scanning Basics).

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
