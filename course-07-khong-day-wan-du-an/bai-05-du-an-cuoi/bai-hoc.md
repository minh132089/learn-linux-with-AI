# Bài 5 · Dự án cuối: mạng an toàn cho công ty nhỏ

> **Course 7: Không dây, WAN, tự động hoá & dự án** · Mã bài: `c7-b5` · ⏱ ~4 giờ · Độ khó: ★★★★★

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Biến một danh sách **yêu cầu** của doanh nghiệp thành **thiết kế**: sơ đồ, bảng VLAN, bảng địa chỉ, danh sách dịch vụ.
- Dựng mạng theo **thứ tự hợp lý** (tầng 1 → 2 → 3 → dịch vụ → bảo mật), kiểm tra sau mỗi lớp.
- Áp **danh sách bảo mật nền** (hardening) cho mọi thiết bị, giải thích mỗi biện pháp chống mối đe doạ nào.
- Lập **kế hoạch kiểm thử** có kết quả mong đợi, kiểm thử cả chiều "được phép" và chiều "phải bị chặn".
- Viết **báo cáo kỹ thuật** gồm quyết định thiết kế và **rủi ro còn lại**.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Đề thi chỉ hỏi từng mảnh; công việc thật đòi bạn ghép mọi mảnh lại mà không để hở chỗ nào. Phần lớn sự cố bảo mật không đến từ kỹ thuật cao siêu mà từ **chỗ quên**: một cổng chưa tắt, một VTY còn Telnet, một ACL áp sai chiều, mạng khách nối thẳng vào mạng kế toán. Dự án cuối luyện cho bạn thói quen làm có danh sách, kiểm có bằng chứng, và nói rõ cái gì **chưa** an toàn: thói quen của cả kỹ sư mạng lẫn người kiểm thử bảo mật.

- CCNA: tổng hợp các phần 1.0 → 5.0 (nền tảng, truy cập mạng, kết nối IP, dịch vụ IP, bảo mật).

## 📘 Lý thuyết

### 1. Từ yêu cầu tới thiết kế

Viết lại yêu cầu thành bảng **ai cần gì**:

| Nhóm người dùng | Cần truy cập | Không được truy cập |
|---|---|---|
| Kế toán | Web nội bộ, Internet | Thiết bị mạng |
| Kinh doanh | Web nội bộ, Internet | Mạng Kế toán (tuỳ yêu cầu) |
| IT | Mọi thứ, quản trị thiết bị qua SSH | |
| Khách (Wi-Fi) | Chỉ Internet và DNS | Mọi mạng nội bộ |
| Chi nhánh | Như nhân viên trụ sở | |

Mỗi dòng "không được" sẽ thành một **ACL** hoặc một quyết định tách mạng. Mỗi dòng "cần" sẽ thành một **ca kiểm thử**.

### 2. Thiết kế phân lớp và phân vùng

- **Phân lớp** (c1-b1): lớp truy cập (switch người dùng), lớp phân phối/lõi (router, switch lớp 3), biên (router nối ISP).
- **Phân vùng** (segmentation): mỗi nhóm một VLAN, một mạng /24 (c3-b2). Máy chủ ở VLAN riêng, quản trị ở VLAN riêng (VLAN 99), cổng không dùng vào VLAN chết (999).
- **Địa chỉ có quy luật**: `10.10.<số VLAN>.0/24` ở trụ sở, `172.16.x.0/24` ở chi nhánh, `/30` trong `10.255.255.0/24` cho đường nối router, `.1` là gateway. Nhìn IP là biết máy ở đâu: dễ đọc log, dễ viết ACL.
- **Biên Internet**: một router làm NAT/PAT (c5-b3); máy chủ cần ra ngoài dùng static NAT; mọi thứ khác đi PAT.

### 3. Thứ tự dựng: từng lớp một, kiểm từng lớp

| Bước | Làm | Kiểm bằng |
|---|---|---|
| 1. Tầng 1 | Đặt thiết bị, nối dây đúng cổng theo bảng, đặt tên | Dây xanh, `show interfaces status` |
| 2. Cấu hình nền | hostname, `enable secret`, console, banner, `no ip domain-lookup` (c1-b3) | `show running-config` |
| 3. Tầng 2 | VLAN, gán cổng, trunk, native VLAN (c3-b2, c3-b3) | `show vlan brief`, `show interfaces trunk` |
| 4. Tầng 3 | Subinterface/SVI, IP cổng, OSPF, default route (c3-b4, c4) | `show ip interface brief`, `show ip route`, ping giữa các VLAN |
| 5. Dịch vụ | DHCP, DNS, NAT/PAT, NTP, Syslog (c5) | `ipconfig`, `nslookup`, `show ip nat translations` |
| 6. Bảo mật | SSH, ACL, port-security, cổng không dùng, CDP, Wi-Fi (c3-b6, c5-b4, c5-b5, c7-b1) | Kiểm thử cả chiều bị chặn |
| 7. Kiểm thử | Chạy cả kế hoạch kiểm thử, ghi kết quả | Bảng kiểm thử |

