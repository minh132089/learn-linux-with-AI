# Lab c5-b1 · Không ai phải gõ IP nữa

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** + vài lệnh trên **Kali** · Nộp bài vào `bai-lam/c5-b1/`

> **Tình huống:** Trụ sở *Sao Mai* vừa chia VLAN cho ba phòng và một dãy máy chủ. Mỗi lần có người mới, anh IT lại phải ra tận nơi gõ IP, và tuần trước hai máy bị đặt trùng IP. Sếp yêu cầu: trụ sở lấy IP từ **R-HQ**; chi nhánh 1 lấy IP từ **máy chủ trung tâm DNS-SaoMai** ở trụ sở (để sau này mọi chi nhánh dùng chung một chỗ quản lý). Hôm đầu, PC chi nhánh nhận được một địa chỉ rất lạ...

## Sơ đồ

```text
                                         R-HQ G0/1 ══ trunk ══ Gi0/1 SW-HQ (2960)
PC-CN1 ── SW-CN1 ── G0/1 [R-CN1] G0/0 ──── G0/0 [R-HQ]              ├─ Fa0/1  PC-KT1     (VLAN 10)
         172.16.1.0/24   .2  10.255.255.0/30  .1                    ├─ Fa0/2  PC-KD1     (VLAN 20)
                                                                    ├─ Fa0/3  PC-IT1     (VLAN 30)
                                                                    └─ Fa0/11 DNS-SaoMai (VLAN 50)
```

| Thiết bị | Cổng | IPv4 | Mask | Gateway / ghi chú |
|---|---|---|---|---|
| R-HQ (2911) | G0/0 | 10.255.255.1 | 255.255.255.252 | nối R-CN1 |
| R-HQ | G0/1 | (không IP) | | `no shutdown`, trunk tới SW-HQ |
| R-HQ | G0/1.10 | 10.10.10.1 | 255.255.255.0 | VLAN 10 `KE-TOAN` |
| R-HQ | G0/1.20 | 10.10.20.1 | 255.255.255.0 | VLAN 20 `KINH-DOANH` |
| R-HQ | G0/1.30 | 10.10.30.1 | 255.255.255.0 | VLAN 30 `IT` |
| R-HQ | G0/1.50 | 10.10.50.1 | 255.255.255.0 | VLAN 50 `SERVER` |
| R-CN1 (2911) | G0/0 | 10.255.255.2 | 255.255.255.252 | |
| R-CN1 | G0/1 | 172.16.1.1 | 255.255.255.0 | |
| DNS-SaoMai (Server) | | 10.10.50.11 | 255.255.255.0 | gw 10.10.50.1, DNS 10.10.50.11 (tĩnh) |
| PC-KT1, PC-KD1, PC-IT1, PC-CN1 | | DHCP | | |

Định tuyến (static, như c4-b2): R-CN1 có default về `10.255.255.1`; R-HQ có tuyến tới `172.16.1.0/24` qua `10.255.255.2`.

## Yêu cầu DHCP

| Nơi cấp | Mạng | Loại trừ | Gateway | DNS |
|---|---|---|---|---|
| R-HQ, pool `KE-TOAN` | 10.10.10.0/24 | .1 → .10 | 10.10.10.1 | 10.10.50.11 |
| R-HQ, pool `KINH-DOANH` | 10.10.20.0/24 | .1 → .10 | 10.10.20.1 | 10.10.50.11 |
| R-HQ, pool `IT` | 10.10.30.0/24 | .1 → .10 | 10.10.30.1 | 10.10.50.11 |
| DNS-SaoMai, pool `CN1` | 172.16.1.0/24 | bắt đầu từ .11, tối đa 50 máy | 172.16.1.1 | 10.10.50.11 |

## Chuẩn bị

Tạo file mới, lưu `bai-lam/c5-b1/mang.pkt`. Phần mạng nền (nhiệm vụ 1) là ôn lại c3-b4 và c4-b2.

## Nhiệm vụ

### Nhiệm vụ 1: Mạng nền

