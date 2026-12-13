# Bài 2 · WAN, VPN và mạng đám mây

> **Course 7: Không dây, WAN, tự động hoá & dự án** · Mã bài: `c7-b2` · ⏱ ~2 giờ · Độ khó: ★★★★☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Kể tên các kiểu kết nối **WAN** (kênh thuê riêng, MPLS, Metro Ethernet, Internet băng rộng, 4G/5G) và các topology WAN.
- Phân biệt **VPN site-to-site** và **VPN remote access**; giải thích IPsec gồm IKE, ESP, AH, chế độ tunnel và transport.
- Cấu hình và kiểm tra một **đường hầm GRE** giữa hai văn phòng qua "Internet", định tuyến qua đường hầm, và giải thích vì sao GRE cần IPsec đi kèm.
- Giải thích **ảo hoá**: máy ảo, hypervisor, container, VRF.
- So sánh IaaS, PaaS, SaaS và ánh xạ các thành phần **AWS VPC** sang mạng Sao Mai bạn đã dựng.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Chi nhánh nối về trụ sở, nhân viên làm việc ở nhà, máy chủ chuyển lên cloud: dữ liệu công ty ngày càng đi qua những đường **không thuộc quyền kiểm soát** của mình. Nếu đường đó không được mã hoá và xác thực, mọi thứ học ở Course 6 (bắt gói, đọc mật khẩu) áp dụng được cho kẻ đứng trên đường đi. Cloud thì kéo theo một kiểu lỗi mới rất phổ biến: mở security group `0.0.0.0/0` cho cả thế giới. Hiểu WAN, VPN và cloud giúp bạn chọn đúng loại kết nối và nhận ra chỗ cấu hình nguy hiểm.

- CCNA mục 1.2 (kiến trúc mạng: WAN, SOHO, on-premises và cloud), 1.12 (ảo hoá: máy chủ ảo, container, VRF), 5.5 (VPN IPsec remote access và site-to-site).

## 📘 Lý thuyết

### 1. WAN là gì, đi bằng đường nào

WAN nối các LAN ở xa nhau (c1-b1). Doanh nghiệp hầu như luôn **thuê** đường truyền của nhà mạng.

| Kiểu kết nối | Đặc điểm | Bảo mật |
|---|---|---|
| **Kênh thuê riêng** (leased line) | Đường riêng điểm–điểm, ổn định, đắt | Riêng tư nhưng không mã hoá |
| **MPLS VPN** (của nhà mạng) | Nhà mạng chạy mạng lõi chung, tách khách hàng bằng nhãn; nối nhiều chi nhánh | Tách biệt về logic, không mã hoá |
| **Metro Ethernet** | Cổng Ethernet nối thẳng sang chi nhánh trong thành phố | Như kênh riêng |
| **Internet băng rộng** (cáp quang FTTH, DSL, cáp) | Rẻ, nhanh, phổ biến | **Công cộng**: bắt buộc dùng VPN |
| **4G/5G**, vệ tinh | Dự phòng, nơi không kéo cáp được | Công cộng: dùng VPN |
| **SD-WAN** | Bộ điều khiển trung tâm chọn đường tốt nhất giữa nhiều kết nối (MPLS + Internet + 4G) | Tự dựng đường hầm mã hoá |

Topology WAN: **điểm–điểm** (point-to-point), **hub-and-spoke** (mọi chi nhánh về trụ sở), **full mesh** (ai cũng nối với ai), **dual-homed** (một site có hai đường, hai nhà mạng để dự phòng).

### 2. VPN: mạng riêng chạy trên đường công cộng

| | Site-to-site | Remote access |
|---|---|---|
| Nối | Cả mạng chi nhánh ↔ cả mạng trụ sở | Một người dùng ↔ mạng công ty |
| Đầu đường hầm | Hai router/tường lửa, luôn bật | Phần mềm VPN trên laptop ↔ tường lửa công ty |
| Người dùng | Không biết có VPN | Phải bật phần mềm, đăng nhập |
| Giao thức hay dùng | IPsec | IPsec hoặc TLS/SSL (ví dụ Cisco AnyConnect / Secure Client) |

### 3. IPsec

IPsec là bộ giao thức bảo vệ gói IP:

| Thành phần | Làm gì |
|---|---|
| **IKE** (Internet Key Exchange, UDP 500, NAT-T UDP 4500) | Hai đầu xác thực nhau (khoá chung hoặc chứng chỉ) và thoả thuận khoá. Pha 1 dựng kênh an toàn để nói chuyện, pha 2 thoả thuận cách bảo vệ dữ liệu |
| **ESP** (giao thức IP số 50) | **Mã hoá** + kiểm tra toàn vẹn + xác thực nguồn. Dùng gần như mọi nơi |
| **AH** (giao thức IP số 51) | Chỉ toàn vẹn + xác thực, **không mã hoá**; không đi qua NAT được. Ít dùng |
| Chế độ **tunnel** | Bọc cả gói IP gốc vào gói IP mới: dùng cho site-to-site |
| Chế độ **transport** | Chỉ bảo vệ phần dữ liệu, giữ header IP gốc: dùng giữa hai máy |

