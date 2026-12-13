# Bài 2 · Bắt gói bằng tcpdump

> **Course 6: Mạng cho cybersecurity trên Kali** · Mã bài: `c6-b2` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Giải thích **bắt gói** (packet capture) là gì, vì sao cần quyền root, và một máy thấy được những gói nào.
- Chọn đúng card mạng để bắt (`-i eth0`, `-i lo`, `-i any`) và dùng các tuỳ chọn `-n`, `-c`, `-w`, `-r`, `-A`, `-e`.
- Viết **capture filter BPF**: `host`, `net`, `port`, `src`/`dst`, `tcp`/`udp`/`icmp`/`arp`, `and`/`or`/`not`, lọc theo cờ TCP.
- Đọc một dòng output của tcpdump: thời gian, IP và cổng, cờ TCP, `seq`, `ack`, `length`.
- Lưu gói vào file pcap, đọc lại và đếm gói theo bộ lọc.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Bắt gói là **camera an ninh** của mạng. Khi hệ thống phát hiện xâm nhập (IDS) báo động, bằng chứng cuối cùng để biết chuyện gì thật sự xảy ra là file pcap. `tcpdump` có mặt trên hầu hết máy chủ Linux, tường lửa, thiết bị mạng không có giao diện đồ hoạ, nên người làm SOC phải gõ được nó. Ở chiều ngược lại, kẻ tấn công vào được một máy cũng chạy `tcpdump` để nghe lén mật khẩu đi dạng chữ rõ. Biết viết bộ lọc giúp bạn bắt **đúng thứ cần**, không làm đầy ổ đĩa và không gom thừa dữ liệu nhạy cảm.

- CCNA mục 1.0: nhìn tận mắt những gì đã học (đóng gói ở c1-b2, ARP và ICMP ở c1-b6, TCP/UDP ở c6-b1). Thiết bị Cisco cũng có tính năng tương tự: SPAN (đẩy bản sao lưu lượng của một cổng sang cổng khác để bắt) và Embedded Packet Capture.

## 📘 Lý thuyết

### 1. Bắt gói là gì

Bình thường card mạng chỉ nhận khung gửi tới MAC của nó và khung broadcast. Khi bắt gói, card có thể chuyển sang **promiscuous mode** (chế độ "nghe tất") để nhận mọi khung đi qua dây. `tcpdump` dùng thư viện **libpcap** lấy một bản sao của từng khung đi vào và đi ra.

- Nghe được mọi thứ nên bắt gói cần quyền root: luôn có `sudo`.
- Bạn thấy gì phụ thuộc **chỗ đứng** (c1-b4): cắm vào switch thì chỉ thấy lưu lượng của chính mình và broadcast. Muốn thấy lưu lượng của máy khác phải có cổng SPAN, hub, hoặc... tấn công (MAC flooding, ARP spoofing ở bài c6-b5).
- Kali trong máy ảo thấy lưu lượng **của chính Kali**. Đủ để học, và đúng luật.

### 2. Chọn card mạng: `-i`

```text
$ sudo tcpdump -D
1.eth0 [Up, Running, Connected]
2.any (Pseudo-device that captures on all interfaces) [Up, Running]
3.lo [Up, Running, Loopback]
```

| Card | Thấy gì |
|---|---|
| `eth0` | Lưu lượng ra/vào mạng (Internet, gateway NAT, DNS) |
| `lo` | Lưu lượng tới `127.0.0.1`. Gói tới 127.0.0.1 **không bao giờ** đi qua `eth0` |
| `any` | Mọi card cùng lúc. Mỗi dòng ghi thêm tên card và chiều `In`/`Out` |

Tên card trên máy bạn có thể là `eth0`, `enp0s3`, `ens33`... (xem `ip -br a`).

### 3. Tuỳ chọn hay dùng

| Tuỳ chọn | Tác dụng |
|---|---|
| `-i <card>` | Bắt trên card nào |
| `-n` | Không đổi IP ra tên miền (nhanh hơn, không tự sinh thêm gói DNS). `-nn` không đổi cả cổng ra tên |
| `-c <số>` | Bắt đủ bấy nhiêu gói thì dừng |
| `-w <file.pcap>` | Ghi gói thô vào file (màn hình không hiện gì), mở được bằng Wireshark |
| `-r <file.pcap>` | Đọc file pcap (không cần `sudo`) |
| `-v`, `-vv` | Chi tiết hơn: TTL, checksum... |
| `-e` | Hiện cả MAC nguồn và đích (tầng 2) |
| `-A` / `-X` | In nội dung gói dạng chữ ASCII / dạng hex và ASCII |
| `-tttt` | Thời gian đầy đủ có ngày |

### 4. Đọc một dòng output

```text
10:15:01.123456 IP 127.0.0.1.51514 > 127.0.0.1.8080: Flags [S], seq 3735928559, win 65495, length 0
```

