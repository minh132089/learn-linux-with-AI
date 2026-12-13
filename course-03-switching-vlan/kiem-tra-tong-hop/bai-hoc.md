# Course 3 · Ôn tập và kiểm tra tổng hợp

> **Course 3: Switching & VLAN** · Mã bài: `c3-kt` · ⏱ ~2 giờ

Trang này giúp bạn ôn lại cả Course 3 trong 20–30 phút trước khi làm bài kiểm tra. Bài kiểm tra là một tầng văn phòng mới của Sao Mai, dựng từ đầu: hai switch truy cập, một switch lớp 3, đủ VLAN, trunk, định tuyến giữa VLAN, SSH, STP và port-security. Cuối bài có một đoạn cấu hình cho sẵn để bạn tìm lỗi.

## 🗺️ Bản đồ kiến thức

### c3-b1 · Cấu hình switch cơ bản và SSH

| Lệnh/khái niệm | Dùng để làm gì |
|---|---|
| `interface vlan <số>` + `ip address` + `no shutdown` | Địa chỉ quản trị (SVI) của switch |
| `ip default-gateway <ip>` | Switch lớp 2 trả lời được máy ở mạng khác |
| `ip domain-name`, `crypto key generate rsa` (1024) | Điều kiện để bật SSH |
| `username admin secret ...` + `login local` | Đăng nhập bằng tài khoản cục bộ |
| `ip ssh version 2`, `transport input ssh` | Chỉ SSH v2, chặn Telnet |
| `show ip ssh`, `ssh -l admin <ip>` | Kiểm tra SSH |

**Lỗi hay gặp:** thiếu `ip domain-name` nên không tạo được khoá; chỉ cấu hình `vty 0 4`.

### c3-b2 · VLAN

| Lệnh/khái niệm | Dùng để làm gì |
|---|---|
| `vlan <số>` → `name <tên>` | Tạo VLAN, đặt tên không dấu |
| `switchport mode access` + `switchport access vlan <số>` | Gán cổng cho một VLAN |
| `interface range fa0/1 - 5` | Cấu hình nhiều cổng một lần |
| VLAN 99 quản trị, VLAN 999 hố đen | Tách quản trị, nhốt cổng không dùng |
| `show vlan brief`, `show interfaces fa0/1 switchport` | Kiểm tra VLAN của cổng |

**Lỗi hay gặp:** gán nhầm cổng; tìm VLAN trong `show running-config`.

### c3-b3 · Trunk 802.1Q

| Lệnh/khái niệm | Dùng để làm gì |
|---|---|
| Tag 802.1Q 4 byte, VLAN ID 12 bit | Nhiều VLAN chung một dây |
| `switchport mode trunk` + `switchport nonegotiate` | Trunk cố định, tắt DTP |
| `switchport trunk native vlan 999` | Native VLAN không dùng, chống double tagging |
| `switchport trunk allowed vlan ...` / `add` / `remove` | Giới hạn VLAN đi qua trunk |
| `switchport trunk encapsulation dot1q` | Cần trên một số switch lớp 3 trước `mode trunk` |
| `show interfaces trunk`, `%CDP-4-NATIVE_VLAN_MISMATCH` | Kiểm tra trunk, phát hiện lệch native |

**Lỗi hay gặp:** quên `add` khi thêm VLAN; cấu hình trunk một đầu.

### c3-b4 · Định tuyến giữa các VLAN

| Lệnh/khái niệm | Dùng để làm gì |
|---|---|
| `interface g0/0.10` + `encapsulation dot1Q 10` | Router-on-a-stick |
| `AC-POWER-SUPPLY` trong tab Physical | Cấp nguồn cho 3650 trong Packet Tracer |
| `ip routing` | Bật định tuyến trên switch lớp 3 |
| `interface vlan 10` + IP `.1` | SVI làm gateway của VLAN |
| `no switchport` | Cổng routed trên switch lớp 3 |
| `show ip route`, `tracert` | Kiểm tra mạng `C`, chặng gateway |

**Lỗi hay gặp:** quên `ip routing`; SVI `down/down` vì chưa tạo VLAN trên switch lớp 3.