Dựng sơ đồ. Trên SW-HQ tạo 4 VLAN (tên viết không dấu như bảng), gán cổng access, Gi0/1 làm trunk. Trên R-HQ làm router-on-a-stick với 4 subinterface. Đặt IP cho R-CN1, DNS-SaoMai, và hai tuyến tĩnh. Từ R-HQ ping `10.10.50.11` và `172.16.1.1` phải thành công.

Chụp sơ đồ, lưu `so-do.png`. Gom vào `nen.txt`: `show vlan brief` và `show interfaces trunk` (SW-HQ), `show ip interface brief` (R-HQ, R-CN1), `show ip route` (R-HQ).

<details><summary>💡 Gợi ý</summary>Mỗi subinterface cần <code>encapsulation dot1Q &lt;số VLAN&gt;</code> <b>trước</b> <code>ip address</code>. Cổng cha G0/1 phải <code>no shutdown</code>.</details>

### Nhiệm vụ 2: R-HQ cấp IP cho trụ sở

Cấu hình ba pool trên R-HQ theo bảng yêu cầu. Trên PC-KT1, PC-KD1, PC-IT1 chọn **DHCP** (Desktop › IP Configuration). Chạy `ipconfig /all` trên ba PC, gom vào `pc-hq.txt`. Trên R-HQ: `show ip dhcp binding` → `binding.txt`.

<details><summary>💡 Gợi ý 1</summary>Lệnh loại trừ gõ ở global config, mỗi mạng một dòng có địa chỉ đầu và cuối.</details>
<details><summary>💡 Gợi ý 2</summary>PC báo "DHCP failed": kiểm tra cổng của PC đúng VLAN chưa (<code>show vlan brief</code>), subinterface của VLAN đó có <code>up</code> không, và pool có <code>network</code> khớp mạng của subinterface.</details>

### Nhiệm vụ 3: Máy chủ DHCP trung tâm

Trên DNS-SaoMai: **Services › DHCP**, bật **On**, tạo pool `CN1` theo bảng, bấm **Add**. Chụp màn hình thấy pool `CN1` trong danh sách, lưu `dhcp-server.png`.

### Nhiệm vụ 4: Địa chỉ lạ ở chi nhánh

Trên PC-CN1 chọn **DHCP**. Chờ, rồi chạy `ipconfig /all`. Copy vào `cn1-truoc.txt`.

### Nhiệm vụ 5: Sửa bằng relay

Cấu hình DHCP relay trên R-CN1 để DISCOVER của chi nhánh tới được DNS-SaoMai. Trên PC-CN1 chạy `ipconfig /renew`, `ipconfig /all`, rồi ping PC-KT1 (xem IP trong `pc-hq.txt`). Copy vào `cn1-sau.txt`.

<details><summary>💡 Gợi ý</summary>Lệnh đặt dưới cổng <b>phía PC-CN1</b> của R-CN1, trỏ tới IP của máy chủ DHCP.</details>

### Nhiệm vụ 6: DHCP thật trên Kali

```bash
nmcli device                                   # tìm tên card đang "connected" (thường là eth0)
nmcli -f DHCP4 device show eth0 > kali-dhcp.txt
```

Thay `eth0` bằng tên card của bạn. Chép `kali-dhcp.txt` sang `bai-lam/c5-b1/`. Nếu Kali đặt IP tĩnh, phần DHCP4 sẽ trống: ghi chú điều đó vào `cau-hoi.md`.

### Nhiệm vụ 7: Lưu và trả lời

Lưu cấu hình hai router. Copy `show running-config` của R-HQ vào `HQ-run.txt`, của R-CN1 vào `CN1-run.txt`.

Tạo `bai-lam/c5-b1/cau-hoi.md`:

1. Vì sao PC-KT1 nhận `.11` mà không phải `.1`?
2. R-HQ có ba pool. Nó biết cấp cho PC-KD1 từ pool nào, dựa vào đâu?
3. Ở nhiệm vụ 4, DISCOVER của PC-CN1 dừng ở đâu? Vì sao PC tự đặt `169.254.x.x`?
4. Có relay rồi, DNS-SaoMai biết cấp từ pool `CN1` nhờ thông tin nào trong gói? Nếu R-HQ **không** có tuyến tới `172.16.1.0/24`, PC-CN1 có nhận được IP không, vì sao?
5. Từ `kali-dhcp.txt`: máy chủ DHCP, gateway, DNS và thời hạn thuê của Kali là gì?
6. Một nhân viên kinh doanh cắm router Wi-Fi gia đình (bật DHCP sẵn) vào một cổng của SW-HQ. Các PC xin IP sau đó có thể gặp chuyện gì? Tính năng nào ở c3-b6 chặn được, cấu hình cổng nào là trusted?

