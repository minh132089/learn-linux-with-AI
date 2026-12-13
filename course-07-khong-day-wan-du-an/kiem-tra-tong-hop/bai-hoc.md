# Course 7 · Ôn tập và kiểm tra tổng hợp

> **Course 7: Không dây, WAN, tự động hoá & dự án** · Mã bài: `c7-kt` · ⏱ ~2 giờ

Trang này giúp bạn ôn nhanh 5 bài của Course 7 trước bài kiểm tra cuối cùng của giáo trình: mở Wi-Fi và đường hầm cho chi nhánh mới, đọc dữ liệu từ API, sửa một cấu hình có lỗi và đánh giá rủi ro. Tự trả lời các câu hỏi bên dưới **trước khi** mở đáp án; câu nào sai, mở lại đúng bài có mã ghi ở đầu mục.

## 🗺️ Bản đồ kiến thức

### c7-b1 · Mạng không dây (WLAN)

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| Kênh 1, 6, 11 (2,4 GHz) | Ba kênh không chồng lấn cho các AP cạnh nhau |
| SSID, BSS, ESS | Tên mạng; một AP; nhiều AP cùng SSID cho roaming |
| Autonomous AP / Lightweight AP + WLC (CAPWAP UDP 5246/5247) | Hai kiến trúc Wi-Fi doanh nghiệp |
| WPA2-PSK (AES) / WPA3-SAE / Enterprise 802.1X + RADIUS | Chọn mức bảo mật Wi-Fi |
| AccessPoint-PT › Config › Port 1; Laptop + WPC300N | Cấu hình Wi-Fi trong Packet Tracer |
| Evil twin, rogue AP, deauth | Mối đe doạ Wi-Fi và cách phòng |

**Lỗi hay gặp:** quên thay module WPC300N; lệch kiểu bảo mật giữa AP và laptop; ACL mạng khách chặn luôn DHCP.

### c7-b2 · WAN, VPN và mạng đám mây

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| Leased line, MPLS, Internet + VPN, 4G/5G, SD-WAN | Các kiểu kết nối WAN |
| Site-to-site / remote access VPN; IKE, ESP, AH | VPN và các thành phần IPsec |
| `interface tunnel 0`, `tunnel source`, `tunnel destination` | Dựng đường hầm GRE |
| `ip route <LAN kia> <mask> <IP tunnel kia>` | Đưa LAN vào đường hầm |
| `show interfaces tunnel 0`, `tracert` | Kiểm tra đường hầm, thấy 3 chặng |
| VM, hypervisor, container, VRF; IaaS/PaaS/SaaS; VPC | Ảo hoá và cloud |

**Lỗi hay gặp:** `tunnel source` là cổng LAN; `tunnel destination` là IP của ISP; quên tuyến về; tưởng GRE có mã hoá.

### c7-b3 · Tự động hoá mạng

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| Data / control / management plane | Phân loại chức năng thiết bị |
| Controller, northbound / southbound API, overlay / underlay / fabric | Kiến trúc SDN |
| GET, POST, PUT/PATCH, DELETE; 200, 201, 204, 400, 401, 403, 404 | REST API |
| Object `{}`, array `[]`, chuỗi `""`, `true`/`false`, `null` | Đọc JSON |
| `python3 -m json.tool`, `json.load()`, `d["a"][0]["b"]` | Kiểm tra và đọc JSON bằng Python |
| Ansible (không agent, YAML), Terraform, Puppet, Chef | Công cụ quản lý cấu hình |

**Lỗi hay gặp:** JSON dùng nháy đơn, dư dấu phẩy; nhầm 401 với 403; mật khẩu viết thẳng trong playbook.

### c7-b4 · Xử lý sự cố mạng có phương pháp

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| Top-down, bottom-up, chia đôi, đi theo đường gói, so với chuẩn | Chọn phương pháp |
| `show interfaces` (CRC, late collision, duplex), `show interfaces status` | Lỗi tầng 1 |
| `show vlan brief`, `show interfaces trunk` | Lỗi tầng 2 |
| `ipconfig`, `show ip route`, `show ip ospf neighbor`, `tracert` | Lỗi tầng 3 |
| `show ip dhcp binding`, `nslookup`, `show access-lists` | Lỗi dịch vụ |
| Nhật ký: triệu chứng · kiểm tra · nguyên nhân · sửa · kiểm lại | Ghi tài liệu |

