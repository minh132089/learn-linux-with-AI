# Lab c3-b6 · Khoá cổng phòng Kế toán

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** · Nộp bài vào `bai-lam/c3-b6/`

> **Tình huống:** Kiểm toán nội bộ của Sao Mai phát hiện hai chuyện ở phòng Kế toán: một "nhân viên thời vụ" đã rút dây máy kế toán để cắm laptop riêng, và ở phòng họp bên cạnh có ai đó cắm một máy chủ DHCP "để tiện cho khách", khiến vài máy nhận nhầm gateway lạ. Bạn được giao khoá switch của phòng Kế toán và chứng minh hai chuyện đó không thể lặp lại.

## Sơ đồ

```text
                         SW-KeToan (2960)
   Fa0/1      Fa0/2      Fa0/3        Fa0/5 (phòng họp)      Fa0/24
     │          │          │             │                      │
  PC-KT1     PC-KT2     PC-KT3      Server-La (nhiệm vụ 6)   DHCP-SaoMai
  (DHCP)     (DHCP)     (DHCP)      máy chủ DHCP giả          máy chủ thật
```

| Thiết bị | Cổng | IPv4 | Ghi chú |
|---|---|---|---|
| DHCP-SaoMai (Server) | Fa0/24 | 10.10.10.5/24, gateway 10.10.10.1 | DHCP: gateway `10.10.10.1`, DNS `10.10.10.5`, bắt đầu `10.10.10.100`, mask `255.255.255.0`, 50 máy |
| PC-KT1, PC-KT2, PC-KT3 | Fa0/1, Fa0/2, Fa0/3 | DHCP | |
| Server-La (Server) | Fa0/5 | 10.10.10.66/24 | DHCP giả: gateway `10.10.10.66`, DNS `10.10.10.66`, bắt đầu `10.10.10.200` |
| Laptop-La (Laptop) | thay vào Fa0/1, Fa0/2 | 10.10.10.77/24 (tĩnh) | Thiết bị lạ ở nhiệm vụ 4, 5 |

| Yêu cầu trên SW-KeToan | Giá trị |
|---|---|
| VLAN | 10 `KeToan` (Fa0/1–5, Fa0/24), 999 `BLACKHOLE` |
| Cổng không dùng | Fa0/6–23, Gi0/1–2: access, VLAN 999, tắt |
| Port-security Fa0/1–3 | tối đa 1 MAC, sticky; Fa0/1 và Fa0/3 vi phạm thì **tắt cổng**, Fa0/2 vi phạm thì **chặn và ghi log** (không tắt) |
| DHCP snooping | VLAN 10; chỉ tin cổng của máy chủ DHCP thật; giới hạn 10 gói/giây trên Fa0/1–5 |

## Chuẩn bị

Tạo file mới, lưu `bai-lam/c3-b6/mang.pkt`. **Chưa** thêm Server-La và Laptop-La.

## Nhiệm vụ

### Nhiệm vụ 1: Dựng mạng và khoá cổng trống

1. Dựng sơ đồ (trừ hai thiết bị lạ). Trên SW-KeToan: hostname, `enable secret`, VLAN theo bảng, cổng dùng ở chế độ access, cổng không dùng vào VLAN 999 và tắt.
2. DHCP-SaoMai: đặt IP tĩnh; Services → DHCP: bật, điền pool theo bảng, **Save**.
3. Ba PC chọn DHCP. Trên PC-KT1 chạy `ipconfig`, copy vào `dhcp-hop-le.txt`.
4. Trên switch: `show interfaces status` → `SW-int-status.txt`.

### Nhiệm vụ 2: Bật port-security

Cấu hình Fa0/1–3 theo bảng yêu cầu. Từ cả ba PC ping `10.10.10.5` để switch học MAC. Copy `show port-security` và `show port-security address` vào `ps-truoc.txt`.

<details><summary>💡 Gợi ý 1</summary>Có một dòng <code>switchport port-security</code> không kèm tham số. Thiếu nó là chưa bật gì cả.</details>
<details><summary>💡 Gợi ý 2</summary>Bảng địa chỉ trống: switch chỉ học MAC khi PC gửi khung. Ping lại từ từng PC.</details>

