# Bài 5 · Tấn công lớp 2 và cách phòng thủ

> **Course 6: Mạng cho cybersecurity trên Kali** · Mã bài: `c6-b5` · ⏱ ~2,5 giờ · Độ khó: ★★★★☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Giải thích vì sao mạng LAN (lớp 2) dễ bị tấn công: ARP, bảng MAC, DHCP đều **tin nhau mà không xác thực**.
- Mô tả cách chạy của **ARP spoofing**, **MAC flooding**, **DHCP starvation / DHCP giả mạo** và **VLAN hopping**.
- Nhận ra dấu hiệu của từng kiểu trong file pcap bằng Wireshark và `tshark`.
- Dùng `scapy` để **tạo** gói mô phỏng và ghi ra file (`wrpcap`), **không gửi** gói nào lên mạng.
- Ghép mỗi kiểu tấn công với cấu hình phòng thủ Cisco đã học ở c3-b3 và c3-b6.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Phần lớn tường lửa đặt ở **biên** mạng, nhìn ra Internet. Kẻ đã vào được bên trong LAN (máy nhiễm mã độc, nhân viên tò mò, laptop lạ cắm vào ổ mạng phòng họp) thì không đi qua tường lửa đó. Từ một cổng switch, hắn có thể đứng giữa đường của cả phòng (man-in-the-middle), đọc mật khẩu chữ rõ (c6-b3), phát DHCP giả để đổi gateway và DNS của nạn nhân. Người SOC phải nhận ra các dấu hiệu này trong pcap; người quản trị phải bật đúng tính năng bảo vệ trên switch.

- CCNA mục 5.1 (mối đe doạ và cách giảm thiểu) và 5.7 (DHCP snooping, Dynamic ARP Inspection, port security). Bài này là nửa "nhìn thấy" của c3-b6.

> ⚖️ Gửi ARP giả, nhồi MAC hay phát DHCP giả lên mạng thật (kể cả mạng nhà, mạng công ty nơi bạn làm) là **tấn công**. Trong giáo trình, bạn chỉ **tạo file pcap mô phỏng** và phân tích nó.

## 📘 Lý thuyết

### 1. Vì sao lớp 2 dễ bị lừa

| Cơ chế (đã học) | Tin vào điều gì | Kẻ xấu lợi dụng |
|---|---|---|
| ARP (c1-b6) | Ai trả lời ARP thì tin, kể cả trả lời khi không ai hỏi | ARP spoofing |
| Bảng MAC của switch (c1-b4) | MAC nguồn trong khung là thật; bảng có giới hạn | MAC flooding |
| DHCP (c5-b1) | Server nào trả Offer trước thì nhận | DHCP giả mạo, DHCP starvation |
| Trunk, DTP, native VLAN (c3-b3) | Khung không có tag thuộc native VLAN; cổng tự thương lượng trunk | VLAN hopping |

### 2. ARP spoofing (ARP poisoning)

Kẻ tấn công liên tục gửi **ARP reply không ai hỏi** (gratuitous hoặc unsolicited):

```text
Gửi PC-Lan:    "10.10.20.1 (gateway) is-at 00:0c:29:66:66:66"   ← MAC của kẻ tấn công
Gửi gateway:   "10.10.20.15 (PC-Lan) is-at 00:0c:29:66:66:66"
```

Hai bên ghi MAC sai vào bảng ARP, mọi gói giữa PC-Lan và gateway chạy qua máy kẻ tấn công: hắn đọc, sửa, rồi chuyển tiếp nên nạn nhân không thấy gì lạ.

**Dấu hiệu trong pcap:**

- Một IP được báo là của **hai MAC** khác nhau. Wireshark gắn cảnh báo `duplicate use of 10.10.20.1 detected!`, lọc bằng `arp.duplicate-address-detected`.
- Rất nhiều ARP reply (`arp.opcode == 2`) từ cùng một MAC, đều đặn, không có request tương ứng.
- Sau đó, gói IP của nạn nhân gửi ra ngoài có **MAC đích** là MAC kẻ tấn công, không phải MAC gateway.

Trên máy nạn nhân: `arp -a` (Windows) hoặc `ip neigh` (Kali) thấy MAC của gateway trùng MAC của một máy khác trong LAN.

### 3. MAC flooding

Công cụ như `macof` gửi hàng nghìn khung mỗi giây, mỗi khung một **MAC nguồn giả** khác nhau. Bảng MAC của switch (vài nghìn mục) đầy, switch không học thêm được và phải **phát tràn** (flood) khung tới MAC lạ ra mọi cổng như một hub (c1-b4). Kẻ tấn công nghe được khung của người khác.

**Dấu hiệu:** số MAC nguồn khác nhau tăng vọt trong vài giây, đều từ một cổng; switch log báo bảng MAC đầy. Đếm bằng:

```bash
tshark -r l2.pcap -T fields -e eth.src | sort -u | wc -l
```

### 4. DHCP starvation và DHCP giả mạo