| Phần | Nghĩa |
|---|---|
| `10:15:01.123456` | Thời điểm, tới micro giây |
| `IP` | Gói IPv4 (`IP6` là IPv6, `ARP` là ARP) |
| `127.0.0.1.51514` | IP **nguồn** + `.` + cổng nguồn (cổng nằm sau dấu chấm cuối) |
| `> 127.0.0.1.8080` | IP **đích** và cổng đích |
| `Flags [S]` | Cờ TCP: đây là SYN |
| `seq`, `ack` | Số thứ tự, số xác nhận. Sau bắt tay, tcpdump in số **tương đối** (bắt đầu từ 1) |
| `length 0` | Độ dài dữ liệu tầng trên (gói bắt tay không mang dữ liệu) |

Một kết nối web đầy đủ trên `lo`:

```text
IP 127.0.0.1.51514 > 127.0.0.1.8080: Flags [S], seq 3735928559, win 65495, length 0
IP 127.0.0.1.8080 > 127.0.0.1.51514: Flags [S.], seq 1122334455, ack 3735928560, win 65483, length 0
IP 127.0.0.1.51514 > 127.0.0.1.8080: Flags [.], ack 1, win 512, length 0
IP 127.0.0.1.51514 > 127.0.0.1.8080: Flags [P.], seq 1:79, ack 1, win 512, length 78: HTTP: GET / HTTP/1.1
IP 127.0.0.1.8080 > 127.0.0.1.51514: Flags [.], ack 79, win 512, length 0
```

ICMP và DNS trên `eth0` trông thế này:

```text
IP 10.0.2.15 > 1.1.1.1: ICMP echo request, id 7, seq 1, length 64
IP 1.1.1.1 > 10.0.2.15: ICMP echo reply, id 7, seq 1, length 64
IP 10.0.2.15.45678 > 10.0.2.3.53: 2048+ [1au] A? example.com. (40)
IP 10.0.2.3.53 > 10.0.2.15.45678: 2048 2/0/1 A 23.192.228.80, A 23.192.228.84 (72)
```

`A?` là câu hỏi bản ghi A; `2/0/1` nghĩa là 2 câu trả lời, 0 bản ghi authority, 1 bản ghi additional.

### 5. Cờ TCP trong tcpdump

| tcpdump ghi | Cờ | Thường gặp khi |
|---|---|---|
| `[S]` | SYN | Mở kết nối |
| `[S.]` | SYN + ACK | Server đồng ý |
| `[.]` | ACK | Xác nhận |
| `[P.]` | PSH + ACK | Gửi dữ liệu |
| `[F.]` | FIN + ACK | Đóng êm |
| `[R]`, `[R.]` | RST | Cổng đóng, huỷ kết nối |

Dấu `.` trong ngoặc là ACK.

### 6. Capture filter BPF

Bộ lọc viết theo cú pháp **BPF** (Berkeley Packet Filter), đặt cuối lệnh, **luôn trong nháy đơn**:

| Bộ lọc | Bắt gì |
|---|---|
| `host 10.0.2.3` | Gói đi tới hoặc đi từ 10.0.2.3 |
| `src host 10.0.2.15` / `dst host ...` | Chỉ theo chiều nguồn / đích |
| `net 10.10.0.0/16` | Cả một dải |
| `port 53` | Cổng 53, cả TCP lẫn UDP |
| `tcp port 8080` | Chỉ TCP cổng 8080 |
| `icmp`, `arp`, `udp` | Theo giao thức |
| `ether host 08:00:27:aa:bb:cc` | Theo MAC |
| `not port 22` | Bỏ phiên SSH của chính bạn khi bắt trên máy từ xa |
| `host 10.0.2.15 and (port 80 or port 443)` | Kết hợp, có ngoặc |
| `tcp[tcpflags] & (tcp-syn\|tcp-ack) == tcp-syn` | Chỉ gói SYN mở kết nối (không có ACK) |

`and`, `or`, `not` viết được là `&&`, `||`, `!`. Bộ lọc cũng dùng được khi **đọc file**: `tcpdump -r bai.pcap -n 'icmp'`.

**Capture filter** (BPF) lọc **lúc bắt**: gói không khớp bị bỏ, không bao giờ vào file. **Display filter** của Wireshark lọc **lúc xem** và có cú pháp khác (bài c6-b3).

### 7. Lưu, đọc và đếm

```text
$ sudo tcpdump -i lo -n -w web.pcap 'tcp port 8080'
tcpdump: listening on lo, link-type EN10MB (Ethernet), snapshot length 262144 bytes
^C12 packets captured
12 packets received by filter
0 packets dropped by kernel
```

- Bấm `Ctrl+C` để dừng, hoặc đặt sẵn `-c 50`.
- Đọc lại: `tcpdump -r web.pcap -n`. Dòng `reading from file ...` in ra stderr, nên đếm gói chỉ cần thêm `| wc -l`:

