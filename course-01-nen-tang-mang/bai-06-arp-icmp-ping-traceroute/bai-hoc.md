# Bài 6 · ARP, ICMP, ping và traceroute

> **Course 1: Nền tảng mạng & Packet Tracer** · Mã bài: `c1-b6` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Giải thích **ARP** tìm địa chỉ MAC từ địa chỉ IP thế nào, và vì sao máy hỏi MAC của **gateway** khi gửi ra mạng khác.
- Đọc bảng ARP trên PC (`arp -a`), router (`show arp`) và Kali (`ip neigh`).
- Hiểu `ping` dùng **ICMP** echo, đọc được TTL, thời gian và các thông báo lỗi.
- Dùng `tracert` / `traceroute` để thấy gói tin đi qua những router nào.
- Từ kết quả ping, đoán được **lỗi nằm ở đâu**: máy mình, gateway, hay mạng đích.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

ARP **không có xác thực**: máy nào trả lời trước thì được tin. Đó là gốc của **ARP spoofing**, kiểu tấn công kẻ đứng giữa (man-in-the-middle) kinh điển trong mạng LAN: kẻ xấu tự nhận "tôi là gateway", rồi đọc mọi dữ liệu đi qua (Course 6 sẽ nhận diện nó trong file pcap). ICMP thì vừa là công cụ chẩn đoán, vừa là công cụ **trinh sát**: ping sweep tìm máy đang sống, traceroute vẽ sơ đồ mạng của mục tiêu. Nhiều tường lửa chặn ICMP vì lý do đó, nên "ping không được" chưa chắc là máy đã tắt.

- CCNA mục 1.10 (kiểm tra kết nối từ máy khách) và 3.2 (router quyết định chuyển gói thế nào).

## 📘 Lý thuyết

### 1. Vì sao cần ARP

Gói IP đi trong LAN phải được bọc trong **khung Ethernet**, mà khung cần **MAC đích** (bài c1-b4). Máy chỉ biết IP đích. **ARP** (Address Resolution Protocol) hỏi: *"Ai giữ IP này? Cho tôi MAC của bạn."*

```text
PC-Lan (192.168.10.11) muốn gửi cho PC-Hoa (192.168.10.12):

1. ARP Request  — broadcast  FFFF.FFFF.FFFF:  "Ai là 192.168.10.12? Báo 192.168.10.11"
2. ARP Reply    — unicast    về PC-Lan:        "192.168.10.12 là 0060.2F84.7B12"
3. PC-Lan ghi vào bảng ARP (cache) và gửi gói thật.
```

Kết quả được nhớ trong **bảng ARP** một thời gian, lần sau không phải hỏi lại. Đó là lý do **gói ping đầu tiên** hay bị mất: máy còn đang chờ ARP.

### 2. Gửi ra mạng khác: hỏi MAC của gateway

Bài c1-b5: đích **khác mạng** thì gửi cho gateway. Vậy máy hỏi ARP **MAC của gateway**, không phải MAC của máy đích:

```text
PC-Lan → PC-Nam (192.168.20.11, khác mạng)
  Khung 1 (Tầng 1):  MAC nguồn PC-Lan    → MAC đích R-SaoMai G0/0   | IP 192.168.10.11 → 192.168.20.11
  Khung 2 (Tầng 2):  MAC nguồn R G0/1    → MAC đích PC-Nam          | IP 192.168.10.11 → 192.168.20.11
```

**IP nguồn/đích giữ nguyên suốt đường đi, MAC thay mới ở mỗi chặng.** Router bóc khung cũ, xem IP đích, tra bảng định tuyến, bọc khung mới.

### 3. Xem bảng ARP

PC trong Packet Tracer và Windows thật:

```text
C:\>arp -a
  Internet Address      Physical Address      Type
  192.168.10.1          0002.17a4.c301        dynamic
  192.168.10.12         0060.2f84.7b12        dynamic

C:\>arp -d          ← xoá bảng ARP (Windows thật cần quyền Administrator)
```

Router:

```text
R1# show arp
Protocol  Address          Age (min)  Hardware Addr   Type   Interface
Internet  192.168.10.1            -   0002.17a4.c301  ARPA   GigabitEthernet0/0
Internet  192.168.10.11           3   0001.4268.3a01  ARPA   GigabitEthernet0/0
```

Dòng có Age `-` là địa chỉ **của chính router**.

Kali:

```bash
ip neigh            # 10.0.2.2 dev eth0 lladdr 52:54:00:12:35:02 REACHABLE
```

### 4. ICMP và ping

**ICMP** (Internet Control Message Protocol) nằm ở tầng 3, đi cùng IP, dùng để **báo lỗi và chẩn đoán**. `ping` gửi *Echo Request* và chờ *Echo Reply*.

```text
Reply from 192.168.20.11: bytes=32 time<1ms TTL=127
```

- **time**: thời gian khứ hồi (round-trip).
- **TTL** (Time To Live): mỗi router đi qua **trừ 1**. Về 0 thì gói bị bỏ (chống gói chạy vòng mãi). PC trong Packet Tracer và Windows bắt đầu từ 128, Linux từ 64, thiết bị Cisco từ 255. Thấy `TTL=127` từ một máy Windows nghĩa là đã qua **1 router**.

