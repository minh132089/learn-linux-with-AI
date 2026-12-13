# Giáo trình: Mạng máy tính cho Cybersecurity & CCNA

7 course · 39 bài + 7 bài kiểm tra tổng hợp · khoảng **102,5 giờ** · lab trên **Cisco Packet Tracer** (Windows) và **Kali**

Giáo trình đi từ "chưa biết mạng là gì" tới "tự dựng, bảo mật và kiểm thử mạng của một công ty nhỏ". Nội dung bám đề thi **CCNA 200-301** (cột *CCNA* dưới đây ghi mục đề thi), thêm một course dùng Kali để nhìn mạng bằng con mắt người làm bảo mật. Phần lệnh mạng trên Linux, tcpdump, Wireshark, nmap tham khảo các khoá trên LabEx (xem [THAM-KHAO-LABEX.md](THAM-KHAO-LABEX.md)).

## Lộ trình

```text
C1 Nền tảng mạng ──► C2 Địa chỉ IP & chia mạng ──► C3 Switching & VLAN
                                                          │
C6 Mạng cho cybersecurity ◄── C5 Dịch vụ IP & ACL ◄── C4 Định tuyến
        │
        ▼
C7 Không dây, WAN, tự động hoá & dự án cuối
```

| Course | Bạn sẽ làm được | Giờ |
|---|---|---|
| [C1 · Nền tảng mạng & Packet Tracer](course-01-nen-tang-mang/README.md) | Hiểu mạng chạy thế nào từ dây cáp tới gói tin, dùng Packet Tracer và Cisco IOS, nối hai mạng bằng router, đọc ARP/ping/traceroute | 15 |
| [C2 · Địa chỉ IP & chia mạng](course-02-dia-chi-ip-chia-mang/README.md) | Tự chia subnet, VLSM, lập bảng địa chỉ cho công ty; đọc và viết địa chỉ IPv6 | 13 |
| [C3 · Switching & VLAN](course-03-switching-vlan/README.md) | Chia mạng bằng VLAN, nối switch bằng trunk, định tuyến giữa VLAN, chống vòng lặp, khoá cổng switch trước tấn công lớp 2 | 15,5 |
| [C4 · Định tuyến (Routing)](course-04-dinh-tuyen/README.md) | Đọc bảng định tuyến, viết static route, chạy OSPF, xử lý sự cố định tuyến IPv4/IPv6 | 14 |
| [C5 · Dịch vụ IP & ACL](course-05-dich-vu-ip-acl/README.md) | Dựng DHCP, DNS, NAT; lọc lưu lượng bằng ACL; gom log và giờ chuẩn cho thiết bị | 15 |
| [C6 · Mạng cho cybersecurity trên Kali](course-06-mang-cho-cybersecurity/README.md) | Dùng Kali để quan sát và kiểm tra mạng: ss, tcpdump, Wireshark, nmap; nhận diện tấn công lớp 2; tường lửa nftables | 15,5 |
| [C7 · Không dây, WAN, tự động hoá & dự án](course-07-khong-day-wan-du-an/README.md) | Mạng không dây, WAN/VPN/cloud, tự động hoá mạng, quy trình xử lý sự cố và dự án cuối | 14,5 |

## Chi tiết từng bài