### c3-b5 · STP và EtherChannel

| Lệnh/khái niệm | Dùng để làm gì |
|---|---|
| BID = priority + VLAN + MAC, nhỏ nhất làm root | Đoán root bridge |
| `spanning-tree mode rapid-pvst` | Hội tụ nhanh |
| `spanning-tree vlan <ds> root primary` | Đặt root đúng switch |
| `spanning-tree portfast` + `bpduguard enable` | Cổng PC lên ngay, chặn switch lạ |
| `channel-group 1 mode active` + `interface port-channel 1` | EtherChannel LACP |
| `show spanning-tree vlan <số>`, `show etherchannel summary` | Vai trò cổng, trạng thái bó |

**Lỗi hay gặp:** để STP tự chọn root; EtherChannel hai đầu cấu hình lệch.

### c3-b6 · Bảo mật lớp 2

| Lệnh/khái niệm | Dùng để làm gì |
|---|---|
| `switchport port-security` + `maximum` + `sticky` | Giới hạn thiết bị trên cổng |
| `violation protect/restrict/shutdown` | Chọn phản ứng khi vi phạm |
| `shutdown` → `no shutdown` | Khôi phục cổng `err-disabled` |
| `ip dhcp snooping` + `vlan` + `trust` + `limit rate` | Chặn DHCP giả, chống starvation |
| `ip arp inspection vlan` | DAI chống ARP spoofing |
| `show port-security interface ...`, `show ip dhcp snooping` | Kiểm tra |

**Lỗi hay gặp:** quên dòng `switchport port-security`; bật snooping mà quên trust cổng lên.

## ✅ Tự hỏi mình trước khi làm

1. Ba lệnh tối thiểu trên `line vty 0 15` để chỉ cho SSH bằng tài khoản cục bộ, tự thoát sau 5 phút?
2. Vì sao cổng PC nên `switchport mode access` thay vì để mặc định?
3. `show interfaces trunk` thấy allowed `10,20` nhưng *allowed and active* chỉ có `10`. Vì sao?
4. Native VLAN hai đầu lệch nhau thì thấy dấu hiệu gì?
5. Trên 3650, SVI `Vlan40` `down/down`. Kiểm tra ba điều gì?
6. PC ping được gateway của mình nhưng không sang VLAN khác, gateway là switch lớp 3. Nghi lệnh nào?
7. Muốn SW-Core làm root cho VLAN 10–40, gõ lệnh gì trên SW-Core?
8. Cổng `Altn BLK` nằm trên switch nào: gần root hay xa root?
9. Port-security `restrict` khác `shutdown` thế nào?
10. Cổng nào trên switch truy cập cần `ip dhcp snooping trust`?

<details><summary>Đáp án</summary>

1. `login local`, `transport input ssh`, `exec-timeout 5 0`.
2. Chặn DTP thương lượng thành trunk (switch spoofing); cổng chỉ thuộc đúng một VLAN.
3. VLAN 20 chưa được tạo trên switch đó.
4. Thông báo `%CDP-4-NATIVE_VLAN_MISMATCH` lặp lại trên console.
5. VLAN 40 đã tạo trên chính switch đó chưa; có cổng nào đang chạy trong VLAN 40 (access hoặc trunk cho phép 40) chưa; SVI có bị `shutdown` không.
6. `ip routing` chưa bật.
7. `spanning-tree vlan 10,20,30,40 root primary` (sau khi `spanning-tree mode rapid-pvst`).
8. Ở switch xa root hơn trên đoạn dây đó (switch có cost về root lớn hơn, hoặc BID lớn hơn khi hoà).
9. Cả hai bỏ khung lạ và tăng bộ đếm; `restrict` giữ cổng chạy, `shutdown` chuyển cổng `err-disabled`.
10. Cổng (thường là trunk) dẫn về phía máy chủ DHCP thật.

</details>

## 🧪 Bài lab kiểm tra

Làm bài: [lab.md](lab.md). Đạt từ **80%** là qua Course 3. Dưới 80%, xem các tiêu chí chưa đạt, mỗi tiêu chí ghi mã bài cần ôn, ôn đúng bài đó rồi làm lại.
