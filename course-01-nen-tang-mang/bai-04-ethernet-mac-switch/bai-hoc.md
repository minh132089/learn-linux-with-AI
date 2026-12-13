# Bài 4 · Ethernet, địa chỉ MAC và switch

> **Course 1: Nền tảng mạng & Packet Tracer** · Mã bài: `c1-b4` · ⏱ ~2 giờ · Độ khó: ★★☆☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Đọc được cấu trúc một **khung Ethernet** và một **địa chỉ MAC** (OUI, unicast, broadcast).
- Giải thích switch **học**, **chuyển tiếp**, **phát tràn** (flood) và **lọc** khung như thế nào.
- Đọc bảng MAC bằng `show mac address-table`, tìm ra máy nào cắm ở cổng nào.
- Đếm **miền đụng độ** (collision domain) và **miền quảng bá** (broadcast domain) trên một sơ đồ.
- Xem địa chỉ MAC trên Windows và Kali (`getmac`, `ip link`).

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Bảng MAC là "sổ địa chỉ" của switch, và cũng là mục tiêu tấn công: **MAC flooding** nhồi hàng nghìn MAC giả cho tới khi bảng đầy, switch quay sang phát tràn mọi khung như một hub, kẻ tấn công nghe lén được dữ liệu của người khác. **MAC spoofing** giả MAC của máy khác để qua mặt bộ lọc. Khi điều tra sự cố, `show mac address-table` giúp lần ra **máy lạ cắm ở cổng nào** trong toà nhà. Bạn sẽ học cách chặn ở bài bảo mật lớp 2 (Course 3).

- CCNA mục 1.3 (giao diện, cáp) và 1.13 (khái niệm switching).

## 📘 Lý thuyết

### 1. Địa chỉ MAC

**MAC** (Media Access Control) là địa chỉ **48 bit** gắn với card mạng, viết thành 12 chữ số hex:

| Kiểu viết | Ở đâu |
|---|---|
| `00-1A-2B-3C-4D-5E` | Windows |
| `00:1a:2b:3c:4d:5e` | Linux |
| `001A.2B3C.4D5E` | Cisco IOS, Packet Tracer |

- **3 byte đầu là OUI**: mã của hãng sản xuất. Ví dụ `08:00:27` là card mạng ảo VirtualBox, `00:0C:29` là VMware. Tra OUI giúp đoán thiết bị lạ là gì.
- **Broadcast**: `FFFF.FFFF.FFFF`, gửi cho **mọi máy** trong mạng.
- MAC chỉ có ý nghĩa **trong một mạng LAN** (tầng 2). Ra khỏi router là thay MAC mới (bài c1-b6).
- MAC đổi được bằng phần mềm, nên **không dùng MAC để xác thực**.

### 2. Khung Ethernet

```text
┌──────────┬──────────┬──────┬───────────────────────┬─────┐
│ MAC đích │ MAC nguồn│ Type │ Dữ liệu (gói IP...)   │ FCS │
│  6 byte  │  6 byte  │2 byte│   46 – 1500 byte      │4 byte│
└──────────┴──────────┴──────┴───────────────────────┴─────┘
```

- **Type** cho biết bên trong là gì: `0x0800` là IPv4, `0x0806` là ARP, `0x86DD` là IPv6.
- **FCS**: mã kiểm tra lỗi. Khung hỏng thì bị bỏ.
- 1500 byte là **MTU** của Ethernet.

### 3. Switch học và chuyển khung thế nào

Mỗi khung đi vào, switch làm hai việc:

1. **Học**: ghi *MAC nguồn* + *cổng vào* vào bảng MAC.
2. **Chuyển**: tra *MAC đích* trong bảng:
   - Có trong bảng, ở cổng khác → gửi **đúng một cổng** đó (*forward*).
   - Có trong bảng, ở chính cổng vào → bỏ (*filter*).
   - Không có, hoặc là broadcast → gửi ra **mọi cổng trừ cổng vào** (*flood*).

Ví dụ: bảng rỗng, PC1 (cổng Fa0/1) gửi cho PC2 (Fa0/2):

```text
PC1 → switch: học "MAC PC1 ở Fa0/1"; chưa biết PC2 → flood ra Fa0/2, Fa0/3, ...
PC2 trả lời:  học "MAC PC2 ở Fa0/2"; đã biết PC1 → chỉ gửi ra Fa0/1
```

Mục trong bảng tự xoá sau **300 giây** không thấy khung từ MAC đó (aging time).

### 4. Đọc bảng MAC

```text
SW1# show mac address-table
          Mac Address Table
-------------------------------------------

Vlan    Mac Address       Type        Ports
----    -----------       --------    -----

   1    0001.4268.3a01    DYNAMIC     Fa0/1
   1    0060.2f84.7b12    DYNAMIC     Fa0/2
   1    00d0.97a1.5c03    DYNAMIC     Gig0/1
```