| Mã | Bài | Kỹ năng chính | CCNA 200-301 |
|---|---|---|---|
| c1-b1 | Mạng máy tính là gì và Packet Tracer | LAN/WAN, thiết bị, topology, cài Packet Tracer, ping đầu tiên | 1.1 Vai trò thiết bị mạng; 1.2 Kiến trúc topology |
| c1-b2 | Mô hình OSI và TCP/IP | 7 tầng OSI, 4 tầng TCP/IP, đóng gói, PDU, Simulation mode | 1.1; 1.5 TCP và UDP (giới thiệu) |
| c1-b3 | Cisco IOS CLI cơ bản | chế độ CLI, hostname, enable secret, mật khẩu console, banner, lưu cấu hình | 5.3 Kiểm soát truy cập thiết bị bằng mật khẩu; 5.4 Chính sách mật khẩu |
| c1-b4 | Ethernet, địa chỉ MAC và switch | khung Ethernet, MAC, bảng MAC, flooding, miền đụng độ/quảng bá, ip link | 1.3 Giao diện và cáp; 1.13 Khái niệm switching |
| c1-b5 | Địa chỉ IPv4 và default gateway | IPv4, subnet mask /24, địa chỉ mạng/broadcast, gateway, router nối 2 LAN, ip a | 1.6 Cấu hình địa chỉ IPv4; 1.10 Kiểm tra tham số IP trên máy khách |
| c1-b6 | ARP, ICMP, ping và traceroute | ARP, arp -a, show arp, ping, tracert/traceroute, ip neigh | 1.10; 3.2 Cách router ra quyết định chuyển gói |
| c1-kt | 🧪 Kiểm tra tổng hợp Course 1 | lab tổng hợp c1-b1 → c1-b6, đạt từ 80% | 1.0 Network Fundamentals |
| c2-b1 | Nhị phân, subnet mask và CIDR | đổi nhị phân/thập phân, mask, /prefix, AND | 1.6 |
| c2-b2 | Chia subnet đều (FLSM) | mượn bit, số subnet, số host, block size | 1.6 |
| c2-b3 | VLSM và tổng hợp tuyến | VLSM, /30 cho đường nối router, summarization | 1.6 |
| c2-b4 | Các loại địa chỉ IPv4 | private/public, loopback, APIPA, unicast/broadcast/multicast | 1.7 Địa chỉ IPv4 private |
| c2-b5 | IPv6 cơ bản | viết gọn IPv6, global unicast, link-local, SLAAC, EUI-64 | 1.8 Địa chỉ IPv6; 1.9 Loại địa chỉ IPv6 |
| c2-kt | 🧪 Kiểm tra tổng hợp Course 2 | lập bảng địa chỉ cho công ty nhỏ, đạt từ 80% | 1.6–1.9 |
| c3-b1 | Cấu hình switch cơ bản và SSH | SVI quản trị, default-gateway, SSH, tắt Telnet | 4.8 SSH; 5.3 |
| c3-b2 | VLAN | tạo VLAN, gán cổng access, show vlan brief | 2.1 VLAN |
| c3-b3 | Trunk 802.1Q | trunk, native VLAN, allowed VLAN, DTP | 2.2 Kết nối giữa các switch |
| c3-b4 | Định tuyến giữa các VLAN | router-on-a-stick, subinterface, SVI trên switch lớp 3 | 2.1; 3.1 |
| c3-b5 | STP và EtherChannel | vòng lặp lớp 2, root bridge, PortFast, BPDU Guard, LACP | 2.4 EtherChannel; 2.5 Rapid PVST+ |
| c3-b6 | Bảo mật lớp 2 | port-security, DHCP snooping, Dynamic ARP Inspection, cổng không dùng | 5.7 Bảo mật lớp 2 |
| c3-kt | 🧪 Kiểm tra tổng hợp Course 3 | lab tổng hợp c3-b1 → c3-b6, đạt từ 80% | 2.0 Network Access |
| c4-b1 | Router và bảng định tuyến | show ip route, connected/local, longest match, AD, metric | 3.1 Thành phần bảng định tuyến; 3.2 |
| c4-b2 | Static route và default route | ip route, default route, floating static | 3.3 Định tuyến tĩnh |
| c4-b3 | OSPF đơn vùng | router ospf, network, neighbor, show ip ospf neighbor | 3.4 OSPFv2 đơn vùng |
| c4-b4 | OSPF: DR/BDR, cost và passive-interface | router-id, priority, cost, passive-interface, quảng bá default route | 3.4; 3.5 FHRP (giới thiệu) |
| c4-b5 | Định tuyến IPv6 và xử lý sự cố | ipv6 unicast-routing, ipv6 route, quy trình xử lý sự cố định tuyến | 3.3 (IPv6) |
| c4-kt | 🧪 Kiểm tra tổng hợp Course 4 | lab tổng hợp c4-b1 → c4-b5, đạt từ 80% | 3.0 IP Connectivity |
| c5-b1 | DHCP | DHCP pool trên router, excluded-address, ip helper-address, DORA | 4.3 DHCP; 4.6 DHCP relay |
| c5-b2 | DNS và các dịch vụ trong mạng | bản ghi A/CNAME, DNS server trong PT, nslookup, dig | 4.3 DNS; 4.9 TFTP/FTP |
| c5-b3 | NAT và PAT | static NAT, PAT overload, inside/outside, show ip nat translations | 4.1 NAT |
| c5-b4 | ACL standard | wildcard mask, access-list, ip access-group, giới hạn VTY | 5.6 ACL |
| c5-b5 | ACL extended | lọc theo giao thức và cổng, named ACL, vị trí đặt ACL | 5.6 ACL |
| c5-b6 | Quản trị mạng: NTP, Syslog, SNMP, CDP/LLDP | ntp server, logging host, snmp-server, show cdp neighbors | 2.3 CDP/LLDP; 4.2 NTP; 4.4 SNMP; 4.5 Syslog |
| c5-kt | 🧪 Kiểm tra tổng hợp Course 5 | lab tổng hợp c5-b1 → c5-b6, đạt từ 80% | 4.0 IP Services; 5.6 |
| c6-b1 | TCP, UDP, cổng và lệnh mạng trên Kali | bắt tay 3 bước, cổng phổ biến, ip, ss, dig, curl | 1.5 TCP và UDP |
| c6-b2 | Bắt gói bằng tcpdump | tcpdump, capture filter BPF, lưu và đọc file pcap | 1.0 (thực hành quan sát gói) |
| c6-b3 | Phân tích gói với Wireshark | display filter, Follow TCP Stream, Statistics, tshark | 5.1 Khái niệm bảo mật (giao thức cleartext) |
| c6-b4 | Nmap: khám phá host và quét cổng | host discovery, SYN scan, UDP scan, -sV, lưu kết quả | 5.1 |
| c6-b5 | Tấn công lớp 2 và cách phòng thủ | ARP spoofing, MAC flooding, DHCP giả mạo: nhận diện trong pcap, chặn bằng c3-b6 | 5.1; 5.7 |
| c6-b6 | Tường lửa trên Kali và so sánh với ACL | nftables/iptables, stateful vs stateless, so sánh ACL, security group | 5.6 |
| c6-kt | 🧪 Kiểm tra tổng hợp Course 6 | lab tổng hợp c6-b1 → c6-b6, đạt từ 80% | 5.0 Security Fundamentals |
| c7-b1 | Mạng không dây (WLAN) | SSID, kênh, AP/WLC, WPA2/WPA3, cấu hình WLAN trong PT | 1.11 Nguyên lý không dây; 2.6–2.9; 5.9–5.10 |
| c7-b2 | WAN, VPN và mạng đám mây | kiến trúc WAN, IPsec VPN, VPC, ảo hoá mạng | 1.2; 1.12 Ảo hoá; 5.5 IPsec VPN |
| c7-b3 | Tự động hoá mạng | SDN, REST API, JSON, Ansible (khái niệm và ví dụ đọc hiểu) | 6.0 Automation and Programmability |
| c7-b4 | Xử lý sự cố mạng có phương pháp | đi từ tầng 1 lên tầng 7, chia đôi, tài liệu hoá | 1.4 Lỗi giao diện và cáp; 3.0 |
| c7-b5 | Dự án cuối: mạng an toàn cho công ty nhỏ | thiết kế, dựng, bảo mật và kiểm thử cả mạng trong PT + Kali | Tổng hợp 1.0–5.0 |
| c7-kt | 🧪 Kiểm tra tổng hợp Course 7 | lab tổng hợp c7-b1 → c7-b5, đạt từ 80% | Tổng hợp |

## Nhịp học gợi ý

- **5–6 giờ mỗi tuần** (3 buổi × 2 giờ): mỗi buổi một bài, xong một course trong khoảng 2–3 tuần.
- Mỗi buổi: đọc `bai-hoc.md` (40 phút) → làm `lab.md` trong Packet Tracer (60 phút) → nộp bài cho Antigravity chấm, điền Excel (20 phút).
- Bài nào tự tin ≤ 2: mở lại file `.pkt` của bài đó sau 1, 3 và 7 ngày, xoá cấu hình và tự gõ lại không nhìn tài liệu.
- Xong course: làm bài 🧪 kiểm tra tổng hợp (đạt từ 80%), rồi gõ `/danh-gia-course N` trong Claude Code.

## Muốn thi CCNA?

Giáo trình phủ phần lớn đề thi CCNA 200-301 nhưng **chưa đủ để đi thi**. Khi xong Course 5, nên học thêm khoá *CCNA: Introduction to Networks* trên [Cisco NetAcad / Skills for All](https://www.netacad.com) và làm đề luyện thi. Ở Course 6 trở đi, mục tiêu nghiêng về bảo mật.
