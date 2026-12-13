# Lab c1-b6 · Lần theo ARP và ping

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** + vài lệnh trên **Kali** · Nộp bài vào `bai-lam/c1-b6/`

> **Tình huống:** Mạng hai tầng của *Sao Mai* đã chạy. Sếp muốn có một **tài liệu chẩn đoán**: khi ai đó báo "mất mạng", nhân viên IT nhìn kết quả `ping`, `tracert`, `arp` là biết lỗi nằm ở đâu. Bạn dùng chính mạng này làm mẫu, ghi lại hình ảnh "lúc bình thường" và "lúc hỏng".

## Sơ đồ

Dùng lại mạng của lab c1-b5 (hai tầng, R-SaoMai ở giữa):

```text
   192.168.10.0/24                                 192.168.20.0/24
 PC-Lan .11 ─┐                                   ┌─ PC-Nam .11
 PC-Hoa .12 ─┴─ SW-Tang1 ── G0/0 .1 [R-SaoMai] G0/1 .1 ── SW-Tang2 ─┼─ PC-Mai .12
                                                                    └─ Web-SaoMai .100
```

## Chuẩn bị

Mở `bai-lam/c1-b5/mang.pkt`, **Save As** thành `bai-lam/c1-b6/mang.pkt`. Kiểm tra PC-Lan ping được Web-SaoMai trước khi bắt đầu.

## Nhiệm vụ

### Nhiệm vụ 1: Bảng ARP của PC-Lan

Trên PC-Lan, chạy lần lượt và copy **toàn bộ** vào `pc-lan-arp.txt`:

```text
arp -d
arp -a
ping 192.168.10.12
arp -a
ping 192.168.20.11
arp -a
```

<details><summary>💡 Gợi ý</summary>Lần <code>arp -a</code> thứ ba có thể bạn chờ thấy MAC của PC-Nam. Hãy nhìn kỹ: có địa chỉ IP nào mới xuất hiện? Đó là của ai?</details>

### Nhiệm vụ 2: Bảng ARP của router

Trên R-SaoMai: `show arp`, copy vào `R-arp.txt`.

### Nhiệm vụ 3: Nhìn ARP bay

1. PC-Lan: `arp -d`. Chuyển **Simulation**, filter chỉ để **ARP** và **ICMP**.
2. Từ PC-Lan ping PC-Hoa. Đi từng bước tới lúc switch SW-Tang1 gửi ARP Request đi. Chụp sơ đồ thấy phong bì ARP tới **những máy nào**, lưu `sim-arp.png`.
3. Mở PDU của **ARP Request** (tại PC-Lan hoặc SW-Tang1), tab **Outbound PDU Details**. Chụp phần lớp Ethernet và ARP, lưu `pdu-arp.png`.

### Nhiệm vụ 4: TTL kể chuyện

Về **Realtime**. Từ PC-Lan ping: PC-Hoa, PC-Nam, và cổng `192.168.20.1` của router. Copy vào `ttl.txt`.

### Nhiệm vụ 5: tracert

Từ PC-Lan: `tracert 192.168.20.100`. Copy vào `tracert.txt`.

### Nhiệm vụ 6: Hai kiểu hỏng

Từ PC-Lan, ping hai địa chỉ **không có thật** và copy cả hai kết quả vào `ping-loi.txt`:

1. `192.168.20.50`: mạng tầng 2 có thật, nhưng không có máy nào giữ IP này.
2. `192.168.30.5`: mạng `192.168.30.0/24` không tồn tại ở đâu cả.

### Nhiệm vụ 7: Trên Kali

Chạy (thay `<gateway>` bằng default gateway của Kali, xem `ip route`), rồi chép file sang `bai-lam/c1-b6/`:

```bash
{ ping -c 3 <gateway>; echo; ip neigh; echo; traceroute -n 1.1.1.1 || tracepath -n 1.1.1.1; } > kali.txt 2>&1
```

<details><summary>💡 Gợi ý</summary>traceroute dừng ở vài chặng rồi toàn <code>* * *</code> là bình thường trong máy ảo NAT. Bấm Ctrl+C nếu chạy quá lâu, kết quả đã có vẫn nằm trong file.</details>

### Nhiệm vụ 8: Trả lời câu hỏi

