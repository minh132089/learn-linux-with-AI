# Lab c3-kt · Dựng tầng 3 cho Sao Mai

> 📖 Ôn tập: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** · Nộp bài vào `bai-lam/c3-kt/`

> **Tình huống:** Sao Mai thuê thêm tầng 3 cho ba bộ phận mới: Marketing, Nhân sự và khu tiếp Khách. Bạn nhận một switch lớp 3 làm lõi và hai switch truy cập, phải giao tầng này trong một buổi: đủ VLAN, trunk an toàn, định tuyến giữa VLAN, quản trị bằng SSH, root STP đúng chỗ, cổng người dùng được khoá. Cuối buổi, nhà thầu gửi cấu hình switch thứ ba (ASW-T3C) họ định lắp và nhờ bạn soát trước.

## Luật chơi

- Làm **sau khi** đã xong cả 6 bài của Course 3. Thời gian gợi ý: **90–120 phút**.
- Lần đầu làm: **không** mở lại bài học hay lab cũ. Chỉ dùng `?` trong CLI.
- Đạt từ **80/100** là qua course.
- Mỗi nhiệm vụ có tối đa **một** gợi ý. Mở gợi ý thì tự hạ điểm "tự tin" khi báo Antigravity.

## Sơ đồ

```text
                        DSW-T3 (3650-24PS)
                G1/0/1 ║                 ║ G1/0/2
                 Gi0/1 ║                 ║ Gi0/1
                  ASW-T3A Gi0/2 ═══ Gi0/2 ASW-T3B
                  (2960)                  (2960)
       Fa0/1 PC-MKT1 (40)               Fa0/1  PC-MKT2 (40)
       Fa0/6 PC-NS1  (50)               Fa0/11 Laptop-Khach (60)
       Fa0/24 PC-Admin (99)
```

| VLAN | Tên | Mạng | Gateway (SVI trên DSW-T3) | Cổng trên ASW |
|---|---|---|---|---|
| 40 | `Marketing` | 10.10.40.0/24 | 10.10.40.1 | Fa0/1–5 |
| 50 | `NhanSu` | 10.10.50.0/24 | 10.10.50.1 | Fa0/6–10 |
| 60 | `Khach` | 10.10.60.0/24 | 10.10.60.1 | Fa0/11–15 |
| 99 | `QuanTri` | 10.10.99.0/24 | 10.10.99.1 | Fa0/24 |
| 999 | `BLACKHOLE` | không dùng | | Fa0/16–23 (tắt) |

| Thiết bị | IPv4 |
|---|---|
| ASW-T3A / ASW-T3B (SVI Vlan99) | 10.10.99.12 / 10.10.99.13, gateway 10.10.99.1 |
| PC-MKT1 / PC-MKT2 | 10.10.40.11 / 10.10.40.12 |
| PC-NS1 | 10.10.50.11 |
| Laptop-Khach | 10.10.60.11 |
| PC-Admin | 10.10.99.10 |

Mọi PC: mask `/24`, gateway là `.1` của VLAN mình.

## Yêu cầu

| Mục | Yêu cầu |
|---|---|
| Cả 3 switch | hostname, `enable secret SaoMai@Enable1`, 5 VLAN có tên |
| Mọi trunk (3 dây, 6 đầu) | luôn trunk, tắt DTP, native 999, allowed `40,50,60,99` |
| DSW-T3 | bật định tuyến, 4 SVI gateway |
| SSH cả 3 switch | domain `saomai.local`, user `admin` / `SaoMai@Admin1` (băm), khoá 1024, SSH v2, VTY 0–15 chỉ SSH, tài khoản cục bộ, tự thoát 5 phút |
| STP | Rapid PVST+ cả 3; DSW-T3 root primary, ASW-T3A root secondary cho VLAN 40, 50, 60, 99 |
| Cổng PC trên ASW | chế độ access, PortFast, BPDU Guard |
| Port-security | ASW-T3A Fa0/1: 1 MAC, sticky, vi phạm thì chặn và ghi log (không tắt cổng). ASW-T3B Fa0/11: 1 MAC, sticky, vi phạm thì tắt cổng |

## Chuẩn bị

Tạo file mới, lưu `bai-lam/c3-kt/mang.pkt`. Nhớ gắn `AC-POWER-SUPPLY` cho DSW-T3.

## Nhiệm vụ

### Nhiệm vụ 1 · Dựng tầng và VLAN · [c3-b2 + c3-b6]

Dựng sơ đồ, đặt IP cho PC. Trên cả 3 switch: hostname, `enable secret`, VLAN. Trên hai ASW: cổng access theo bảng, Fa0/16–23 vào VLAN 999 và tắt. Copy `show vlan brief` của từng switch vào `DSW-vlan.txt`, `A-vlan.txt`, `B-vlan.txt`.