- **DYNAMIC**: học được tự động. **STATIC**: nhập tay.
- Một cổng có **nhiều MAC** (như `Gig0/1` nối sang switch khác) nghĩa là sau cổng đó có nhiều máy.
- `clear mac address-table dynamic`: xoá các mục học được, để quan sát switch học lại từ đầu.

### 5. Hub và switch, miền đụng độ và miền quảng bá

- **Hub** nhận gì phát ra mọi cổng. Mọi máy cắm vào hub chung một **miền đụng độ**: hai máy cùng gửi là va nhau, và ai cũng "nghe" được dữ liệu của người khác.
- **Switch**: **mỗi cổng là một miền đụng độ riêng**, chạy song công (full-duplex), không va chạm.
- **Miền quảng bá**: vùng mà một khung broadcast đi tới được. Switch **chuyển** broadcast ra mọi cổng nên mọi máy sau các switch nối nhau vẫn chung một miền quảng bá. **Router chặn broadcast**, mỗi cổng router là một miền quảng bá riêng (VLAN ở Course 3 cũng chia được).

Cách đếm nhanh: *miền đụng độ* = số đường nối có ít nhất một đầu là switch/router (hub gom chung); *miền quảng bá* = số mạng mà router (hoặc VLAN) tách ra.

### 6. Cáp và cổng

- **Cáp thẳng** (straight-through): nối khác loại (PC–switch, switch–router).
- **Cáp chéo** (crossover): nối cùng loại (switch–switch, PC–PC). Thiết bị đời mới có **Auto-MDIX** tự xử lý, nhưng đề CCNA vẫn hỏi.
- Cổng `FastEthernet` (Fa) là 100 Mbps, `GigabitEthernet` (Gi/G) là 1000 Mbps.
- `show interfaces status` (trên switch) xem nhanh cổng nào đang nối, tốc độ, song công.

### 7. Xem MAC trên máy thật

**Windows** (PowerShell):

```powershell
getmac /v
ipconfig /all        # dòng "Physical Address"
```

**Kali**:

```bash
ip link              # dòng "link/ether 08:00:27:..." là MAC
ip -br link          # gọn: tên card, trạng thái, MAC
```

Trong Packet Tracer, PC → Command Prompt → `ipconfig /all` cũng có dòng *Physical Address*.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Ở đâu | Tác dụng |
|---|---|---|
| `show mac address-table` | switch `#` | Bảng MAC: VLAN, MAC, kiểu, cổng |
| `clear mac address-table dynamic` | switch `#` | Xoá các MAC học được |
| `show interfaces status` | switch `#` | Trạng thái, tốc độ từng cổng |
| `ipconfig /all` | PC (PT), Windows | Xem MAC (Physical Address) |
| `getmac /v` | Windows | Liệt kê MAC từng card |
| `ip -br link` | Kali | Tên card, trạng thái, MAC |

## ⚠️ Lỗi hay gặp

- **Bảng MAC trống**: chưa có máy nào gửi gì. Ping qua lại một lượt rồi xem lại.
- **Tưởng switch biết sẵn mọi máy**: switch chỉ biết MAC **nguồn** của khung nó đã thấy.
- **Đếm miền quảng bá theo số switch**: switch không chia miền quảng bá, router (hoặc VLAN) mới chia.
- **Nhầm định dạng MAC**: `0001.4268.3A01` và `00-01-42-68-3A-01` là một. So sánh theo 12 chữ số hex.
- **Dùng MAC để "chặn người lạ"**: MAC giả được. Cần xác thực thật (802.1X) hoặc ít nhất port-security (Course 3).

## ✅ Tự kiểm tra nhanh

1. Switch nhận một khung có MAC đích chưa có trong bảng. Nó làm gì?
2. Sơ đồ: 6 PC cắm vào 1 switch. Có bao nhiêu miền đụng độ, bao nhiêu miền quảng bá?
3. Thay switch ở câu 2 bằng hub thì sao?
4. MAC `08:00:27:AB:CD:EF` gợi ý thiết bị gì?

<details><summary>Đáp án</summary>

1. Phát tràn (flood) ra mọi cổng trừ cổng nhận vào.
2. 6 miền đụng độ (mỗi cổng một), 1 miền quảng bá.
3. 1 miền đụng độ, 1 miền quảng bá.
4. OUI `08:00:27` là card mạng ảo của VirtualBox: một máy ảo.

</details>

## 🔗 Tham khảo thêm

- LabEx: *Network+ › Identify MAC and IP Addresses*; *Configure Ethernet Interfaces with ethtool* (`ethtool eth0` xem tốc độ, song công trên Linux).
- CCNA 200-301: mục 1.3, 1.13.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