**Lỗi hay gặp:** sửa nhiều thứ một lúc; không kiểm lại nên bỏ sót lỗi bị che; quên `ipconfig /renew`.

### c7-b5 · Dự án cuối: mạng an toàn cho công ty nhỏ

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| Bảng "ai cần gì / không được gì" | Biến yêu cầu thành ACL và ca kiểm thử |
| Dựng theo lớp: 1 → 2 → 3 → dịch vụ → bảo mật → kiểm thử | Không để lỗi chồng lỗi |
| Danh sách bảo mật nền (enable secret, SSH, access-class, port-security...) | Không quên chỗ hở |
| Ca kiểm thử phủ định | Chứng minh bảo mật thật sự chặn được |
| Rủi ro còn lại | Cho người quản lý biết điều chưa an toàn |

**Lỗi hay gặp:** bật ACL quá sớm; chỉ kiểm chiều "được phép"; bảng địa chỉ trong báo cáo khác cấu hình thật.

## ✅ Tự hỏi mình trước khi làm

1. Chi nhánh có hai AP 2,4 GHz đặt gần nhau. Chọn kênh nào? Vì sao không chọn 1 và 3?
2. Vì sao WPA3-Personal chống được dò mật khẩu offline còn WPA2-PSK thì không?
3. Viết bốn lệnh trong `interface tunnel 0` của router chi nhánh, nếu IP WAN của nó là `198.51.100.10` (cổng G0/1) và IP WAN trụ sở là `203.0.113.10`.
4. Đường hầm GRE `up/up` nhưng ping qua không được. Kể hai nguyên nhân.
5. GRE và IPsec: cái nào mã hoá, cái nào mang được OSPF? Thực tế dùng thế nào?
6. API trả `401` khi bạn GET danh sách thiết bị. Nghĩa là gì, sửa thế nào?
7. Trong JSON `{"devices": [{"name": "R-HQ", "up": true}, {"name": "R-CN2", "up": false}]}`, viết biểu thức Python lấy tên thiết bị thứ hai.
8. Ansible chạy lần hai báo `ok` thay vì `changed`. Tính chất đó gọi là gì?
9. PC nhận IP đúng dải, ping gateway được, tracert tới máy chủ dừng ở gateway với "Destination host unreachable". Bạn xem gì tiếp?
10. Kể ba rủi ro còn lại hay gặp của một mạng văn phòng nhỏ dù đã làm đủ VLAN, ACL, SSH.

<details><summary>Đáp án</summary>

1. Hai trong ba kênh 1, 6, 11, ví dụ 1 và 6 (hoặc 1 và 11). Kênh 1 và 3 chồng lấn phổ tần, nhiễu lẫn nhau.
2. WPA3 dùng SAE: bắt được bắt tay cũng không có gì để thử mật khẩu offline. WPA2-PSK để lộ đủ dữ liệu trong bắt tay 4 bước để thử offline.
3. `description ...` (tuỳ), `ip address 10.255.255.x 255.255.255.252`, `tunnel source g0/1`, `tunnel destination 203.0.113.10`.
4. `tunnel destination` sai (đường hầm vẫn up vì có default route); thiếu tuyến tới LAN bên kia hoặc thiếu tuyến về; `tunnel source` sai cổng.
5. IPsec mã hoá; GRE mang được multicast nên chạy được OSPF. Thực tế dùng GRE over IPsec.
6. Chưa xác thực hoặc token sai/hết hạn. Lấy token mới, gửi kèm header `Authorization`.
7. `d["devices"][1]["name"]`.
8. Idempotent.
9. `show ip route` trên gateway: router đó thiếu tuyến tới mạng máy chủ (rồi kiểm tra router tiếp theo và tuyến về).
10. Ví dụ: Wi-Fi dùng chung một PSK; đường chi nhánh qua Internet không mã hoá; một router biên là điểm hỏng duy nhất; chưa có IDS/giám sát log; người dùng không được đào tạo về lừa đảo.

</details>

## 🧪 Bài lab kiểm tra

Làm [lab.md](lab.md): "Chi nhánh 2 lên sóng". Đạt từ **80%** là qua Course 7 và hoàn thành giáo trình; dưới 80% thì ôn lại các bài có nhãn ở tiêu chí chưa đạt rồi làm lại.
