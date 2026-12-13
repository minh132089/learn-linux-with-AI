# Lab c3-b4 · Cho các phòng nói chuyện với nhau

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** (hai file: phần A và phần B) · Nộp bài vào `bai-lam/c3-b4/`

> **Tình huống:** Sau khi tách VLAN, phòng Kinh doanh không gửi được báo giá cho Kế toán in hoá đơn nữa. Sao Mai cần định tuyến giữa các VLAN. Ngân sách tháng này chỉ đủ dùng **router cũ** (phần A: router-on-a-stick). Tháng sau công ty mua **switch lớp 3** `3650-24PS` và bạn chuyển gateway sang đó (phần B) mà **không được bắt nhân viên đổi cấu hình máy**. Mỗi phần có một sự cố do chính bạn cấy vào để tập chẩn đoán.

## Sơ đồ

```text
Phần A (router-on-a-stick)                  Phần B (switch lớp 3)

 [R-SaoMai] G0/0                             [R-SaoMai] G0/1  10.255.255.2/30
      ║ trunk                                      │ cổng routed
 Gi0/2 SW-Tang1 Gi0/1 ═══ Gi0/1 SW-Tang2     G1/0/24 [DSW-Core 3650] 10.255.255.1/30
   (PC như lab c3-b3)                                ║ G1/0/1 trunk
                                              Gi0/2 SW-Tang1 Gi0/1 ═══ Gi0/1 SW-Tang2
```

| VLAN | Gateway phần A (R-SaoMai) | Gateway phần B (DSW-Core) |
|---|---|---|
| 10 KeToan | G0/0.10 · 10.10.10.1/24 | Vlan10 · 10.10.10.1/24 |
| 20 KinhDoanh | G0/0.20 · 10.10.20.1/24 | Vlan20 · 10.10.20.1/24 |
| 30 IT | G0/0.30 · 10.10.30.1/24 | Vlan30 · 10.10.30.1/24 |
| 99 QuanTri | G0/0.99 · 10.10.99.1/24 | Vlan99 · 10.10.99.1/24 |
| Đường nối B | | DSW-Core G1/0/24 `10.255.255.1/30` ↔ R-SaoMai G0/1 `10.255.255.2/30` |

Trunk mới (SW-Tang1 Gi0/2, DSW-Core G1/0/1) theo đúng chuẩn lab c3-b3: luôn trunk, native 999, allowed `10,20,30,99`, tắt DTP. PC giữ nguyên IP và gateway của lab c3-b3.

## Chuẩn bị

Mở `bai-lam/c3-b3/mang.pkt`, **Save As** thành `bai-lam/c3-b4/mang-a.pkt`. Thêm router 2911 `R-SaoMai`, nối G0/0 ↔ Gi0/2 của SW-Tang1.

## Nhiệm vụ

### Nhiệm vụ 1 (A): Trunk lên router và subinterface

1. SW-Tang1: cấu hình Gi0/2 làm trunk theo chuẩn.
2. R-SaoMai: hostname, bật cổng cha G0/0, tạo 4 subinterface theo bảng, mỗi cái có `description`. Lưu cấu hình.
3. Copy: `show ip interface brief` của router → `R-ip-int-br.txt`; `show ip route` → `R-route.txt`; `show interfaces trunk` của SW-Tang1 → `SW1-trunk-a.txt`.

<details><summary>💡 Gợi ý 1</summary>Trong subinterface, lệnh <code>encapsulation</code> phải có trước lệnh <code>ip address</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Subinterface <code>down</code>: xem trạng thái cổng cha G0/0 trong <code>show ip interface brief</code>.</details>

### Nhiệm vụ 2 (A): Kiểm tra liên VLAN

Copy **tất cả** vào `ping-a.txt`: PC-KT1 ping PC-KD3; PC-IT2 ping PC-KT2; PC-KD1 ping `10.10.99.3` (SVI của SW-Tang2); PC-KT1 `tracert 10.10.20.13`.

