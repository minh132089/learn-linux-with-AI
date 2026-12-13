# Lab c7-b4 · Sáu lỗi trong một buổi sáng

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** · Nộp bài vào `bai-lam/c7-b4/`

> **Tình huống:** Cuối tuần, một nhân viên IT thời vụ của *Sao Mai* dựng lại mạng tầng 3 và phòng máy chủ theo bản thiết kế, rồi nghỉ việc. Sáng thứ Hai: phòng Kế toán không vào được web nội bộ, máy phòng Kinh doanh nhận IP lạ, rồi không nhận được IP. Bạn có **cấu hình chuẩn** (bảng dưới) và **đúng cấu hình người đó đã gõ**. Nhiệm vụ: gõ lại y hệt, rồi tìm và sửa **6 lỗi** theo phương pháp, ghi nhật ký đầy đủ.

## Sơ đồ

```text
PC-KT (VLAN 10) Fa0/1 ─┐                                                         ┌─ Fa0/1 Srv-SaoMai
PC-KD (VLAN 20) Fa0/6 ─┴─ SW-HQ Gi0/1 ── G0/0 [R-HQ] G0/1 ── G0/1 [R-DC] G0/0 ── Gi0/1 SW-DC
                              (trunk)   .10 .20 subif  10.255.255.1/30  .2   10.10.30.1/24
```

| Thiết bị | Mẫu | Cổng | IPv4 | Mask | Gateway |
|---|---|---|---|---|---|
| R-HQ | 2911 | G0/0.10 / G0/0.20 | 10.10.10.1 / 10.10.20.1 | 255.255.255.0 | |
| R-HQ | | G0/1 | 10.255.255.1 | 255.255.255.252 | |
| R-DC | 2911 | G0/1 / G0/0 | 10.255.255.2 / 10.10.30.1 | /30, /24 | |
| SW-HQ, SW-DC | 2960-24TT | như sơ đồ | | | |
| PC-KT, PC-KD | PC | Fa0 | DHCP | | |
| Srv-SaoMai | Server | Fa0 | 10.10.30.10 | 255.255.255.0 | 10.10.30.1 (DNS 10.10.30.10) |

**Cấu hình chuẩn (ý đồ thiết kế):**

| Mục | Đúng ra phải là |
|---|---|
| VLAN 10 `KETOAN` | SW-HQ Fa0/1–5, mạng 10.10.10.0/24, gateway 10.10.10.1, DHCP từ R-HQ |
| VLAN 20 `KINHDOANH` | SW-HQ Fa0/6–10, mạng 10.10.20.0/24, gateway 10.10.20.1, DHCP từ R-HQ |
| Trunk SW-HQ Gi0/1 ↔ R-HQ G0/0 | Mang VLAN 10 và 20 |
| R-HQ ↔ R-DC | 10.255.255.0/30, OSPF area 0 quảng bá cả ba mạng LAN |
| SW-DC | Fa0/1 nối Srv-SaoMai; **tắt các cổng không dùng** Fa0/2–24 |
| DNS trên Srv-SaoMai | `web.saomai.local` → 10.10.30.10; dịch vụ HTTP bật |

## Chuẩn bị

Tạo file mới, lưu `bai-lam/c7-b4/mang.pkt`. Nối dây **đúng cổng** như sơ đồ. Vào CLI từng thiết bị, gõ `enable`, `configure terminal` rồi dán **nguyên văn** khối cấu hình (đừng sửa gì lúc này, kể cả khi thấy lạ). Báo lỗi ở dòng nào thì gõ `exit` rồi dán tiếp từ dòng đó.

```text
! ===== R-HQ =====
hostname R-HQ
no ip domain-lookup
ip dhcp excluded-address 10.10.10.1 10.10.10.20
ip dhcp excluded-address 10.10.20.1 10.10.20.20
ip dhcp pool KETOAN
 network 10.10.10.0 255.255.255.0
 default-router 10.10.10.254
 dns-server 10.10.30.10
ip dhcp pool KINHDOANH
 network 10.10.20.0 255.255.255.0
 default-router 10.10.20.1
 dns-server 10.10.30.10
interface GigabitEthernet0/0
 no shutdown
interface GigabitEthernet0/0.10
 encapsulation dot1Q 10
 ip address 10.10.10.1 255.255.255.0
interface GigabitEthernet0/0.20
 encapsulation dot1Q 20
 ip address 10.10.20.1 255.255.255.0
interface GigabitEthernet0/1
 ip address 10.255.255.1 255.255.255.252
 no shutdown
router ospf 1
 router-id 1.1.1.1
 network 10.10.10.0 0.0.0.255 area 0
 network 10.10.20.0 0.0.0.255 area 0
 network 10.255.255.0 0.0.0.3 area 0
 passive-interface GigabitEthernet0/0.10
 passive-interface GigabitEthernet0/0.20
! ===== R-DC =====
hostname R-DC
no ip domain-lookup
interface GigabitEthernet0/0
 ip address 10.10.30.1 255.255.255.0
 no shutdown
interface GigabitEthernet0/1
 ip address 10.255.255.2 255.255.255.252
 no shutdown
router ospf 1
 router-id 2.2.2.2
 network 10.10.3.0 0.0.0.255 area 0
 network 10.255.255.0 0.0.0.3 area 0
 passive-interface GigabitEthernet0/0
! ===== SW-HQ =====
hostname SW-HQ
vlan 10
 name KETOAN
vlan 20
 name KINHDOANH
interface range FastEthernet0/1 - 6
 switchport mode access
 switchport access vlan 10
interface range FastEthernet0/7 - 10
 switchport mode access
 switchport access vlan 20
interface GigabitEthernet0/1
 switchport mode trunk
 switchport trunk allowed vlan 10
! ===== SW-DC =====
hostname SW-DC
interface range FastEthernet0/1 - 24
 shutdown
interface FastEthernet0/1
 description Srv-SaoMai
 switchport mode access
```