Bốn thứ IPsec đem lại: **bí mật** (mã hoá, ví dụ AES), **toàn vẹn** (băm, ví dụ SHA-256), **xác thực** (biết chắc đầu kia là ai), **chống gửi lại** (anti-replay).

### 4. GRE: đường hầm đơn giản

**GRE** (Generic Routing Encapsulation, giao thức IP số 47) bọc một gói bất kỳ vào một gói IP mới:

```text
Gói gốc:          [ IP 10.10.10.10 → 172.16.1.10 ][ ICMP ]
Sau khi bọc GRE:  [ IP 203.0.113.2 → 198.51.100.2 ][ GRE ][ IP 10.10.10.10 → 172.16.1.10 ][ ICMP ]
                    header ngoài: IP công cộng      4 byte   gói gốc giữ nguyên
```

- Internet chỉ nhìn thấy header **ngoài** (IP công cộng), nên gói có địa chỉ private bên trong vẫn đi qua được.
- GRE mang được cả multicast, nên **OSPF** chạy được qua đường hầm (IPsec thuần thì không).
- GRE **không mã hoá, không xác thực**: ai bắt gói ở giữa đều đọc được gói gốc. Thực tế dùng **GRE over IPsec**: GRE lo định tuyến, IPsec lo bảo vệ. DMVPN của Cisco là bản mở rộng cho nhiều chi nhánh.

### 5. Cấu hình GRE trên router Cisco

```text
R-HQ(config)# interface tunnel 0
R-HQ(config-if)# description GRE-toi-CN1
R-HQ(config-if)# ip address 10.255.255.1 255.255.255.252
R-HQ(config-if)# tunnel source g0/1                    ← cổng ra Internet của chính mình
R-HQ(config-if)# tunnel destination 198.51.100.2       ← IP công cộng của đầu bên kia
R-HQ(config-if)# exit
R-HQ(config)# ip route 172.16.1.0 255.255.255.0 10.255.255.2   ← LAN chi nhánh đi qua đường hầm
```

- Hai đầu đường hầm là một mạng `/30` riêng (dải `10.255.255.0/24` dành cho đường nối, như c2-b3).
- Đường hầm **up** khi cổng nguồn up và router có **đường tới tunnel destination** (thường là default route ra ISP). Đầu kia có tồn tại hay không, GRE mặc định **không biết**: up/up chưa chắc đã thông.
- Gói thêm 24 byte (20 IP ngoài + 4 GRE), nên thực tế đặt `ip mtu 1476` trên tunnel để tránh phân mảnh.

```text
R-HQ# show interfaces tunnel 0
Tunnel0 is up, line protocol is up
  Hardware is Tunnel
  Internet address is 10.255.255.1/30
  MTU 17916 bytes, BW 100 Kbit/sec, DLY 50000 usec,
  Encapsulation TUNNEL, loopback not set
  Tunnel source 203.0.113.2 (GigabitEthernet0/1), destination 198.51.100.2
  Tunnel protocol/transport GRE/IP
```

Kiểm tra từ máy trong LAN: `tracert` tới LAN bên kia chỉ thấy **3 chặng** (gateway mình, đầu đường hầm bên kia, máy đích): các router của Internet ở giữa bị "giấu" bên trong đường hầm.

### 6. Ảo hoá

| Khái niệm | Ý nghĩa |
|---|---|
| **Máy ảo (VM)** | Một máy tính giả lập, có hệ điều hành riêng (như Kali của bạn) |
| **Hypervisor type 1** (bare-metal) | Chạy thẳng trên phần cứng máy chủ: VMware ESXi, Hyper-V, KVM |
| **Hypervisor type 2** (hosted) | Chạy trên một hệ điều hành: VirtualBox, VMware Workstation |
| **vSwitch** | Switch ảo bên trong hypervisor, nối các VM với nhau và ra card thật |
| **Container** | Chung nhân hệ điều hành với máy chủ, chỉ đóng gói ứng dụng + thư viện: nhẹ, khởi động trong giây (Docker) |
| **VRF** (Virtual Routing and Forwarding) | Nhiều bảng định tuyến độc lập trong một router: mỗi khách hàng một VRF, địa chỉ có thể trùng nhau mà không lẫn |

### 7. Cloud

| Mô hình | Bạn quản lý | Nhà cung cấp quản lý | Ví dụ |
|---|---|---|---|
| **IaaS** | Hệ điều hành, ứng dụng, dữ liệu, **mạng ảo** | Phần cứng, ảo hoá | Máy ảo EC2 trên AWS |
| **PaaS** | Ứng dụng, dữ liệu | Thêm hệ điều hành, runtime | Cơ sở dữ liệu được quản lý |
| **SaaS** | Dữ liệu và tài khoản người dùng | Gần như tất cả | Gmail, Microsoft 365 |

