# Bài 2 · Mô hình OSI và TCP/IP

> **Course 1: Nền tảng mạng & Packet Tracer** · Mã bài: `c1-b2` · ⏱ ~2 giờ · Độ khó: ★★☆☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Kể đúng thứ tự 7 tầng OSI và 4 tầng TCP/IP, biết mỗi tầng lo việc gì.
- Giải thích **đóng gói** (encapsulation): dữ liệu được "bọc" thêm header thế nào khi đi xuống từng tầng.
- Gọi đúng tên **PDU** ở mỗi tầng: data, segment, packet, frame, bit.
- Dùng chế độ **Simulation** của Packet Tracer để xem từng gói tin và các header bên trong.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Người làm bảo mật nói chuyện bằng "tầng": *tấn công tầng 2* (ARP spoofing), *tường lửa tầng 4* (lọc theo cổng), *WAF tầng 7* (lọc HTTP). Khi đọc gói tin trong Wireshark (Course 6), bạn sẽ thấy đúng từng lớp header của bài này xếp chồng lên nhau. Xử lý sự cố cũng đi theo tầng: dây có cắm không (tầng 1) → có địa chỉ IP chưa (tầng 3) → dịch vụ có chạy không (tầng 7).

- CCNA mục 1.1 và 1.5 dùng mô hình này để giải thích vai trò thiết bị, TCP và UDP.

## 📘 Lý thuyết

### 1. Vì sao cần mô hình phân tầng

Gửi một trang web qua mạng gồm rất nhiều việc: đổi chữ thành bit, tìm đường, chia nhỏ dữ liệu, sắp xếp lại, báo lỗi... Người ta **chia việc thành tầng**: mỗi tầng chỉ lo một phần và chỉ nói chuyện với tầng ngay trên, ngay dưới. Nhờ vậy hãng làm card mạng không cần biết trình duyệt viết thế nào.

### 2. Mô hình OSI (7 tầng)

| # | Tầng | Lo việc gì | Ví dụ | PDU |
|---|---|---|---|---|
| 7 | Application (ứng dụng) | Giao thức ứng dụng dùng | HTTP, DNS, SSH | Data |
| 6 | Presentation (trình bày) | Định dạng, mã hoá, nén | TLS, JPEG, UTF-8 | Data |
| 5 | Session (phiên) | Mở, giữ, đóng phiên làm việc | | Data |
| 4 | Transport (giao vận) | Chia nhỏ, đánh số, **cổng** (port), tin cậy hay không | TCP, UDP | **Segment** (TCP) / datagram (UDP) |
| 3 | Network (mạng) | **Địa chỉ IP**, tìm đường giữa các mạng | IPv4, IPv6, ICMP | **Packet** |
| 2 | Data Link (liên kết dữ liệu) | **Địa chỉ MAC**, gửi trong cùng một mạng | Ethernet, Wi-Fi | **Frame** |
| 1 | Physical (vật lý) | Tín hiệu điện, ánh sáng, sóng | Cáp đồng, cáp quang | **Bit** |

Câu nhớ từ tầng 1 lên 7: ***P**lease **D**o **N**ot **T**hrow **S**ausage **P**izza **A**way*.

### 3. Mô hình TCP/IP (4 tầng)

OSI là mô hình để **học và nói chuyện**. Internet thật chạy theo **TCP/IP**, gộp tầng lại:

| TCP/IP | Tương ứng OSI | Giao thức |
|---|---|---|
| Application | 5, 6, 7 | HTTP, DNS, DHCP, SSH |
| Transport | 4 | TCP, UDP |
| Internet | 3 | IP, ICMP |
| Network Access (Link) | 1, 2 | Ethernet, Wi-Fi |

### 4. Đóng gói và mở gói

Khi PC gửi một yêu cầu HTTP, dữ liệu đi **xuống** các tầng, mỗi tầng thêm header của mình:

```text
Tầng 7  [ HTTP: GET /index.html ]                                   ← Data
Tầng 4  [ TCP: cổng nguồn 1025, cổng đích 80 ][ Data ]              ← Segment
Tầng 3  [ IP: từ 192.168.10.11 tới 192.168.10.100 ][ Segment ]      ← Packet
Tầng 2  [ Ethernet: MAC đích, MAC nguồn ][ Packet ][ FCS ]          ← Frame
Tầng 1  0101100101110...                                            ← Bit
```

Máy nhận làm ngược lại: **mở gói** từ tầng 1 lên, mỗi tầng đọc và bỏ header của mình. Đây là **encapsulation / de-encapsulation**.

### 5. Thiết bị làm việc ở tầng nào

