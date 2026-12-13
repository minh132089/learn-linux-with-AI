# Course 6 · Ôn tập và kiểm tra tổng hợp

> **Course 6: Mạng cho cybersecurity trên Kali** · Mã bài: `c6-kt` · ⏱ ~2 giờ

Trang này giúp bạn ôn nhanh 6 bài của Course 6 trước khi làm bài kiểm tra "một ngày trực SOC". Đọc bản đồ kiến thức, tự trả lời các câu hỏi bên dưới **trước khi** mở đáp án. Câu nào sai, mở lại đúng bài có mã ghi ở đầu mục.

## 🗺️ Bản đồ kiến thức

### c6-b1 · TCP, UDP, cổng và lệnh mạng trên Kali

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| SYN → SYN-ACK → ACK | Bắt tay ba bước mở kết nối TCP |
| RST, FIN, TIME-WAIT | Đóng gắt, đóng êm, trạng thái chờ của bên đóng trước |
| `sudo ss -tulpn` | Cổng TCP/UDP đang chờ và tiến trình giữ nó |
| `ss -tan state established` | Kết nối đang thông |
| `ps -o pid,user,etime,cmd -p <pid>`, `/proc/<pid>/cwd` | Tiến trình đó là gì, chạy từ đâu |
| `127.0.0.1:<cổng>` và `0.0.0.0:<cổng>` | Chỉ máy mình / mọi máy trong mạng vào được |

**Lỗi hay gặp:** quên `sudo` nên cột Process trống; quên `-n`; tắt tiến trình lạ trước khi ghi bằng chứng.

### c6-b2 · Bắt gói bằng tcpdump

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| `sudo tcpdump -i lo / eth0 / any` | Chọn card: loopback, ra mạng, tất cả |
| `-n`, `-c`, `-w`, `-r`, `-A` | Không tra tên, giới hạn số gói, ghi file, đọc file, xem chữ |
| `host`, `port`, `src`/`dst`, `tcp`/`udp`/`icmp`/`arp` | Capture filter BPF |
| `tcp[tcpflags] & (tcp-syn\|tcp-ack) == tcp-syn` | Chỉ gói SYN mở kết nối |
| `[S]`, `[S.]`, `[.]`, `[P.]`, `[R]` | Đọc cờ TCP trong output |
| `tcpdump -r f.pcap '<lọc>' \| wc -l` | Đếm gói |

**Lỗi hay gặp:** bắt `eth0` khi lưu lượng ở `127.0.0.1`; bộ lọc thiếu nháy đơn; tưởng `-w` không bắt được gì.

### c6-b3 · Phân tích gói với Wireshark

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| `ip.addr == ...`, `tcp.port == ...`, `http.request`, `dns` | Display filter cơ bản |
| `tcp.flags.syn == 1 && tcp.flags.ack == 0`, `frame contains "..."` | Lọc theo cờ, theo chuỗi |
| Follow › TCP Stream | Đọc cả cuộc hội thoại (đỏ client, xanh server) |
| Statistics › Protocol Hierarchy / Conversations | Toàn cảnh bản ghi |
| `tshark -r f -Y '<filter>' -T fields -e <trường>` | Rút trường ra chữ |
| `http.authbasic`, `urlencoded-form.value` | Mật khẩu chữ rõ trong HTTP |

**Lỗi hay gặp:** gõ cú pháp BPF (`port 8080`) vào display filter; tưởng HTTPS che cả tên miền (SNI vẫn lộ).

### c6-b4 · Nmap: khám phá host và quét cổng

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| `nmap -sn <dải của mình>` | Tìm máy đang sống |
| `-sS` / `-sT` / `-sU` | SYN scan (root) / connect scan / UDP scan |
| `-p-`, `-p 22,80`, `--top-ports 20` | Chọn cổng |
| `open`, `closed`, `filtered`, `open\|filtered` | SYN-ACK / RST / không trả lời / UDP im lặng |
| `-sV`, `--reason`, `-oN`, `-oX` | Dịch vụ và phiên bản, lý do, lưu kết quả |
| Phạm vi được phép | 127.0.0.1, Kali, mạng NAT của bạn, `scanme.nmap.org` (nhẹ) |

**Lỗi hay gặp:** quét nhầm mạng nhà khi Kali ở chế độ Bridged; tin cột SERVICE khi không có `-sV`; đọc `open|filtered` thành `open`.

