# Bài 1 · Mạng máy tính là gì và Packet Tracer

> **Course 1: Nền tảng mạng & Packet Tracer** · Mã bài: `c1-b1` · ⏱ ~2 giờ · Độ khó: ★☆☆☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Giải thích được mạng máy tính là gì, phân biệt **LAN**, **WAN** và Internet.
- Kể tên và nhận ra các thiết bị mạng chính: PC, server, switch, router, access point, firewall.
- Cài đặt và mở được **Cisco Packet Tracer**, biết các vùng chính trên giao diện.
- Tự dựng một mạng nhỏ (PC + switch), đặt địa chỉ IP và `ping` thành công.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Mọi cuộc tấn công qua mạng đều đi trên cùng những dây cáp, switch, router mà bạn sắp học. Người làm bảo mật phải **vẽ được sơ đồ mạng** trong đầu: máy nào nằm cùng mạng với máy nào, gói tin đi qua thiết bị nào, chỗ nào đặt tường lửa. Kỹ sư SOC đọc cảnh báo "máy 10.1.5.23 kết nối lạ tới router biên" mà không hình dung được sơ đồ thì không biết bắt đầu điều tra từ đâu.

- CCNA mục 1.1 và 1.2 hỏi đúng phần này: vai trò từng thiết bị và các kiểu topology.
- Packet Tracer cho bạn một "phòng lab" miễn phí: cấu hình sai bao nhiêu lần cũng không làm hỏng mạng thật.

## 📘 Lý thuyết

### 1. Mạng máy tính là gì

**Mạng máy tính** là các thiết bị nối với nhau để **trao đổi dữ liệu**: chia sẻ file, máy in, truy cập web, gọi video...

| Khái niệm | Nghĩa | Ví dụ |
|---|---|---|
| **Host** (máy đầu cuối) | Thiết bị gửi hoặc nhận dữ liệu | Laptop, điện thoại, máy chủ web |
| **Client** | Host xin dịch vụ | Trình duyệt mở trang web |
| **Server** | Host cung cấp dịch vụ | Máy chủ web, máy chủ DNS |
| **Thiết bị trung gian** | Chuyển dữ liệu giữa các host | Switch, router, access point |
| **Môi trường truyền** | Đường đi của tín hiệu | Cáp đồng, cáp quang, sóng Wi-Fi |

### 2. LAN, WAN và Internet

- **LAN** (Local Area Network): mạng trong một khu vực nhỏ do **một tổ chức quản lý**: nhà bạn, một văn phòng, một tầng toà nhà. Tốc độ cao, thường là Ethernet (cáp) và Wi-Fi.
- **WAN** (Wide Area Network): mạng nối các LAN ở **xa nhau** (Hà Nội ↔ TP.HCM), thường thuê đường truyền của nhà mạng (Viettel, VNPT, FPT...).
- **Internet**: mạng của các mạng, nối hàng triệu LAN và WAN trên thế giới.

Ở nhà bạn, cục "modem Wi-Fi" nhà mạng lắp thường là **router + switch + access point + modem** gộp làm một. Trong doanh nghiệp, mỗi việc do một thiết bị riêng đảm nhận.

### 3. Các thiết bị mạng chính

| Thiết bị | Làm gì | Biểu tượng trong Packet Tracer |
|---|---|---|
| **Switch** | Nối nhiều host **trong cùng một LAN**, chuyển dữ liệu theo địa chỉ **MAC** (bài c1-b4) | Hình hộp chữ nhật có mũi tên hai chiều |
| **Router** | Nối **các mạng khác nhau** (LAN với LAN, LAN với Internet), chọn đường theo địa chỉ **IP** (bài c1-b5) | Hình tròn có mũi tên chéo |
| **Access point (AP)** | Cho thiết bị không dây vào LAN | Hộp có ăng-ten |
| **Firewall** | Lọc lưu lượng theo luật, chặn truy cập không được phép | Hình bức tường |
| **Hub** (cũ) | Như switch nhưng "ngu": nhận gì phát ra mọi cổng | Hộp nhỏ, ít dùng nay |