Kiểu triển khai: public, private, hybrid (vừa tại chỗ vừa cloud). Bảo mật cloud theo **mô hình trách nhiệm chung**: nhà cung cấp bảo vệ "bản thân cloud", bạn bảo vệ "những gì bạn đặt lên cloud" (cấu hình mạng, tài khoản, dữ liệu).

### 8. AWS VPC nhìn bằng mắt người đã học Course 1–6

| AWS VPC | Tương đương ở Sao Mai |
|---|---|
| **VPC** `10.20.0.0/16` | Khối địa chỉ trụ sở `10.10.0.0/16` |
| **Subnet** (public / private) | Một VLAN, một mạng /24 (c3-b2) |
| **Route table** | `show ip route` của router (c4-b1) |
| **Internet Gateway** | Cổng ra Internet của R-HQ, R-ISP |
| **NAT Gateway** | PAT `overload` cho máy private ra ngoài (c5-b3) |
| **Security Group** | Tường lửa có trạng thái gắn từng máy, như nftables (c6-b6) |
| **Network ACL** | ACL không trạng thái gắn cả subnet (c5-b4, c5-b5) |
| **VPN Gateway / Site-to-site VPN** | Đường hầm IPsec từ R-HQ lên cloud |

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Chế độ | Tác dụng |
|---|---|---|
| `interface tunnel 0` | config | Tạo cổng đường hầm |
| `tunnel source <cổng hoặc IP>` | interface tunnel | Đầu đường hầm phía mình (IP công cộng) |
| `tunnel destination <IP>` | interface tunnel | IP công cộng của đầu bên kia |
| `ip address <ip> <mask>` | interface tunnel | IP bên trong đường hầm |
| `ip route <mạng> <mask> <IP tunnel bên kia>` | config | Đưa LAN bên kia vào đường hầm |
| `show interfaces tunnel 0` | `#` | Trạng thái, nguồn, đích, GRE/IP |
| `show ip interface brief`, `show ip route` | `#` | Tunnel0 up/up, tuyến qua tunnel |
| `tracert <ip>` | PC | Các chặng nhìn từ bên trong đường hầm |

## ⚠️ Lỗi hay gặp

- **`tunnel destination` là IP của ISP hoặc IP private**: phải là IP **công cộng của router đầu bên kia**.
- **`tunnel source` là cổng LAN**: gói GRE mang IP nguồn private, đầu kia không nhận ra, Internet không trả về được.
- **Quên tuyến về**: R-HQ có tuyến tới LAN chi nhánh qua tunnel, nhưng R-CN1 chưa có tuyến tới LAN trụ sở. Ping đi được mà không về (c4-b2).
- **Tin "up/up" là thông**: GRE không có keepalive mặc định; sai IP đầu kia vẫn có thể up/up.
- **Quảng bá IP công cộng của đầu đường hầm vào chính đường hầm** (ví dụ chạy OSPF trên cả mạng WAN): router muốn tới tunnel destination lại đi qua tunnel, IOS báo `%TUN-5-RECURDOWN` và tắt đường hầm. Chỉ chạy OSPF trên mạng tunnel và LAN.
- **Nghĩ GRE là VPN an toàn**: GRE không mã hoá. Ra Internet thật phải có IPsec.

## ✅ Tự kiểm tra nhanh

1. Chi nhánh mới chỉ có Internet cáp quang, cần nối an toàn về trụ sở, luôn bật. Chọn kiểu VPN nào?
2. ESP và AH khác nhau ở điểm nào quan trọng nhất?
3. Vì sao người ta dùng GRE over IPsec thay vì chỉ IPsec, khi cần chạy OSPF giữa các site?
4. Một gói đi trong đường hầm GRE: router của ISP ở giữa đọc header nào để chuyển gói?
5. Security group trong AWS giống công cụ nào bạn đã dùng ở Course 6, network ACL giống công cụ nào ở Course 5?

<details><summary>Đáp án</summary>

1. Site-to-site IPsec (hoặc GRE over IPsec) giữa router chi nhánh và router trụ sở.
2. ESP có mã hoá; AH chỉ xác thực và kiểm toàn vẹn, không mã hoá (và không đi qua NAT).
3. IPsec thuần chỉ mang unicast, không mang multicast của OSPF; GRE mang được, IPsec bọc ngoài để mã hoá.
4. Header IP **ngoài** (IP công cộng của hai đầu đường hầm). Gói gốc nằm bên trong, ISP không cần đọc.
5. Security group giống nftables có `ct state` (có trạng thái, gắn từng máy); network ACL giống ACL Cisco (không trạng thái, có thứ tự, có deny).

</details>

## 🔗 Tham khảo thêm

- LabEx: *AWS VPC for Beginners* (cả khoá).
- CCNA 200-301: mục 1.2, 1.12, 5.5.
- Cisco NetAcad: khoá *Enterprise Networking, Security, and Automation*, chương WAN Concepts và VPN and IPsec Concepts.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