## 🏆 Thử thách thêm (không chấm điểm)

1. Thêm `domain-name saomai.local` vào pool `KE-TOAN`, renew PC-KT1 và xem `ipconfig /all`. (Packet Tracer báo `Invalid input` thì bỏ qua.)
2. Chuyển Simulation, filter **DHCP**, renew PC-CN1 và theo dõi gói đi qua R-CN1: trước và sau relay, IP nguồn/đích đổi thế nào?
3. Gõ `show ip dhcp pool` trên R-HQ: mỗi pool đã cấp bao nhiêu địa chỉ?

## 📤 Nộp bài

Trong `bai-lam/c5-b1/`:

| File | Nội dung |
|---|---|
| `mang.pkt`, `so-do.png` | File Packet Tracer và ảnh sơ đồ |
| `nen.txt` | VLAN, trunk, cổng router, bảng định tuyến R-HQ |
| `pc-hq.txt`, `binding.txt` | `ipconfig /all` ba PC trụ sở, `show ip dhcp binding` |
| `dhcp-server.png` | Pool `CN1` trên DNS-SaoMai |
| `cn1-truoc.txt`, `cn1-sau.txt` | PC-CN1 trước và sau khi có relay |
| `kali-dhcp.txt` | Thông tin DHCP trên Kali |
| `HQ-run.txt`, `CN1-run.txt` | Cấu hình hai router |
| `cau-hoi.md` | Trả lời 6 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Mạng nền đúng: 4 VLAN đúng tên và cổng, Gi0/1 trunk, 4 subinterface đúng IP `up/up`, R-CN1 đúng IP, R-HQ có tuyến tới 172.16.1.0/24 | `nen.txt`, `so-do.png` | 10 |
| 2 | R-HQ có 3 dòng `ip dhcp excluded-address` (.1–.10) và 3 pool với `network`, `default-router`, `dns-server 10.10.50.11` đúng | `HQ-run.txt` | 15 |
| 3 | Ba PC nhận IP đúng mạng của VLAN mình (từ .11 trở lên), đúng gateway, DNS 10.10.50.11 | `pc-hq.txt` | 15 |
| 4 | `show ip dhcp binding` có 3 dòng, MAC khớp `pc-hq.txt` | `binding.txt` | 10 |
| 5 | Pool `CN1` trên DNS-SaoMai đúng gateway, DNS, IP bắt đầu, mask; dịch vụ On | `dhcp-server.png` | 10 |
| 6 | Trước relay, PC-CN1 có địa chỉ `169.254.x.x` | `cn1-truoc.txt` | 10 |
| 7 | R-CN1 G0/1 có `ip helper-address 10.10.50.11`; PC-CN1 nhận 172.16.1.11 trở lên, gw 172.16.1.1, DNS 10.10.50.11; ping PC-KT1 thành công | `CN1-run.txt`, `cn1-sau.txt` | 15 |
| 8 | Có output thật trên Kali (hoặc ghi chú rõ Kali dùng IP tĩnh) | `kali-dhcp.txt` | 5 |
| 9 | Câu 1–6: .1–.10 bị loại trừ; chọn pool theo mạng của cổng nhận; broadcast bị router chặn nên không ai trả lời → APIPA; nhờ giaddr (IP cổng relay 172.16.1.1), thiếu tuyến về thì OFFER không về được → vẫn APIPA; câu 5 khớp file; rogue DHCP cấp gateway/DNS sai hoặc IP sai mạng, chặn bằng DHCP snooping, trusted là cổng nối R-HQ | `cau-hoi.md` | 10 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Giữ `mang.pkt`: mọi lab còn lại của Course 5 đều xây tiếp trên nó.