### Nhiệm vụ 3: Laptop lạ ở cổng PC-KT1

1. Thêm **Laptop-La**, đặt IP tĩnh theo bảng. Xoá dây PC-KT1, cắm Laptop-La vào **Fa0/1**. Từ Laptop-La ping `10.10.10.5`.
2. Copy vào `ps-vi-pham.txt`: các thông báo trên CLI của switch, `show port-security interface fa0/1`, `show interfaces status`.
3. **Khôi phục**: rút Laptop-La, cắm lại PC-KT1, bật lại cổng. Ping từ PC-KT1 thành công. Thêm `show port-security interface fa0/1` vào cuối file, kèm dòng `--- sau khi khôi phục ---`.

<details><summary>💡 Gợi ý</summary>Cổng <code>err-disabled</code> không tự lên. Lệnh nằm trong <code>interface fa0/1</code>, hai bước: tắt rồi bật.</details>

### Nhiệm vụ 4: Cùng laptop, cổng chế độ khác

1. Xoá dây PC-KT2, cắm Laptop-La vào **Fa0/2**. Từ Laptop-La ping `10.10.10.5` vài lần.
2. Copy `show port-security interface fa0/2` và `show interfaces status` vào `ps-restrict.txt`.
3. Trả PC-KT2 về Fa0/2, ping `10.10.10.5` từ PC-KT2. Xoá Laptop-La khỏi sơ đồ.

### Nhiệm vụ 5: Máy chủ DHCP giả, khi chưa có snooping

1. Thêm **Server-La** vào Fa0/5, đặt IP tĩnh, bật DHCP theo bảng (nhớ **Save** pool).
2. Để chắc PC thấy máy chủ giả: tạm **tắt** dịch vụ DHCP của DHCP-SaoMai.
3. PC-KT3: chọn Static rồi DHCP lại (hoặc `ipconfig /release` rồi `ipconfig /renew`). Chạy `ipconfig`, copy vào `rogue-truoc.txt`.

### Nhiệm vụ 6: Bật DHCP snooping

1. Cấu hình DHCP snooping theo bảng yêu cầu. Lưu cấu hình. Copy `show ip dhcp snooping` vào `snooping.txt`.
2. Bật lại DHCP của DHCP-SaoMai. PC-KT3 xin lại IP, `ipconfig` → copy vào `rogue-sau.txt`.
3. **Tắt** DHCP của DHCP-SaoMai lần nữa (chỉ còn máy chủ giả). PC-KT3 xin lại IP, `ipconfig` → thêm vào `rogue-sau.txt`, kèm dòng `--- chi con may chu gia ---`.
4. Bật lại DHCP-SaoMai, PC-KT3 xin lại IP cho đúng.

<details><summary>💡 Gợi ý</summary>PC hợp lệ cũng không nhận được IP sau khi bật snooping: kiểm tra cổng nào đang được tin, và đọc ghi chú về option 82 ở mục 5 bài học.</details>

### Nhiệm vụ 7: Nộp cấu hình

Copy `show running-config` của SW-KeToan vào `SW-run.txt`.

### Nhiệm vụ 8: Trả lời câu hỏi

Tạo `bai-lam/c3-b6/cau-hoi.md`:

1. Trong `ps-vi-pham.txt`: MAC nào gây vi phạm? Thông tin này giúp gì khi điều tra "ai đã cắm laptop"?
2. So `ps-vi-pham.txt` với `ps-restrict.txt`: hai chế độ khác nhau thế nào về trạng thái cổng và bộ đếm? Với phòng Kế toán bạn chọn chế độ nào, vì sao? Vì sao không nên dùng `protect`?
3. `rogue-truoc.txt`: PC-KT3 nhận gateway và DNS nào? Kẻ dựng máy chủ giả làm được gì với hai thông tin đó?
4. `rogue-sau.txt`: vì sao khi chỉ còn máy chủ giả, PC-KT3 không nhận được IP? Gói nào bị chặn, ở cổng nào?
5. Nếu máy chủ DHCP thật nằm ở switch khác, nối về SW-KeToan qua trunk Gi0/1, cổng nào phải `trust`?
6. Vì sao dùng `sticky` phải kèm lưu cấu hình? Kẻ xấu đổi MAC laptop thành MAC của PC-KT1 thì port-security có chặn được không?

