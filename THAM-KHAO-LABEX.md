# Đối chiếu với các khoá mạng trên LabEx

[LabEx](https://labex.io) có lab thực hành trên trình duyệt. Dùng để **luyện thêm** khi một bài trong giáo trình còn yếu (tự tin ≤ 2), không bắt buộc.

LabEx **không có** khoá Cisco/CCNA hay Packet Tracer, nên phần switching, routing trên thiết bị Cisco (Course 2–5) phải luyện bằng Packet Tracer trong giáo trình này. LabEx hợp nhất với phần lệnh mạng trên Linux và Course 6.

## Các khoá liên quan (tra ngày 13/12/2026)

| Khoá | Nội dung chính | Hợp với |
|---|---|---|
| CompTIA Network+ Training Labs | MAC/IP, IP tĩnh và động, netstat, ARP, subnet, ethtool, tcpdump, DNS (dig, nslookup, máy chủ DNS), SSH, HTTPS, SNMPv3, VLAN, bonding, IPv6, đường hầm 6to4 | Course 1, 2, 5, 6 |
| Nmap for Beginners | Cài đặt, chỉ định mục tiêu, SYN scan, UDP scan, phát hiện hệ điều hành và phiên bản, lưu kết quả | c6-b4 |
| Wireshark for Beginners | Bắt gói, capture filter, display filter, Follow TCP Stream, xuất gói, IPv6, tshark | c6-b2, c6-b3 |
| AWS VPC for Beginners | VPC, subnet, Internet gateway, security group, NAT, VPC endpoint, Network ACL | c5-b3 → c5-b5, c6-b6, c7-b2 |
| Cybersecurity Labs for Beginners | Nmap, Netcat, Wireshark | Course 6 |

LabEx còn có trang luyện miễn phí: *Nmap Practice*, *Wireshark Practice*, *Online Nmap*, *Online Wireshark*.

## Từng bài

| Mã | Bài | Lab LabEx nên luyện thêm |
|---|---|---|
| c1-b1 | Mạng máy tính là gì và Packet Tracer | Network+ › Identify MAC and IP Addresses |
| c1-b2 | Mô hình OSI và TCP/IP | Network+ › Analyze Ethernet Frames with tcpdump (xem trước); Wireshark for Beginners (giao diện) |
| c1-b3 | Cisco IOS CLI cơ bản | Không có (LabEx không có khoá Cisco) |
| c1-b4 | Ethernet, địa chỉ MAC và switch | Network+ › Identify MAC and IP Addresses; Configure Ethernet Interfaces with ethtool |
| c1-b5 | Địa chỉ IPv4 và default gateway | Network+ › Configure Static and Dynamic IP Addresses; Test IP Subnet Connectivity |
| c1-b6 | ARP, ICMP, ping và traceroute | Network+ › Explore Address Resolution with ARP; Explore IP Address Types and Reachability |
| c2-b1 | Nhị phân, subnet mask và CIDR | Network+ › Calculate IPv4 Subnets |
| c2-b2 | Chia subnet đều (FLSM) | Network+ › Calculate IPv4 Subnets; Test IP Subnet Connectivity |
| c2-b3 | VLSM và tổng hợp tuyến | Network+ › Calculate IPv4 Subnets |
| c2-b4 | Các loại địa chỉ IPv4 | Network+ › Explore IP Address Types and Reachability |
| c2-b5 | IPv6 cơ bản | Network+ › Configure and Verify IPv6 Addresses; Query IPv6 DNS Records |
| c3-b1 | Cấu hình switch cơ bản và SSH | Network+ › Secure Remote Access with SSH |
| c3-b2 | VLAN | Network+ › Create VLAN Interfaces |
| c3-b3 | Trunk 802.1Q | Network+ › Create VLAN Interfaces |
| c3-b4 | Định tuyến giữa các VLAN | – |
| c3-b5 | STP và EtherChannel | Network+ › Configure Link Aggregation with Bonding |
| c3-b6 | Bảo mật lớp 2 | – |
| c4-b1 | Router và bảng định tuyến | – |
| c4-b2 | Static route và default route | Network+ › Test IP Subnet Connectivity |
| c4-b3 | OSPF đơn vùng | – |
| c4-b4 | OSPF: DR/BDR, cost và passive-interface | – |
| c4-b5 | Định tuyến IPv6 và xử lý sự cố | Network+ › Configure a 6to4 Tunnel |
| c5-b1 | DHCP | Network+ › Configure Static and Dynamic IP Addresses |
| c5-b2 | DNS và các dịch vụ trong mạng | Network+ › Configure Local Hostname Resolution; Query DNS with dig and nslookup; Configure an Authoritative DNS Server |
| c5-b3 | NAT và PAT | AWS VPC › NAT Gateway cho subnet private (khái niệm) |
| c5-b4 | ACL standard | AWS VPC › Network ACL (khái niệm) |
| c5-b5 | ACL extended | AWS VPC › Security Group (khái niệm) |
| c5-b6 | Quản trị mạng: NTP, Syslog, SNMP, CDP/LLDP | Network+ › Configure Secure Monitoring with SNMPv3 |
| c6-b1 | TCP, UDP, cổng và lệnh mạng trên Kali | Network+ › Inspect Ports and Connections with netstat; Query DNS with dig and nslookup |
| c6-b2 | Bắt gói bằng tcpdump | Network+ › Analyze Ethernet Frames with tcpdump; Wireshark › Capture Filters |
| c6-b3 | Phân tích gói với Wireshark | Wireshark for Beginners (cả khoá) |
| c6-b4 | Nmap: khám phá host và quét cổng | Nmap for Beginners (cả khoá) |
| c6-b5 | Tấn công lớp 2 và cách phòng thủ | Cybersecurity Labs for Beginners (Wireshark) |
| c6-b6 | Tường lửa trên Kali và so sánh với ACL | AWS VPC › Security Group, Network ACL |
| c7-b1 | Mạng không dây (WLAN) | – |
| c7-b2 | WAN, VPN và mạng đám mây | AWS VPC for Beginners (cả khoá) |
| c7-b3 | Tự động hoá mạng | – |
| c7-b4 | Xử lý sự cố mạng có phương pháp | – |
| c7-b5 | Dự án cuối: mạng an toàn cho công ty nhỏ | – |