Ping từ router có kiểu hiển thị riêng:

```text
R1# ping 192.168.20.11
!!!!!                              ← mỗi ! là một reply, . là mất gói
Success rate is 100 percent (5/5)
```

### 5. Đọc lỗi ping

| Kết quả | Thường do |
|---|---|
| `Request timed out.` | Gửi đi rồi nhưng không ai trả lời: máy đích tắt, rút dây, tường lửa chặn ICMP, hoặc đường về hỏng |
| `Reply from <gateway>: Destination host unreachable.` | **Router** nói nó không có đường tới mạng đích |
| `Destination host unreachable` (không kèm IP router) hoặc `General failure` | Máy mình không gửi đi được: sai gateway, sai IP, card mạng tắt |
| Mất gói đầu, sau đó Reply đều | Bình thường: chờ ARP |

Quy trình kiểm tra từ trong ra ngoài: `ping 127.0.0.1` (TCP/IP của máy) → ping IP của chính mình → ping gateway → ping máy ở mạng khác → ping tên miền.

### 6. traceroute: gói đi qua những đâu

`tracert` (Windows, PC trong Packet Tracer) và `traceroute` (Linux) gửi gói với **TTL = 1, 2, 3...**. Router nào làm TTL về 0 sẽ gửi lại ICMP *Time Exceeded*, nhờ đó lộ địa chỉ của mình:

```text
C:\>tracert 192.168.20.11
Tracing route to 192.168.20.11 over a maximum of 30 hops:
  1   0 ms   0 ms   0 ms   192.168.10.1      ← gateway (router)
  2   0 ms   0 ms   0 ms   192.168.20.11     ← tới đích
Trace complete.
```

Dòng có `*  *  *` là chặng không trả lời (router chặn ICMP hoặc hỏng đường). Trên Kali:

```bash
traceroute -n 1.1.1.1      # -n: không tra tên, chạy nhanh hơn
tracepath -n 1.1.1.1       # có sẵn nếu chưa cài traceroute
```

### 7. Xem ARP trong Simulation

Trong Simulation, filter **ARP** và **ICMP**, xoá bảng ARP trên PC (`arp -d`), rồi ping. Bạn sẽ thấy phong bì ARP **bay tới mọi máy** trong mạng (broadcast) trước, chỉ đúng máy được hỏi trả lời, sau đó mới tới phong bì ICMP. Mở PDU của ARP Request: MAC đích ở lớp Ethernet là `FFFF.FFFF.FFFF`.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Ở đâu | Tác dụng |
|---|---|---|
| `arp -a` / `arp -d` | PC (PT), Windows | Xem / xoá bảng ARP |
| `show arp` | router `#` | Bảng ARP của router |
| `ip neigh` | Kali | Bảng ARP (neighbor) |
| `ping <ip>` | mọi nơi | Gửi ICMP echo (Kali: thêm `-c 4` để dừng sau 4 gói) |
| `tracert <ip>` | PC (PT), Windows | Các chặng tới đích |
| `traceroute -n <ip>` / `tracepath -n <ip>` | Kali | Như trên |

## ⚠️ Lỗi hay gặp

- **Tưởng PC hỏi MAC của máy đích ở mạng khác**: không, nó hỏi MAC của **gateway**.
- **Ping trên Kali chạy mãi**: Linux ping không tự dừng. Dùng `-c 4` hoặc `Ctrl+C`.
- **Kết luận "máy tắt" vì ping không được**: tường lửa Windows mặc định chặn ping tới. Thử cách khác (Course 6: quét cổng).
- **Đọc nhầm TTL là số chặng**: TTL là số còn lại. Số router đã qua = giá trị khởi đầu − TTL nhận được.
- **traceroute trong VM NAT chỉ thấy vài chặng rồi `* * *`**: bình thường, nhiều router của nhà mạng không trả lời.

## ✅ Tự kiểm tra nhanh

1. ARP Request gửi tới MAC đích nào? ARP Reply gửi tới đâu?
2. PC-Lan ping PC-Nam (khác mạng) lần đầu. Bảng ARP của PC-Lan có MAC của PC-Nam không?
3. Ping một máy Linux qua 2 router, nhận `TTL=62`. Có hợp lý không?
4. PC ping ra ngoài nhận `Reply from 192.168.10.1: Destination host unreachable`. Lỗi nằm ở PC hay ở router?

<details><summary>Đáp án</summary>

1. Request gửi broadcast `FFFF.FFFF.FFFF`; Reply gửi unicast về đúng máy hỏi.
2. Không. Chỉ có MAC của gateway `192.168.10.1`.
3. Hợp lý: Linux bắt đầu từ 64, qua 2 router còn 62.
4. Ở router (hoặc phía sau nó): PC đã tới được gateway, nhưng router không có đường tới mạng đích.

</details>

## 🔗 Tham khảo thêm

- LabEx: *Network+ › Explore Address Resolution with ARP*; *Explore IP Address Types and Reachability*.
- CCNA 200-301: mục 1.10, 3.2.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