## 🏆 Thử thách thêm (không chấm điểm)

1. Bật DAI: `ip arp inspection vlan 10`, `ip arp inspection trust` trên Fa0/24. Ping từ các PC còn chạy không? DHCP-SaoMai (IP tĩnh) có bị ảnh hưởng không? Nếu Packet Tracer báo `Invalid input`, bỏ qua.
2. `show ip dhcp snooping binding`: có những dòng nào?

## 📤 Nộp bài

Trong `bai-lam/c3-b6/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer (cấu hình cuối) |
| `dhcp-hop-le.txt`, `SW-int-status.txt` | PC-KT1 nhận IP hợp lệ; trạng thái cổng |
| `ps-truoc.txt` | Port-security trước khi có thiết bị lạ |
| `ps-vi-pham.txt` | Vi phạm ở Fa0/1 và sau khi khôi phục |
| `ps-restrict.txt` | Vi phạm ở Fa0/2 (restrict) |
| `rogue-truoc.txt` | PC-KT3 nhận IP từ máy chủ giả |
| `snooping.txt`, `rogue-sau.txt` | DHCP snooping và kết quả sau khi bật |
| `SW-run.txt` | `show running-config` |
| `cau-hoi.md` | Trả lời 6 câu |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Fa0/6–23, Gi0/1–2 ở VLAN 999 và tắt (`disabled`); PC-KT1 nhận IP `10.10.10.1xx` với gateway `10.10.10.1` | `SW-int-status.txt`, `SW-run.txt`, `dhcp-hop-le.txt` | 10 |
| 2 | Fa0/1–3 có `switchport mode access`, `switchport port-security`, `maximum 1`, `mac-address sticky` kèm MAC đã học; Fa0/2 `violation restrict` | `SW-run.txt` | 15 |
| 3 | Ba cổng bật port-security, có 3 MAC sticky đã học | `ps-truoc.txt` | 5 |
| 4 | Có thông báo vi phạm; Fa0/1 `Secure-shutdown`, `err-disabled`, `Last Source Address` là MAC Laptop-La; sau khôi phục `Secure-up` | `ps-vi-pham.txt` | 15 |
| 5 | Fa0/2 vẫn chạy (không err-disabled), `Security Violation Count` lớn hơn 0 | `ps-restrict.txt` | 10 |
| 6 | PC-KT3 nhận IP `10.10.10.2xx` với gateway `10.10.10.66` | `rogue-truoc.txt` | 10 |
| 7 | Snooping bật, VLAN 10, Fa0/24 trusted, cổng Fa0/1–5 giới hạn 10 | `snooping.txt` | 10 |
| 8 | Có máy chủ thật: PC-KT3 nhận gateway `10.10.10.1`; chỉ còn máy chủ giả: không nhận được IP (APIPA hoặc báo DHCP thất bại) | `rogue-sau.txt` | 15 |
| 9 | Câu 1–3: nêu MAC khớp output, dùng để lần ra thiết bị; restrict giữ cổng chạy và đếm vi phạm, shutdown tắt cổng, protect im lặng không có dấu vết; gateway/DNS giả cho kẻ xấu đứng giữa, chuyển hướng tên miền. Câu 4–6: Offer từ cổng untrusted Fa0/5 bị bỏ; trust Gi0/1 (trunk về phía máy chủ thật); sticky chỉ nằm trong running-config, MAC giả mạo khớp sticky thì không chặn được (cần 802.1X) | `cau-hoi.md` | 10 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Xong bài này là xong 6 bài của Course 3: tiếp theo là [bài kiểm tra tổng hợp](../kiem-tra-tong-hop/bai-hoc.md).