```bash
tcpdump -r web.pcap -n 'tcp[tcpflags] & (tcp-syn|tcp-ack) == tcp-syn' | wc -l   # số kết nối được mở
```

### 8. Xem nội dung: `-A`

```text
$ tcpdump -r web.pcap -n -A 'tcp port 8080' | grep -E 'GET|Host|Server'
GET / HTTP/1.1
Host: 127.0.0.1:8080
Server: SimpleHTTP/0.6 Python/3.12.8
```

Với HTTP, FTP, Telnet, mọi thứ (kể cả mật khẩu) hiện nguyên văn. Bài c6-b3 sẽ đọc chúng thoải mái hơn bằng Wireshark.

### 9. Bắt gói có trách nhiệm

- Chỉ bắt trên máy, mạng của mình, hoặc nơi được giao **bằng văn bản**. Nghe lén mạng người khác là vi phạm pháp luật.
- File pcap chứa dữ liệu nhạy cảm (mật khẩu, cookie, nội dung thư): giữ kín, xoá khi xong việc.
- Bắt có giới hạn (`-c`, bộ lọc) để không đầy ổ đĩa và không gom thừa.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Ở đâu | Tác dụng |
|---|---|---|
| `sudo tcpdump -D` | Kali | Liệt kê card bắt được |
| `sudo tcpdump -i eth0 -n -c 10` | Kali | Bắt 10 gói trên eth0, hiện ra màn hình |
| `sudo tcpdump -i lo -n -w f.pcap 'tcp port 8080'` | Kali | Bắt vào file theo bộ lọc |
| `sudo tcpdump -i any -n -w f.pcap '<bộ lọc>'` | Kali | Bắt trên mọi card |
| `tcpdump -r f.pcap -n '<bộ lọc>'` | Kali | Đọc file, có thể lọc |
| `tcpdump -r f.pcap -n '<bộ lọc>' \| wc -l` | Kali | Đếm gói khớp |
| `tcpdump -r f.pcap -n -A` / `-e` | Kali | Xem nội dung / xem MAC |

## ⚠️ Lỗi hay gặp

- **Quên `sudo`**: tcpdump báo `You don't have permission to perform this capture on that device`.
- **Bắt sai card**: `curl 127.0.0.1` trong khi bắt trên `eth0` thì được 0 gói. Lưu lượng loopback chỉ có trên `lo` (hoặc `any`).
- **Bộ lọc không nằm trong nháy đơn**: bash hiểu `(`, `&`, `|` là lệnh của nó và báo `syntax error near unexpected token`.
- **Dùng `-w` rồi tưởng không bắt được gì**: `-w` ghi vào file, màn hình im lặng là bình thường. Xem dòng `packets captured` khi bấm `Ctrl+C`.
- **`Permission denied` khi ghi file**: tcpdump hạ quyền xuống user riêng sau khi mở card. Thêm `-Z $USER` (ví dụ `sudo tcpdump -i lo -Z $USER -w f.pcap`) hoặc ghi vào `/tmp` rồi chép về.
- **Thiếu `-n`**: tcpdump tra tên cho mọi IP, chậm, và tự sinh thêm gói DNS vào chính bản bắt của bạn.

## ✅ Tự kiểm tra nhanh

1. Bạn chạy `curl http://127.0.0.1:8080` nhưng `tcpdump -i eth0` không thấy gói nào. Vì sao?
2. Viết bộ lọc: chỉ gói DNS (cổng 53) đi tới hoặc đi từ máy `10.0.2.3`.
3. Trong dòng `IP 127.0.0.1.8080 > 127.0.0.1.51514: Flags [S.]`, ai gửi, cờ gì, nghĩa là gì?
4. Capture filter khác display filter ở điểm nào quan trọng nhất?
5. Vì sao nên thêm `-n` khi bắt gói?

<details><summary>Đáp án</summary>

1. Gói tới 127.0.0.1 đi trên card `lo`, không qua `eth0`. Bắt bằng `-i lo` hoặc `-i any`.
2. `'host 10.0.2.3 and port 53'`.
3. Server (cổng 8080) gửi cho client (cổng 51514) gói SYN-ACK: đồng ý mở kết nối, bước 2 của bắt tay.
4. Capture filter bỏ gói **ngay lúc bắt**, gói bị bỏ không bao giờ vào file; display filter chỉ ẩn gói khi xem, file vẫn đủ.
5. Không tra DNS ngược: nhanh hơn, không sinh thêm gói DNS làm bẩn bản bắt, và không để lộ với máy chủ DNS những IP bạn đang điều tra.

</details>

## 🔗 Tham khảo thêm

- LabEx: *Network+ › Analyze Ethernet Frames with tcpdump*; *Wireshark › Capture Filters*.
- CCNA 200-301: mục 1.0 (thực hành quan sát gói).
- Trên Kali: `man tcpdump`, `man pcap-filter` (đủ cú pháp BPF).

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