### Nhiệm vụ 3 (A): Sự cố phòng IT

1. Cấy lỗi: trên `interface g0/0.30` đổi thành `encapsulation dot1Q 31`. Nếu sau đó `show ip interface brief` thấy G0/0.30 mất IP, gõ lại `10.10.30.1` cho subinterface.
2. PC-IT1 ping `10.10.30.1`. Trên router: `show ip interface brief`. Copy cả hai vào `loi-encap.txt`.
3. Tìm dòng sai bằng `show running-config`, copy đoạn `interface GigabitEthernet0/0.30` vào file. Sửa lại, ping thành công, thêm vào cuối file kèm dòng `--- sau khi sửa ---`. Lưu `mang-a.pkt`.

### Nhiệm vụ 4 (B): Lắp switch lớp 3

**Save As** thành `bai-lam/c3-b4/mang-b.pkt`. Xoá dây SW-Tang1 Gi0/2 ↔ R-SaoMai G0/0. Thêm `3650-24PS` tên `DSW-Core`.

1. **Gắn nguồn**: tab *Physical*, kéo `AC-POWER-SUPPLY` vào ô nguồn. Chờ switch khởi động.
2. Nối DSW-Core G1/0/1 ↔ SW-Tang1 Gi0/2; DSW-Core G1/0/24 ↔ R-SaoMai G0/1.
3. DSW-Core: hostname, 5 VLAN cùng tên, trunk G1/0/1 theo chuẩn, bật định tuyến, 4 SVI theo bảng, G1/0/24 là cổng routed. R-SaoMai: G0/1 theo bảng.
4. Copy từ DSW-Core: `show ip interface brief` → `DSW-ip-int-br.txt`; `show ip route` → `DSW-route.txt`; `show interfaces trunk` → `DSW-trunk.txt`.

<details><summary>💡 Gợi ý</summary>IOS từ chối <code>switchport mode trunk</code> trên 3650 với thông báo về encapsulation "Auto": xem mục 4 bài c3-b3. SVI nào <code>down</code>: kiểm ba điều kiện ở mục 4 bài học.</details>

### Nhiệm vụ 5 (B): Kiểm tra lại, PC không đổi gì

Copy vào `ping-b.txt`: đúng 4 lệnh như nhiệm vụ 2, và từ DSW-Core ping `10.255.255.2`.

### Nhiệm vụ 6 (B): Quên một lệnh

1. Trên DSW-Core: `no ip routing`.
2. PC-KT1 ping `10.10.10.1`, rồi ping PC-KD3. DSW-Core: `show ip route`. Copy cả ba vào `loi-ip-routing.txt`.
3. Bật lại định tuyến, ping PC-KT1 → PC-KD3 thành công. Thêm vào cuối file kèm dòng `--- sau khi sửa ---`. Lưu `mang-b.pkt`.

### Nhiệm vụ 7: Trả lời câu hỏi

Tạo `bai-lam/c3-b4/cau-hoi.md`:

1. Phần A: gói ping PC-KT1 → PC-KD3 đi qua dây SW-Tang1 ↔ R-SaoMai mấy lần? Mỗi lần mang tag VLAN nào?
2. Nhiệm vụ 3: vì sao `G0/0.30` vẫn `up/up` mà PC-IT1 không tới gateway? Khung của PC-IT1 tới router rồi bị gì?
3. So `tracert` trong `ping-a.txt` và `ping-b.txt`: giống và khác ở đâu? Vì sao nhân viên không phải đổi cấu hình máy?
4. Nhiệm vụ 6: vì sao vẫn ping được `10.10.10.1` nhưng không sang được VLAN 20? `show ip route` khi tắt định tuyến khác gì?
5. Nêu hai nhược điểm của router-on-a-stick so với switch lớp 3.
6. Giờ máy Kinh doanh ping được `10.10.99.3` (VLAN quản trị). Rủi ro là gì? Sẽ chặn bằng công cụ gì, đặt ở thiết bị nào (Course 5)?