Bảo mật làm **sau** khi mạng đã thông: nếu bật ACL khi định tuyến còn lỗi, bạn sẽ không biết lỗi do ACL hay do định tuyến. Lưu file `.pkt` sau mỗi bước (`du-an-b3.pkt`...): hỏng thì quay lại bước trước.

### 4. Danh sách bảo mật nền cho mỗi thiết bị

| Biện pháp | Lệnh (bài) | Chống gì |
|---|---|---|
| Mật khẩu enable băm | `enable secret` (c1-b3) | Người lạ vào chế độ `#` |
| Console có mật khẩu, tự thoát | `line con 0` → `password`, `login`, `exec-timeout` (c1-b3) | Ai cắm cáp console cũng vào được |
| Banner cảnh báo | `banner motd` (c1-b3) | Thiếu cơ sở pháp lý khi xử lý xâm nhập |
| SSH v2, tắt Telnet | `ip ssh version 2`, `transport input ssh`, `login local` (c3-b1) | Nghe lén mật khẩu quản trị |
| Chỉ IT được quản trị | `access-class` trên `line vty` (c5-b4) | Nhân viên/khách dò mật khẩu thiết bị |
| Port-security | `switchport port-security ...` (c3-b6) | MAC flooding, máy lạ cắm vào (c6-b5) |
| Tắt cổng không dùng, VLAN chết | `shutdown`, `switchport access vlan 999` (c3-b6) | Cắm bừa vào ổ mạng trống |
| Trunk an toàn | `nonegotiate`, native VLAN 999 (c3-b3) | VLAN hopping |
| DHCP snooping (nếu PT hỗ trợ) | `ip dhcp snooping` (c3-b6) | DHCP giả mạo |
| Giờ chuẩn và log tập trung | `ntp server`, `logging host`, `service timestamps` (c5-b6) | Không truy vết được sự cố |
| Tắt CDP ra Internet | `no cdp enable` trên cổng ISP (c5-b6) | Lộ thông tin thiết bị |
| Tách mạng khách | VLAN khách + ACL (c7-b1) | Khách đi vào mạng nội bộ |

### 5. Kế hoạch kiểm thử

Một ca kiểm thử tốt có: **từ đâu**, **làm gì**, **mong đợi gì**, **thực tế ra sao**, **bằng chứng**.

| # | Từ | Thử | Mong đợi | Thực tế | Bằng chứng |
|---|---|---|---|---|---|
| T1 | PC-KT | `ipconfig` | IP 10.10.10.x, gateway .1 | | `kt.txt` |
| T2 | Laptop-Khach | ping 10.10.40.10 | **Bị chặn** | | `khach.txt` |
| T3 | PC-KD | `ssh -l admin 10.10.99.1` | **Bị từ chối** | | `ssh.txt` |

Luôn có ca **phủ định** (phải bị chặn): bảo mật chỉ được chứng minh khi thử tấn công mà không thành công. Kiểm thử như một kẻ tấn công nhẹ nhàng từ bên trong: từ mạng khách thử ping, telnet, SSH vào thiết bị; cắm máy lạ vào cổng có port-security.

### 6. Báo cáo kỹ thuật

Khung báo cáo dự án (`bao-cao.md`):

1. **Tóm tắt** (3–5 câu): mạng gồm gì, đạt yêu cầu nào.
2. **Sơ đồ và bảng địa chỉ**: VLAN, mạng, gateway, IP tĩnh.
3. **Quyết định thiết kế**: mỗi quyết định một dòng "chọn gì, vì sao, phương án khác là gì".
4. **Bảo mật đã áp dụng**: theo tầng hoặc theo bảng mục 4, mỗi dòng nêu chống mối đe doạ nào.
5. **Kiểm thử**: bảng như mục 5, cả ca đạt và ca chưa đạt.
6. **Rủi ro còn lại và đề xuất**: điều bạn **biết là chưa an toàn** và sẽ làm gì nếu có thêm thời gian, tiền (ví dụ: Wi-Fi khách vẫn dùng PSK chung; đường chi nhánh không mã hoá; một router biên là điểm hỏng duy nhất; chưa có IDS).
7. **Hạn chế của môi trường**: thứ Packet Tracer không làm được, đã thay bằng gì.