| Thiết bị | Đọc tới tầng | Dựa vào |
|---|---|---|
| Hub, cáp | 1 | Chỉ chuyển tiếp tín hiệu |
| Switch | 2 | Địa chỉ MAC trong frame |
| Router | 3 | Địa chỉ IP trong packet |
| Firewall, host | 3–7 | IP, cổng, có khi cả nội dung |

### 6. Cổng (port) ở tầng 4, xem trước

Một máy chủ chạy nhiều dịch vụ cùng lúc. **Cổng** cho biết dữ liệu dành cho dịch vụ nào: HTTP `80`, HTTPS `443`, SSH `22`, DNS `53`. Phía client dùng một **cổng nguồn** ngẫu nhiên lớn hơn 1024. **TCP** có bắt tay và gửi lại khi mất (tin cậy), **UDP** gửi luôn không hỏi (nhanh). Course 6 đi sâu phần này.

### 7. Chế độ Simulation trong Packet Tracer

Góc dưới phải có hai tab: **Realtime** (chạy thật, nhanh) và **Simulation** (chạy chậm từng bước).

1. Bấm **Simulation**. Bảng **Simulation Panel** hiện ra với danh sách sự kiện (*Event List*).
2. Bấm **Edit Filters** (hoặc *Show All/None*) để chỉ hiện giao thức bạn quan tâm, ví dụ ICMP, ARP, HTTP, TCP, DNS.
3. Tạo lưu lượng: mở PC gõ `ping`, hoặc mở trình duyệt. Gói tin hiện thành **phong bì** trên sơ đồ.
4. Bấm **Capture/Forward** (nút ▶|) để đi từng bước, hoặc **Play** (▶) để chạy liên tục.
5. Bấm vào **ô màu** ở cột *Type/Info* trong Event List (hoặc vào phong bì) để mở **PDU Information**:
   - Tab **OSI Model**: các tầng thiết bị đã xử lý (*In Layers* / *Out Layers*) và lý do.
   - Tab **Inbound/Outbound PDU Details**: từng header, ví dụ `Ethernet II`, `IP`, `TCP`, `HTTP`, với từng trường như địa chỉ, cổng.

### 8. Máy chủ web trong Packet Tracer

Thêm một **Server** (End Devices), đặt IP. Tab **Services → HTTP** đã bật sẵn với trang mẫu. Từ PC: **Desktop → Web Browser**, gõ `http://<IP server>` rồi **Go**.

## 🧾 Bảng tóm tắt

| Tầng OSI | PDU | Địa chỉ/định danh | Thiết bị |
|---|---|---|---|
| 7 Application | Data | tên miền, URL | host |
| 4 Transport | Segment | số cổng | firewall, host |
| 3 Network | Packet | địa chỉ IP | router |
| 2 Data Link | Frame | địa chỉ MAC | switch |
| 1 Physical | Bit | | cáp, hub |

## ⚠️ Lỗi hay gặp

- **Lẫn thứ tự tầng**: nhớ câu *Please Do Not Throw Sausage Pizza Away* (từ 1 lên 7).
- **Nghĩ switch đọc IP**: switch (lớp 2 thường) chỉ nhìn MAC. Router mới đọc IP.
- **Nhầm segment với packet**: segment là TCP/UDP (tầng 4), packet là IP (tầng 3).
- **Simulation không thấy gói**: chưa bật giao thức trong Edit Filters, hoặc tạo lưu lượng khi còn ở Realtime.
- **Trình duyệt PC báo "Request Timeout"**: sai IP server, hoặc server chưa có IP. Ping server trước.

## ✅ Tự kiểm tra nhanh

1. Router làm việc ở tầng nào? Nó đọc địa chỉ gì?
2. Header TCP chứa thông tin gì quan trọng nhất cho việc "đưa đúng dịch vụ"?
3. PDU ở tầng 2 tên là gì? Nó có phần đuôi tên là gì?
4. Một tường lửa chặn "mọi kết nối tới cổng 23". Nó lọc ở tầng nào?

<details><summary>Đáp án</summary>

1. Tầng 3 (Network), đọc địa chỉ IP.
2. Số cổng (port): cổng đích cho biết dịch vụ nào, ví dụ 80 là HTTP.
3. Frame. Phần đuôi là FCS (Frame Check Sequence), dùng để phát hiện lỗi.
4. Tầng 4 (Transport), vì cổng nằm trong header TCP/UDP.

</details>

## 🔗 Tham khảo thêm

- LabEx: *Network+ › Analyze Ethernet Frames with tcpdump* (xem trước cách đọc header trên Linux); *Wireshark for Beginners* (giao diện).
- CCNA 200-301: mục 1.1, 1.5.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