- **DHCP starvation**: gửi hàng trăm DHCP Discover, mỗi cái một MAC client giả (trường `chaddr`), xin hết địa chỉ của pool. Người dùng thật không còn IP (APIPA 169.254.x.x, c2-b4).
- **DHCP giả mạo (rogue DHCP)**: dựng một DHCP server lạ trả Offer **nhanh hơn** server thật, trong đó **router** (gateway) và **DNS** trỏ về máy kẻ tấn công. Nạn nhân tự nguyện gửi mọi thứ qua hắn.

Hai kiểu hay đi cùng nhau: làm cạn server thật, rồi phát server giả.

**Dấu hiệu:** Offer (`dhcp.option.dhcp == 2`) đến từ một IP/MAC không phải server của công ty; option router, DNS trỏ về IP lạ; rất nhiều Discover với `dhcp.hw.mac_addr` khác nhau.

```bash
tshark -r l2.pcap -Y 'dhcp.option.dhcp == 2' -T fields \
  -e eth.src -e ip.src -e dhcp.ip.your -e dhcp.option.router -e dhcp.option.domain_name_server
```

### 5. VLAN hopping (nhắc lại c3-b3)

- **Switch spoofing**: máy tấn công giả làm switch, nói DTP để cổng tự lên **trunk**, thế là thấy mọi VLAN.
- **Double tagging**: khung mang **hai tag** 802.1Q, tag ngoài là native VLAN. Switch đầu tiên bóc tag ngoài (vì native không gắn tag khi gửi qua trunk), switch thứ hai đọc tag trong và đưa khung sang VLAN nạn nhân. Chỉ đi được một chiều.

Phòng thủ: cổng người dùng `switchport mode access` + `switchport nonegotiate`, native VLAN là một VLAN không dùng (999), không gán cổng người dùng vào native VLAN.

### 6. Mô phỏng an toàn bằng scapy

`scapy` là thư viện Python để **dựng gói từng lớp**. Các lớp nối với nhau bằng dấu `/`, giống đóng gói ở c1-b2:

```python
from scapy.all import Ether, ARP, wrpcap

p = Ether(src="00:0c:29:66:66:66", dst="00:50:56:aa:20:15") / \
    ARP(op=2, hwsrc="00:0c:29:66:66:66", psrc="10.10.20.1",
        hwdst="00:50:56:aa:20:15", pdst="10.10.20.15")
p.show()                    # in từng trường của gói ra màn hình
wrpcap("thu.pcap", [p])     # GHI ra file, không gửi đi đâu cả
```

| Hàm scapy | Làm gì | Trong giáo trình |
|---|---|---|
| `wrpcap(file, ds)` | Ghi danh sách gói vào file pcap | ✅ dùng |
| `rdpcap(file)` | Đọc file pcap vào Python | ✅ dùng |
| `send()`, `sendp()`, `sr()`, `srp()` | **Gửi** gói lên mạng | ❌ không dùng |

Trường ARP: `op=1` là request (who-has), `op=2` là reply (is-at); `psrc`/`hwsrc` là IP/MAC **người gửi tự khai**, `pdst`/`hwdst` là của người nhận.

### 7. Đọc pcap tấn công bằng tshark

Mẹo: in đúng trường cần, rồi dùng `sort | uniq -c` để đếm theo nhóm.

```text
$ tshark -r l2.pcap -Y 'arp.opcode == 2' -T fields -e arp.src.proto_ipv4 -e arp.src.hw_mac | sort | uniq -c
      1 10.10.20.1	00:1e:7a:10:20:01
      5 10.10.20.1	00:0c:29:66:66:66
      5 10.10.20.15	00:0c:29:66:66:66
```

Đọc: `10.10.20.1` lúc đầu là `00:1e:7a:10:20:01` (gateway thật), sau đó **năm lần** được báo là `00:0c:29:66:66:66`. Cùng MAC đó còn tự nhận là `10.10.20.15`. Một MAC nhận hai IP của hai máy khác nhau: dấu hiệu đứng giữa.

| Display filter | Tìm gì |
|---|---|
| `arp.duplicate-address-detected` | IP được khai bởi hai MAC |
| `arp.opcode == 2` | ARP reply |
| `arp.opcode == 2 && eth.dst == ff:ff:ff:ff:ff:ff` | Gratuitous ARP gửi broadcast |
| `dhcp` | Mọi gói DHCP (Wireshark cũ gọi là `bootp`) |
| `dhcp.option.dhcp == 1` / `== 2` | Discover / Offer |
| `eth.src == 00:0c:29:66:66:66` | Mọi khung của một MAC nghi ngờ |

**Statistics › Endpoints › Ethernet** cho thấy ngay số MAC và MAC nào "ồn" nhất.

### 8. Ghép dấu hiệu với phòng thủ