Mẹo nhớ: **switch nối máy trong nhà, router nối nhà này với nhà khác.**

### 4. Topology: cách bố trí mạng

- **Hình sao (star)**: mọi host cắm về một switch ở giữa. Phổ biến nhất trong LAN. Một dây hỏng chỉ mất một máy, switch hỏng thì mất cả mạng.
- **Hình lưới (mesh)**: nhiều đường nối dự phòng giữa các router. Dùng ở lõi mạng và WAN.
- **Phân cấp hai/ba lớp**: access (switch cho người dùng) → distribution → core. Bạn sẽ gặp ở Course 3.

Thêm hai khái niệm hay gặp: **băng thông** (bandwidth, bao nhiêu bit mỗi giây: 100 Mbps, 1 Gbps) và **độ trễ** (latency, mất bao lâu để gói tin tới nơi, tính bằng ms).

### 5. Cài Cisco Packet Tracer (Windows)

Packet Tracer là phần mềm **giả lập mạng miễn phí** của Cisco.

1. Tạo tài khoản miễn phí tại [netacad.com](https://www.netacad.com) (Cisco Networking Academy).
2. Đăng nhập, ghi danh khoá miễn phí *Getting Started with Cisco Packet Tracer* (hoặc vào mục **Resources › Download Packet Tracer**), tải bản **Windows 64-bit** mới nhất.
3. Chạy file cài đặt, bấm Next tới hết.
4. Mở Packet Tracer lần đầu: đăng nhập bằng tài khoản NetAcad vừa tạo.

> Tài khoản Cisco là của bạn: tự đăng nhập, đừng đưa mật khẩu cho AI hay người khác.

### 6. Làm quen giao diện

```text
┌───────────────────────────────────────────────────────────┐
│ Menu · thanh công cụ                                      │
├───────────────────────────────────────────────────────────┤
│                                                           │
│        Vùng làm việc (Logical workspace)                  │
│        kéo thiết bị vào đây, nối dây                       │
│                                                           │
├──────────────────────────────┬────────────────────────────┤
│ Ô chọn loại thiết bị (dưới   │ Realtime ⇄ Simulation      │
│ trái) → ô chọn mẫu thiết bị   │ (dưới phải, bài c1-b2)     │
└──────────────────────────────┴────────────────────────────┘
```

- **Ô chọn loại thiết bị** (góc dưới trái): *Network Devices* (Routers, Switches...), *End Devices* (PC, Laptop, Server...), *Connections* (hình tia sét).
- Bấm một loại → hàng bên cạnh hiện các **mẫu**. Giáo trình dùng switch `2960-24TT`, router `2911`, `PC`, `Server`.
- **Nối dây**: chọn *Connections*, chọn tia sét vàng *Automatically Choose Connection Type*, bấm vào thiết bị thứ nhất rồi thiết bị thứ hai. Packet Tracer tự chọn cáp và cổng.
- **Đèn trên dây**: 🟢 xanh là thông; 🟠 cam là cổng switch đang "khởi động" (khoảng 30 giây, chờ là được); 🔴 đỏ là đứt hoặc cổng đang tắt.
- **Cấu hình PC**: bấm vào PC → tab **Desktop** → **IP Configuration** (đặt IP) hoặc **Command Prompt** (gõ `ping`, `ipconfig`).
- Lưu file: `Ctrl+S`, đuôi `.pkt`.

### 7. Mạng đầu tiên: hai PC và một switch

1. Kéo một switch `2960-24TT` và hai `PC` vào vùng làm việc.
2. Nối mỗi PC với switch bằng tia sét vàng. Chờ đèn chuyển xanh.
3. PC0 → Desktop → IP Configuration → *Static*: IPv4 Address `192.168.1.10`, Subnet Mask `255.255.255.0` (bấm vào ô mask là tự điền).
4. PC1: `192.168.1.20`, mask `255.255.255.0`.
5. PC0 → Command Prompt:

```text
C:\>ping 192.168.1.20

Pinging 192.168.1.20 with 32 bytes of data:

Reply from 192.168.1.20: bytes=32 time<1ms TTL=128
Reply from 192.168.1.20: bytes=32 time<1ms TTL=128
Reply from 192.168.1.20: bytes=32 time<1ms TTL=128
Reply from 192.168.1.20: bytes=32 time<1ms TTL=128

Ping statistics for 192.168.1.20:
    Packets: Sent = 4, Received = 4, Lost = 0 (0% loss),
```

`Reply from` nghĩa là PC1 đã trả lời: hai máy nói chuyện được với nhau. Bạn sẽ hiểu `ping` chạy thế nào ở bài c1-b6, còn IP và mask ở bài c1-b5.

### 8. Nhìn mạng thật của bạn

Trên **Windows** (máy thật, không phải Packet Tracer), mở PowerShell:

```powershell
ipconfig
```

Tìm card mạng đang dùng (Wi-Fi hoặc Ethernet): **IPv4 Address** là địa chỉ máy bạn, **Default Gateway** thường là cục router Wi-Fi nhà bạn. Đó chính là một LAN thật, giống mạng bạn vừa dựng.

## 🧾 Bảng tóm tắt

| Việc | Cách làm trong Packet Tracer |
|---|---|
| Thêm thiết bị | Ô chọn loại (dưới trái) → kéo mẫu vào vùng làm việc |
| Nối dây tự động | *Connections* → tia sét vàng → bấm 2 thiết bị |
| Đặt IP cho PC | PC → Desktop → IP Configuration → Static |
| Gõ lệnh trên PC | PC → Desktop → Command Prompt |
| Đổi tên hiển thị | Bấm vào tên dưới biểu tượng rồi gõ tên mới |
| Lưu bài | `Ctrl+S` (file `.pkt`) |

## ⚠️ Lỗi hay gặp

- **Ping ngay khi đèn còn cam**: vài gói đầu bị `Request timed out`. Chờ đèn xanh rồi ping lại.
- **Gõ IP vào nhầm PC** hoặc trùng IP giữa hai máy: mỗi host một IP riêng.
- **Quên subnet mask**: bấm vào ô Subnet Mask để Packet Tracer tự điền `255.255.255.0`.
- **Nhầm cổng console với cổng mạng**: cáp console (xanh nhạt) chỉ để cấu hình thiết bị, không truyền dữ liệu. Dùng tia sét vàng cho chắc.
- **Quên lưu**: Packet Tracer không tự lưu. Lưu vào `bai-lam/c1-b1/` thường xuyên.

## ✅ Tự kiểm tra nhanh

1. Máy in trong văn phòng và laptop của bạn cùng cắm vào một switch. Đó là LAN hay WAN?
2. Muốn nối mạng văn phòng với Internet, cần thiết bị nào?
3. Đèn trên dây giữa PC và switch màu cam. Bạn làm gì?
4. Nhà bạn có một cục Wi-Fi nhà mạng. Nó gộp những vai trò nào?

<details><summary>Đáp án</summary>

1. LAN: cùng một khu vực, cùng một tổ chức quản lý.
2. Router (nối mạng khác nhau). Thường thêm firewall để lọc lưu lượng.
3. Chờ khoảng 30 giây: cổng switch đang khởi động. Vẫn cam mãi hoặc đỏ thì kiểm tra cổng, dây.
4. Modem (nối đường nhà mạng), router, switch (vài cổng LAN), access point (Wi-Fi), thường có cả tường lửa đơn giản.

</details>

## 🔗 Tham khảo thêm

- Cisco NetAcad: khoá miễn phí *Getting Started with Cisco Packet Tracer*.
- LabEx: *CompTIA Network+ Training Labs › Identify MAC and IP Addresses*.
- CCNA 200-301: mục 1.1 (vai trò thiết bị), 1.2 (topology).

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