## 🏆 Thử thách thêm (không chấm điểm)

1. Phần A: thêm `interface g0/0.999` với `encapsulation dot1Q 999 native` (không đặt IP). `show vlans` trên router (nếu Packet Tracer hỗ trợ) hiện gì?
2. Phần B: tắt SVI `interface vlan 30` bằng `shutdown`. PC-IT1 ping gateway được không? Bật lại.

## 📤 Nộp bài

Trong `bai-lam/c3-b4/`:

| File | Nội dung |
|---|---|
| `mang-a.pkt`, `mang-b.pkt` | Hai file Packet Tracer |
| `R-ip-int-br.txt`, `R-route.txt`, `SW1-trunk-a.txt` | Phần A: router và trunk |
| `ping-a.txt` | Ping và tracert phần A |
| `loi-encap.txt` | Sự cố `dot1Q 31` và sau khi sửa |
| `DSW-ip-int-br.txt`, `DSW-route.txt`, `DSW-trunk.txt` | Phần B: switch lớp 3 |
| `ping-b.txt` | Ping và tracert phần B, ping đường nối |
| `loi-ip-routing.txt` | Khi tắt `ip routing` và sau khi bật |
| `cau-hoi.md` | Trả lời 6 câu |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | G0/0 `up/up` không IP; G0/0.10, .20, .30, .99 đúng IP `.1` của từng VLAN, `up/up` | `R-ip-int-br.txt` | 10 |
| 2 | Bảng định tuyến có 4 mạng `C` qua `GigabitEthernet0/0.10/.20/.30/.99` | `R-route.txt` | 5 |
| 3 | SW-Tang1 Gi0/2 `trunking`, native 999, allowed `10,20,30,99` | `SW1-trunk-a.txt` | 5 |
| 4 | Ba ping liên VLAN thành công; tracert 2 chặng, chặng 1 là `10.10.10.1` | `ping-a.txt` | 15 |
| 5 | Khi `dot1Q 31`: ping gateway thất bại dù G0/0.30 `up/up`, có dòng `encapsulation dot1Q 31`; sau khi sửa ping thành công | `loi-encap.txt` | 10 |
| 6 | DSW-Core: Vlan10, 20, 30, 99 `up/up` đúng IP `.1`; G1/0/24 `10.255.255.1` `up/up` | `DSW-ip-int-br.txt` | 10 |
| 7 | Bảng định tuyến DSW-Core có `C` qua `Vlan10/20/30/99` và `10.255.255.0/30` qua G1/0/24; G1/0/1 `trunking` native 999 | `DSW-route.txt`, `DSW-trunk.txt` | 10 |
| 8 | Bốn lệnh như phần A đều thành công, tracert chặng 1 vẫn `10.10.10.1`; DSW-Core ping được `10.255.255.2` | `ping-b.txt` | 15 |
| 9 | Khi tắt định tuyến: ping gateway được, ping PC-KD3 thất bại, `show ip route` khác thường (không còn các mạng `C` hoặc báo chưa có gateway); sau khi bật lại thành công | `loi-ip-routing.txt` | 10 |
| 10 | Câu 1–2: hai lần (lên tag 10, xuống tag 20); router không có subinterface nhận tag 30 nên bỏ khung. Câu 3–4: cùng 2 chặng, cùng gateway `.1`, khác thiết bị giữ gateway; thiếu `ip routing` thì 3650 không chuyển gói giữa VLAN. Câu 5–6: nút cổ chai/điểm hỏng duy nhất, chậm hơn; VLAN quản trị lộ ra cho mọi phòng, chặn bằng ACL trên gateway | `cau-hoi.md` | 10 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Nếu mất nhiều thời gian với nguồn của 3650 hay lỗi encapsulation trên trunk, ghi lại: bài kiểm tra cuối course dùng lại cả hai.