| Tấn công | Dấu hiệu chính | Phòng thủ trên switch Cisco (c3-b6, c3-b3) |
|---|---|---|
| MAC flooding | Hàng trăm MAC nguồn mới từ một cổng | `switchport port-security`, `switchport port-security maximum 2`, `violation restrict` hoặc `shutdown` |
| DHCP starvation | Nhiều Discover, `chaddr` khác nhau | DHCP snooping + `ip dhcp snooping limit rate 10`, port-security |
| DHCP giả mạo | Offer từ server lạ, router/DNS lạ | `ip dhcp snooping`, `ip dhcp snooping vlan 20`, chỉ cổng nối server thật có `ip dhcp snooping trust` |
| ARP spoofing | Một IP hai MAC, ARP reply dồn dập | `ip arp inspection vlan 20` (DAI, dựa trên bảng DHCP snooping), cổng uplink `ip arp inspection trust` |
| VLAN hopping | Khung hai tag, DTP từ cổng người dùng | `switchport mode access`, `switchport nonegotiate`, `switchport trunk native vlan 999` |

Ngoài switch: mã hoá đường truyền (HTTPS, SSH, VPN) làm cho kẻ đứng giữa có thấy gói cũng không đọc được; 802.1X bắt thiết bị xác thực trước khi cổng mở.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Ở đâu | Tác dụng |
|---|---|---|
| `python3 tao-l2.py` | Kali | Chạy script scapy, tạo file pcap mô phỏng |
| `capinfos l2.pcap` | Kali | Số gói, thời lượng của file |
| `tshark -r f -q -z io,phs` | Kali | Các giao thức trong file |
| `tshark -r f -Y '<filter>' -T fields -e ... \| sort \| uniq -c` | Kali | Đếm theo nhóm (IP–MAC, MAC nguồn...) |
| `tshark -r f -T fields -e eth.src \| sort -u \| wc -l` | Kali | Số MAC nguồn khác nhau |
| Statistics › Endpoints › Ethernet | Wireshark | MAC nào gửi nhiều nhất |
| `ip neigh` / `arp -a` | Kali / Windows | Kiểm tra MAC của gateway trên máy nghi bị đầu độc |

## ⚠️ Lỗi hay gặp

- **Dùng `sendp()` "cho giống thật"**: đó là gửi gói tấn công lên mạng. Lab chỉ dùng `wrpcap`.
- **Lọc `bootp` trên Wireshark mới**: từ Wireshark 3.0 giao thức tên là `dhcp`. Thấy thanh đỏ thì đổi tên.
- **Kết luận ARP spoofing chỉ vì có gratuitous ARP**: máy vừa đổi IP, cụm máy chủ dự phòng (HSRP, cluster) cũng gửi gratuitous ARP hợp lệ. Cần thêm dấu hiệu: một IP hai MAC, MAC lạ, lặp dồn dập.
- **Bật DAI mà chưa bật DHCP snooping**: DAI so ARP với bảng binding của DHCP snooping; không có bảng thì chặn nhầm mọi máy (trừ máy có ARP ACL tĩnh).
- **Quên `trust` cho cổng uplink**: bật DHCP snooping xong, chính server thật ở sau uplink cũng bị chặn, cả công ty mất IP.

## ✅ Tự kiểm tra nhanh

1. Vì sao ARP spoofing làm được man-in-the-middle mà nạn nhân không thấy mất mạng?
2. Trong pcap, dấu hiệu nào phân biệt MAC flooding với một switch bình thường?
3. Offer từ `10.10.20.250` có option router `10.10.20.250`, DNS `10.10.20.250`. Nguy hiểm thế nào?
4. Tính năng nào của Cisco chặn được DHCP giả mạo? Cổng nào phải đặt `trust`?
5. `scapy` có hàm `wrpcap` và `sendp`. Khác nhau thế nào, giáo trình chỉ dùng hàm nào?

<details><summary>Đáp án</summary>

1. Kẻ tấn công nhận gói rồi **chuyển tiếp** tới đích thật (bật IP forwarding), nên kết nối vẫn chạy; hắn chỉ đứng giữa để đọc hoặc sửa.
2. Số MAC nguồn khác nhau tăng vọt trong thời gian rất ngắn, phần lớn chỉ xuất hiện một lần và đi ra từ cùng một cổng.
3. Nạn nhân dùng máy lạ làm gateway và DNS: mọi gói ra ngoài đi qua hắn, và hắn trả lời DNS giả để dẫn nạn nhân tới trang giả mạo.
4. DHCP snooping. Chỉ cổng hướng về DHCP server thật (uplink, cổng nối server) đặt `ip dhcp snooping trust`.
5. `wrpcap` ghi gói vào file; `sendp` gửi gói ra card mạng. Giáo trình chỉ dùng `wrpcap`.

</details>

## 🔗 Tham khảo thêm

- LabEx: *Cybersecurity Labs for Beginners* (phần Wireshark).
- CCNA 200-301: mục 5.1, 5.7.
- Tài liệu scapy: *scapy.readthedocs.io* (mục Usage, phần đọc/ghi pcap).

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