### Nhiệm vụ 2 · Trunk an toàn · [c3-b3]

Cấu hình 6 đầu trunk theo yêu cầu. Copy `show interfaces trunk` của từng switch vào `DSW-trunk.txt`, `A-trunk.txt`, `B-trunk.txt`.

<details><summary>💡 Gợi ý</summary>3650 từ chối <code>switchport mode trunk</code>: nó cần chọn kiểu đóng gói trước.</details>

### Nhiệm vụ 3 · Gateway trên switch lớp 3 · [c3-b4]

Trên DSW-T3: bật định tuyến, 4 SVI. Trên hai ASW: SVI 99 và default gateway. Copy từ DSW-T3: `show ip interface brief` → `DSW-ip-int-br.txt`, `show ip route` → `DSW-route.txt`.

### Nhiệm vụ 4 · Kiểm tra liên VLAN · [c3-b3 + c3-b4]

Copy vào `ping.txt`: PC-MKT1 → PC-MKT2; PC-MKT1 → PC-NS1; PC-MKT2 → Laptop-Khach; PC-MKT2 `tracert 10.10.50.11`.

### Nhiệm vụ 5 · Quản trị bằng SSH · [c3-b1 + c3-b4]

1. Bật SSH trên cả 3 switch theo yêu cầu. Copy `show ip ssh` của cả 3 vào `ssh-show.txt`.
2. Từ **PC-MKT1** (VLAN 40, khác mạng quản trị): `ssh -l admin 10.10.99.13`, đăng nhập, `exit`. Rồi `telnet 10.10.99.13`. Copy cả hai vào `ssh.txt`.

<details><summary>💡 Gợi ý</summary>PC-MKT1 SSH tới ASW-T3B phải đi qua DSW-T3. Gói trả lời của ASW-T3B cần biết gửi về đâu.</details>

### Nhiệm vụ 6 · Root STP đúng chỗ · [c3-b5]

Cấu hình STP theo yêu cầu. Copy `show spanning-tree vlan 40` của cả 3 switch vào `stp.txt`, ghi tên switch phía trên mỗi đoạn.

### Nhiệm vụ 7 · Khoá cổng người dùng · [c3-b5 + c3-b6]

1. Trên hai ASW: PortFast, BPDU Guard cho cổng PC; port-security theo yêu cầu. Từ mọi PC ping gateway của mình để switch học MAC.
2. **Thử vi phạm:** thêm `Laptop-La` (IP `10.10.60.99/24`), thay Laptop-Khach ở Fa0/11 của ASW-T3B, ping `10.10.60.1`. Copy thông báo trên CLI và `show port-security interface fa0/11` vào `ps.txt`.
3. Khôi phục: cắm lại Laptop-Khach, bật lại cổng, ping thành công. Thêm `show port-security interface fa0/11` vào cuối `ps.txt`, kèm dòng `--- sau khi khôi phục ---`.

### Nhiệm vụ 8 · Lưu và nộp cấu hình

Lưu cấu hình cả 3 switch. Copy `show running-config` vào `DSW-run.txt`, `A-run.txt`, `B-run.txt`.

### Nhiệm vụ 9 · Soát cấu hình của nhà thầu · [c3-b2 + c3-b3]

ASW-T3C sẽ nối Gi0/1 vào G1/0/3 của DSW-T3 (cổng này cấu hình trunk đúng chuẩn như các trunk khác). Tại ASW-T3C: PC Marketing cắm Fa0/1, PC Nhân sự cắm Fa0/6. Đoạn trích `show running-config` của nhà thầu (phần SSH, bảo mật đã lược bỏ, chỉ xét VLAN, cổng và trunk):

```text
hostname ASW-T3C
!
vlan 40
 name Marketing
vlan 50
 name NhanSu
vlan 60
 name Khach
vlan 99
 name QuanTri
vlan 999
 name BLACKHOLE
!
interface FastEthernet0/1
 switchport mode access
 switchport access vlan 4
!
interface FastEthernet0/6
 switchport mode access
 switchport access vlan 50
!
interface GigabitEthernet0/1
 description Trunk-len-DSW-T3
 switchport mode trunk
 switchport trunk native vlan 1
 switchport trunk allowed vlan 40,60,99
 switchport nonegotiate
!
interface Vlan99
 ip address 10.10.99.14 255.255.255.0
!
ip default-gateway 10.10.99.1
```

Đoạn này có đúng **3 lỗi**. Tạo `tim-loi.md`: với mỗi lỗi ghi dòng sai, **triệu chứng** khi lắp thật (ai mất mạng, thông báo gì xuất hiện), và **dòng cấu hình đúng**.

## 📤 Nộp bài