Tạo `bai-lam/c1-b6/cau-hoi.md`:

1. Trong `pc-lan-arp.txt`: sau khi ping PC-Nam, bảng ARP có **thêm IP nào**? Vì sao không phải `192.168.20.11`?
2. Trong `R-arp.txt`: những dòng nào là của chính router, nhận ra bằng cách nào? Router biết MAC của máy nào ở tầng 2, vì sao?
3. Theo `sim-arp.png` và `pdu-arp.png`: ARP Request tới những máy nào, MAC đích là gì? Có tới PC-Nam ở tầng 2 không, vì sao?
4. Trong `ttl.txt`: ghi TTL của ba lần ping. Giải thích vì sao ba số khác nhau.
5. Trong `tracert.txt`: có mấy chặng, chặng 1 là gì?
6. Hai lỗi ở nhiệm vụ 6 hiện khác nhau thế nào? Mỗi kiểu nói lên điều gì về **chỗ hỏng**?
7. Từ `kali.txt`: MAC của gateway Kali là gì? Chặng đầu tiên của traceroute có trùng gateway không?
8. Một máy lạ trong tầng 1 liên tục gửi ARP Reply "192.168.10.1 là MAC của tôi" tới PC-Lan. Chuyện gì xảy ra với dữ liệu PC-Lan gửi ra ngoài? Tấn công này tên là gì?

## 🏆 Thử thách thêm (không chấm điểm)

1. Trên Windows thật: `arp -a`, rồi `tracert 8.8.8.8`. Đếm xem bao nhiêu chặng thì ra khỏi mạng nhà mạng của bạn.
2. Trên router: `ping 192.168.20.12 repeat 20` và `traceroute 192.168.10.11`. Ký hiệu `!` và `.` nghĩa là gì?

## 📤 Nộp bài

Trong `bai-lam/c1-b6/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer |
| `pc-lan-arp.txt` | Chuỗi lệnh arp/ping trên PC-Lan |
| `R-arp.txt` | `show arp` của router |
| `sim-arp.png`, `pdu-arp.png` | ARP Request trong Simulation |
| `ttl.txt`, `tracert.txt`, `ping-loi.txt` | Output ping, tracert |
| `kali.txt` | Output trên Kali |
| `cau-hoi.md` | Trả lời 8 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Bảng ARP đi đúng ba trạng thái: trống → có PC-Hoa → có thêm 192.168.10.1 (không có PC-Nam) | `pc-lan-arp.txt` | 15 |
| 2 | `show arp` của router có địa chỉ của cả hai cổng và máy ở cả hai mạng | `R-arp.txt` | 5 |
| 3 | Ảnh Simulation thấy ARP Request phát tới mọi máy tầng 1; PDU thấy MAC đích `FFFF.FFFF.FFFF` | `sim-arp.png`, `pdu-arp.png` | 15 |
| 4 | Đủ output ping TTL, tracert tới Web-SaoMai và hai lỗi ở nhiệm vụ 6 | `ttl.txt`, `tracert.txt`, `ping-loi.txt` | 10 |
| 5 | Có output Kali thật: ping gateway, `ip neigh`, traceroute/tracepath | `kali.txt` | 5 |
| 6 | Câu 1–3: thêm IP gateway vì khác mạng thì hỏi MAC gateway; dòng Age `-` là của router; ARP broadcast bị router chặn nên không tới tầng 2 | `cau-hoi.md` | 15 |
| 7 | Câu 4–5: 128 (cùng mạng), 127 (qua 1 router), 255 (thiết bị Cisco tự trả lời); 2 chặng, chặng 1 là 192.168.10.1 | `cau-hoi.md` | 10 |
| 8 | Câu 6: timed out = gửi tới được mạng đích nhưng không ai trả lời; Destination host unreachable từ 192.168.10.1 = router không có đường tới mạng đó | `cau-hoi.md` | 10 |
| 9 | Câu 7 khớp `kali.txt`; câu 8: dữ liệu ra ngoài đi qua máy lạ (kẻ đứng giữa), ARP spoofing / ARP poisoning | `cau-hoi.md`, `kali.txt` | 15 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Xong bài này là xong 6 bài của Course 1: tiếp theo là [bài kiểm tra tổng hợp](../kiem-tra-tong-hop/bai-hoc.md).