Viết rủi ro còn lại không phải là tự nhận thiếu sót: đó là điều người quản lý cần nhất để quyết định đầu tư.

### 7. Packet Tracer và Kali

Kali không nối trực tiếp vào mạng Packet Tracer được. Phần "kiểm thử như kẻ tấn công" làm bằng một **PC trong PT** đặt ở mạng khách hoặc một VLAN người dùng (ping quét vài địa chỉ, `telnet`, `ssh` vào router, cắm vào cổng có port-security). Kali dùng cho phần còn lại của dự án nếu bạn muốn: ví dụ script Python c7-b3 đọc các file `show ip interface brief` của dự án để kiểm tra nhanh mọi cổng.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Ở đâu | Dùng ở bước |
|---|---|---|
| `show interfaces status`, `show vlan brief`, `show interfaces trunk` | switch | Tầng 1–2 |
| `show ip interface brief`, `show ip route`, `show ip ospf neighbor` | router | Tầng 3 |
| `show ip dhcp binding`, `show ip nat translations` | router | Dịch vụ |
| `show access-lists`, `show ip interface <cổng>` | router | ACL: số match, áp chiều nào |
| `show port-security interface <cổng>`, `show ip ssh` | switch, router | Bảo mật |
| `show ntp status`, `show logging` | router, switch | NTP, Syslog |
| `ipconfig /all`, `ping`, `tracert`, `nslookup`, `ssh -l`, `telnet` | PC | Kiểm thử |

## ⚠️ Lỗi hay gặp

- **Dựng hết rồi mới kiểm**: mười lỗi chồng lên nhau, không biết bắt đầu từ đâu. Kiểm sau mỗi bước của mục 3.
- **Bật ACL quá sớm** hoặc quên dòng cho DHCP, OSPF, DNS: mạng "chết" không rõ lý do.
- **ACL standard đặt gần nguồn** (chặn luôn đường đi tới nơi khác) hoặc ACL extended đặt gần đích (tốn băng thông): nhớ quy tắc ở c5-b4, c5-b5.
- **Quên NAT inside cho subinterface hoặc cổng nối chi nhánh**: chi nhánh không ra được Internet.
- **Kiểm thử chỉ chiều "được phép"**: không có bằng chứng nào cho thấy bảo mật thật sự chặn được.
- **Bảng địa chỉ trong báo cáo khác cấu hình thật**: người chấm (và đồng nghiệp sau này) tin vào báo cáo. Tạo bảng từ output `show`, không chép từ trí nhớ.

## ✅ Tự kiểm tra nhanh

1. Vì sao nên làm phần bảo mật **sau** khi mạng đã thông?
2. Yêu cầu "khách chỉ ra Internet" thành những gì trong thiết kế?
3. Cho ví dụ một ca kiểm thử phủ định cho yêu cầu "chỉ IT được SSH vào router".
4. "Rủi ro còn lại" là gì, vì sao báo cáo phải có?
5. Mạng chi nhánh cần ra Internet qua trụ sở. Cổng nối chi nhánh trên router trụ sở phải là `ip nat inside` hay `outside`?

<details><summary>Đáp án</summary>

1. Để tách bạch lỗi: khi mạng đã thông mà bật bảo mật xong bị hỏng thì biết ngay lỗi nằm ở cấu hình bảo mật.
2. VLAN/SSID khách riêng, mạng riêng, DHCP riêng; ACL extended gần nguồn chặn mọi mạng nội bộ, cho DHCP, DNS và ra ngoài; NAT/PAT cho mạng khách.
3. Từ PC phòng Kinh doanh `ssh -l admin <IP router>`: mong đợi bị từ chối; từ PC IT: mong đợi vào được.
4. Những điểm biết là chưa an toàn hoặc chưa làm được; giúp người quản lý thấy và quyết định đầu tư, không tưởng mạng đã an toàn tuyệt đối.
5. `ip nat inside`: lưu lượng từ chi nhánh đi vào router như từ mạng trong.

</details>

## 🔗 Tham khảo thêm

- Ôn lại theo mã bài trong bảng mục 3 và mục 4 khi làm tới phần đó.
- CCNA 200-301: phần 1.0 → 5.0.
- Cisco NetAcad: các bài *Packet Tracer Skills Integration Challenge* cuối mỗi khoá CCNA (cùng tinh thần với dự án này).

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