Trong `bai-lam/c3-kt/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer |
| `DSW-vlan.txt`, `A-vlan.txt`, `B-vlan.txt` | `show vlan brief` ba switch |
| `DSW-trunk.txt`, `A-trunk.txt`, `B-trunk.txt` | `show interfaces trunk` ba switch |
| `DSW-ip-int-br.txt`, `DSW-route.txt` | SVI và bảng định tuyến DSW-T3 |
| `ping.txt` | Ping và tracert liên VLAN |
| `ssh-show.txt`, `ssh.txt` | `show ip ssh` ba switch; SSH và Telnet từ PC-MKT1 |
| `stp.txt` | STP VLAN 40 ba switch |
| `ps.txt` | Vi phạm port-security và khôi phục |
| `DSW-run.txt`, `A-run.txt`, `B-run.txt` | Cấu hình ba switch |
| `tim-loi.md` | 3 lỗi của ASW-T3C |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | [c3-b2] Cả 3 switch có VLAN 40 `Marketing`, 50 `NhanSu`, 60 `Khach`, 99 `QuanTri`, 999 `BLACKHOLE`; cổng PC của hai ASW đúng VLAN | `*-vlan.txt` | 10 |
| 2 | [c3-b2 + c3-b6] Hai ASW: Fa0/16–23 ở VLAN 999 và có `shutdown` | `A-vlan.txt`, `B-vlan.txt`, `A-run.txt`, `B-run.txt` | 6 |
| 3 | [c3-b3] Đủ 6 đầu trunk (DSW G1/0/1, G1/0/2; mỗi ASW Gi0/1, Gi0/2) `trunking`, native 999, allowed `40,50,60,99`; có `switchport nonegotiate` | `*-trunk.txt`, `*-run.txt` | 10 |
| 4 | [c3-b4] DSW-T3 có `ip routing`; Vlan40, 50, 60, 99 `up/up` đúng IP `.1`; bảng định tuyến có 4 mạng `C` qua `VlanXX` | `DSW-ip-int-br.txt`, `DSW-route.txt`, `DSW-run.txt` | 10 |
| 5 | [c3-b3 + c3-b4] Cả 3 ping thành công; tracert 2 chặng, chặng 1 là `10.10.40.1` | `ping.txt` | 10 |
| 6 | [c3-b1] Cả 3 switch `SSH Enabled - version 2.0`; VTY 0 4 và 5 15 có `login local`, `transport input ssh`, `exec-timeout 5 0` | `ssh-show.txt`, `*-run.txt` | 8 |
| 7 | [c3-b1 + c3-b4] PC-MKT1 SSH vào ASW-T3B tới dấu nhắc của nó; Telnet không có lời hỏi đăng nhập | `ssh.txt` | 8 |
| 8 | [c3-b5] Protocol `rstp`; DSW-T3 `This bridge is the root` cho VLAN 40; ASW-T3A priority 28712; Gi0/2 của ASW-T3B là `Altn BLK` | `stp.txt` | 10 |
| 9 | [c3-b5 + c3-b6] Cổng PC trên hai ASW có `spanning-tree portfast` và `spanning-tree bpduguard enable` | `A-run.txt`, `B-run.txt` | 5 |
| 10 | [c3-b6] A Fa0/1 có port-security sticky, `violation restrict`; B Fa0/11 sticky, vi phạm làm cổng `Secure-shutdown`, `Last Source Address` là MAC Laptop-La; sau khôi phục `Secure-up` | `A-run.txt`, `B-run.txt`, `ps.txt` | 8 |
| 11 | [c3-b2 + c3-b3] Đủ 3 lỗi: Fa0/1 `access vlan 4` (PC Marketing rơi vào VLAN 4 tự tạo, mất mạng; sửa `vlan 40`); native 1 lệch 999 (`NATIVE_VLAN_MISMATCH`, rủi ro double tagging; sửa `native vlan 999`); allowed thiếu 50 (PC Nhân sự không tới gateway; sửa `allowed vlan add 50` hoặc `40,50,60,99`) | `tim-loi.md` | 15 |
| | **Tổng** | | **100** |

## Sau khi xong

1. Nhờ Antigravity chấm (Lời nhắc 1 trong [PROMPT-ANTIGRAVITY.md](../../PROMPT-ANTIGRAVITY.md)). Điểm ghi vào dòng `c3-kt` trong Excel.
2. **Dưới 80%**: xem các tiêu chí chưa đạt, mỗi tiêu chí có nhãn bài (ví dụ `[c3-b3]`). Ôn lại đúng bài đó, làm lại lab của bài, rồi làm lại bài kiểm tra này sau ít nhất một ngày.
3. **Từ 80%**: báo Antigravity độ khó, mức tự tin (nhớ trừ nếu đã mở gợi ý), giờ làm và chỗ vướng. Sau đó mở Claude Code, gõ `/danh-gia-course 3`.