**Srv-SaoMai** (giao diện đồ hoạ): IP như bảng; Services › HTTP: On; Services › DNS: On, thêm bản ghi A `web.saomai.local` → `10.10.30.100`. PC-KT, PC-KD: IP Configuration chọn **DHCP**.

## Nhiệm vụ

### Nhiệm vụ 1: Ghi triệu chứng trước khi sửa

Chưa sửa gì. Trên **PC-KT** và **PC-KD**, chạy `ipconfig /all`, `ping 10.10.30.10`, `nslookup web.saomai.local`. Lưu tất cả vào `trieu-chung.txt`, mỗi PC một phần có tiêu đề. Chụp sơ đồ, lưu `so-do.png`.

### Nhiệm vụ 2: "Kế toán không vào được máy chủ"

Từ PC-KT, chọn phương pháp, kiểm tra bằng lệnh, sửa **một thứ mỗi lần**, kiểm lại, cho tới khi `ping 10.10.30.10` thành công. Mỗi lỗi tìm được ghi **ngay** một dòng vào `nhat-ky.md`, theo bảng ở mục 8 bài học: **Thời gian · Triệu chứng · Kiểm tra (lệnh + kết quả chính) · Nguyên nhân (tầng) · Sửa (lệnh) · Kiểm lại · Phương pháp đã dùng**.

<details><summary>💡 Gợi ý 1</summary>Chia đôi: <code>ipconfig</code> trước (gateway là gì?), rồi ping gateway, rồi <code>tracert 10.10.30.10</code>. So từng mục với bảng "Cấu hình chuẩn".</details>
<details><summary>💡 Gợi ý 2</summary>Sáu lỗi gồm: 1 ở tầng 1 (cổng), 2 ở tầng 2, 1 ở cấp phát IP, 1 ở định tuyến, 1 ở dịch vụ tên. Có lỗi chỉ lộ ra sau khi sửa lỗi khác.</details>

### Nhiệm vụ 3: "Kinh doanh nhận IP lạ"

Từ PC-KD, tìm vì sao máy nhận IP dải của Kế toán, sửa, rồi xử lý tiếp cho tới khi PC-KD có IP 10.10.20.x và ping được 10.10.30.10. Ghi tiếp vào `nhat-ky.md`.

<details><summary>💡 Gợi ý</summary>PC-KD cắm ở Fa0/6: so với bảng "Cấu hình chuẩn". Sửa xong nhớ <code>ipconfig /renew</code>; nếu lúc đó máy nhận <code>169.254.x.x</code> thì DHCP không tới được router: lần theo đường từ cổng access tới trunk.</details>

### Nhiệm vụ 4: "Gõ tên thì không vào được web"

Hai PC đã ping được 10.10.30.10 mà trình duyệt `http://web.saomai.local` vẫn không mở. Tìm, sửa, ghi nhật ký. Mở được trên PC-KD thì chụp `web.png`.

### Nhiệm vụ 5: Kiểm tra cuối

| File | Lệnh |
|---|---|
| `SW-DC-status.txt` | SW-DC: `show interfaces status` |
| `SW-HQ-vlan.txt`, `SW-HQ-trunk.txt` | SW-HQ: `show vlan brief`; `show interfaces trunk` |
| `R-HQ-run.txt` | R-HQ: `show running-config` |
| `R-HQ-route.txt` | R-HQ: `show ip route` và `show ip ospf neighbor` |
| `pc-kt.txt`, `pc-kd.txt` | Mỗi PC: `ipconfig /all`, `ping 10.10.30.10`, `nslookup web.saomai.local` |

### Nhiệm vụ 6: Trả lời câu hỏi

Tạo `bai-lam/c7-b4/cau-hoi.md`:

1. Với PC-KT, bạn đi theo phương pháp nào? Viết lại chuỗi lệnh bạn đã chạy và mỗi lệnh loại trừ được điều gì.
2. Lỗi nào bị lỗi khác **che** (chỉ lộ ra sau khi sửa lỗi trước)? Nêu ít nhất một cặp, giải thích vì sao.
3. Lỗi ở SW-DC sinh ra từ một việc làm **bảo mật** (tắt cổng không dùng). Rút ra bài học gì cho quy trình thay đổi cấu hình?
4. Nếu `show interfaces fa0/1` trên SW-DC không báo `administratively down` mà báo `up`, kèm hàng trăm CRC và late collision, bạn nghĩ tới lỗi gì và kiểm tra gì?
5. Phương pháp "so với cấu hình chuẩn" giúp bạn tìm nhanh lỗi nào nhất? Vì sao doanh nghiệp nên lưu cấu hình chuẩn (và tự động so sánh, c7-b3)?

## 🏆 Thử thách thêm (không chấm điểm)

1. Nhờ một người bạn (hoặc tự làm sau vài ngày) cấy thêm 3 lỗi mới vào `mang.pkt` mà không nói cho bạn, rồi tìm lại. Trên R-HQ thử `ping 10.10.30.10 source g0/0.10` và `traceroute 10.10.30.10`. Khác gì so với ping không chọn nguồn?

## 📤 Nộp bài

Trong `bai-lam/c7-b4/`:

| File | Nội dung |
|---|---|
| `mang.pkt`, `so-do.png` | File Packet Tracer (đã sửa) và ảnh sơ đồ |
| `trieu-chung.txt` | Triệu chứng ban đầu ở hai PC |
| `nhat-ky.md` | Nhật ký 6 lỗi |
| `SW-DC-status.txt`, `SW-HQ-vlan.txt`, `SW-HQ-trunk.txt` | Tầng 1–2 sau khi sửa |
| `R-HQ-run.txt`, `R-HQ-route.txt` | Router sau khi sửa |
| `pc-kt.txt`, `pc-kd.txt`, `web.png` | Kiểm tra từ phía người dùng |
| `cau-hoi.md` | Trả lời 5 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Triệu chứng ban đầu: PC-KT có IP 10.10.10.x với gateway 10.10.10.254, không ping được máy chủ; PC-KD nhận IP dải 10.10.10.x (sai dải) | `trieu-chung.txt` | 5 |
| 2 | Nhật ký đủ 6 lỗi, mỗi dòng có triệu chứng, lệnh kiểm tra, nguyên nhân kèm tầng, lệnh sửa, kiểm lại, phương pháp | `nhat-ky.md` | 15 |
| 3 | Lỗi tầng 1: Fa0/1 của SW-DC (nối máy chủ) bị tắt do `interface range` gồm cả Fa0/1; nay `connected` | `SW-DC-status.txt`, `nhat-ky.md` | 10 |
| 4 | Lỗi tầng 2: Fa0/6 nằm trong VLAN 10; nay Fa0/6 thuộc VLAN 20 | `SW-HQ-vlan.txt` | 10 |
| 5 | Lỗi tầng 2: trunk chỉ cho VLAN 10; nay allowed và active có 10, 20 | `SW-HQ-trunk.txt` | 10 |
| 6 | Lỗi DHCP: pool `KETOAN` có `default-router 10.10.10.254`; nay là `10.10.10.1`, PC-KT nhận gateway đúng | `R-HQ-run.txt`, `pc-kt.txt` | 10 |
| 7 | Lỗi định tuyến: R-DC quảng bá `10.10.3.0` thay vì `10.10.30.0`; nay R-HQ có `O 10.10.30.0/24 ... via 10.255.255.2`, láng giềng OSPF FULL | `R-HQ-route.txt` | 10 |
| 8 | Lỗi DNS: bản ghi trỏ `10.10.30.100`; nay `nslookup` trả `10.10.30.10`, trình duyệt PC-KD mở được trang bằng tên | `pc-kt.txt`, `pc-kd.txt`, `web.png` | 10 |
| 9 | Cuối cùng PC-KD có IP 10.10.20.x gateway 10.10.20.1; cả hai PC ping được 10.10.30.10 | `pc-kt.txt`, `pc-kd.txt` | 5 |
| 10 | Câu 1–5: chuỗi lệnh hợp lý theo phương pháp đã nêu; nêu đúng cặp lỗi che nhau (ví dụ Fa0/6 sai VLAN che lỗi trunk; gateway sai che lỗi OSPF; OSPF che lỗi cổng máy chủ); bài học: kiểm tra trước/sau thay đổi, có kế hoạch hoàn tác; CRC/late collision là cáp hoặc duplex không khớp, xem `show interfaces` hai đầu; so chuẩn tìm nhanh lỗi cấu hình gõ nhầm | `cau-hoi.md` | 15 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Ghi rõ lỗi nào bạn mất nhiều thời gian nhất: đó là loại lỗi nên ôn trước khi làm dự án cuối.