### c6-b5 · Tấn công lớp 2 và cách phòng thủ

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| ARP spoofing | Một IP có hai MAC, ARP reply dồn dập; filter `arp.duplicate-address-detected` |
| MAC flooding | Số MAC nguồn tăng vọt: `-T fields -e eth.src \| sort -u \| wc -l` |
| DHCP starvation / giả mạo | Nhiều Discover với `dhcp.hw.mac_addr` khác nhau; Offer (`dhcp.option.dhcp == 2`) từ server lạ |
| `scapy`: `Ether()/ARP()`, `wrpcap()` | Dựng gói và **ghi file**, không gửi |
| Port-security, DHCP snooping, DAI | Phòng thủ trên switch Cisco (c3-b6) |
| `mode access`, `nonegotiate`, native VLAN 999 | Chống VLAN hopping (c3-b3) |

**Lỗi hay gặp:** lọc `bootp` trên Wireshark mới; bật DAI khi chưa có DHCP snooping; quên `trust` cổng uplink.

### c6-b6 · Tường lửa trên Kali và so sánh với ACL

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| `table inet ...`, `chain input { type filter hook input priority 0; policy drop; }` | Khung ruleset |
| `ct state established,related accept` | Cho gói trả về: tường lửa có trạng thái |
| `iif "lo" accept`, `tcp dport 22 accept` | Cho loopback, cho SSH |
| `drop` / `reject with tcp reset` | nmap thấy `filtered` / `closed` |
| `nft -c -f`, `nft -f`, `nft -a list`, `replace`/`delete rule ... handle N` | Kiểm tra, nạp, sửa luật |
| Backup → `delete table` → so sánh | Hoàn tác an toàn |

**Lỗi hay gặp:** thiếu luật trạng thái nên "mất Internet"; chặn `lo`; luật cho phép đứng trước luật chặn nên luật chặn vô tác dụng.

## ✅ Tự hỏi mình trước khi làm

1. `ss -tulpn` thấy `0.0.0.0:31337` của tiến trình `python3`. Ba lệnh tiếp theo bạn chạy là gì, theo thứ tự nào?
2. Viết lệnh tcpdump: bắt trên loopback, không tra tên, chỉ TCP cổng 8080 hoặc 9999, ghi vào `x.pcap`.
3. Viết display filter: yêu cầu HTTP có thông tin đăng nhập Basic.
4. SYN scan cổng 8080 mà không nhận gì về. nmap ghi trạng thái gì, và thường do đâu?
5. Vì sao `-sV` có thể báo sai phần mềm của một cổng?
6. Trong pcap, 40 DHCP Discover trong 1 giây, mỗi cái một MAC client khác nhau. Đó là gì, chặn bằng gì?
7. Hai Offer: một từ `10.10.10.1`, một từ `10.10.10.200` có router và DNS là `10.10.10.200`. Máy mới nhận Offer lạ thì sao?
8. Một ruleset có `policy drop` nhưng không có luật `ct state established,related accept`. Triệu chứng là gì?
9. Ruleset có `iif "lo" accept` rồi mới tới `iif "lo" tcp dport 4444 drop`. Cổng 4444 có bị chặn không?
10. ACL Cisco và security group AWS khác nhau ở điểm quan trọng nhất nào?

<details><summary>Đáp án</summary>

1. Lấy PID từ `ss`, rồi `ps -o pid,user,etime,cmd -p <pid>`, `ls -l /proc/<pid>/cwd` (và thử `nc -v -w 2` xem nó nói gì). Ghi bằng chứng xong mới `kill`.
2. `sudo tcpdump -i lo -n -w x.pcap 'tcp port 8080 or tcp port 9999'`.
3. `http.authorization` (hoặc `http.authbasic`).
4. `filtered`: thường do tường lửa `drop`.
5. `-sV` đọc banner và đoán theo mẫu; dịch vụ có thể tự khai banner giả (honeypot, mã độc giả dạng).
6. DHCP starvation. Chặn bằng DHCP snooping có `limit rate` và port-security trên cổng người dùng.
7. Máy dùng `10.10.10.200` làm gateway và DNS: kẻ tấn công đứng giữa, đọc và giả mạo DNS.
8. Máy không duyệt web, không hỏi DNS được: gói trả về bị `policy drop`.
9. Không: gói đã khớp `iif "lo" accept` và dừng ở đó.
10. ACL không trạng thái (phải tính cả chiều về), security group có trạng thái và chỉ có luật cho phép.

</details>

## 🧪 Bài lab kiểm tra

Làm [lab.md](lab.md): "Một ngày trực SOC". Đạt từ **80%** là qua Course 6; dưới 80% thì ôn lại các bài có nhãn ở tiêu chí chưa đạt rồi làm lại.
