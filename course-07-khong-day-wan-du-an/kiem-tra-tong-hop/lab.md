# Lab c7-kt · Chi nhánh 2 lên sóng

> 📖 Ôn tập: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** + Python 3 (Kali hoặc Windows) · Nộp bài vào `bai-lam/c7-kt/`

> **Tình huống:** *Sao Mai* mở **chi nhánh 2** ở Đà Nẵng (`172.16.2.0/24`). Ở đó chỉ có Internet và Wi-Fi, không có dây riêng về trụ sở. Một kỹ thuật viên địa phương đã gõ sẵn cấu hình cho router chi nhánh, nhưng nhân viên báo "có Wi-Fi mà không vào được web công ty". Bạn phải: dựng Wi-Fi chi nhánh, làm đầu đường hầm phía trụ sở, tìm và sửa lỗi trong cấu hình chi nhánh, đọc dữ liệu từ controller để báo cáo tình trạng thiết bị, và đánh giá rủi ro trước khi chi nhánh chính thức hoạt động.

## Luật chơi

- Làm sau khi xong cả 5 bài của Course 7. Thời gian gợi ý: **90–120 phút**.
- Lần đầu **không mở lại bài học**: chỉ dùng `?` trong CLI và `--help`.
- Đạt từ **80%** là qua course. Mỗi nhiệm vụ được mở **tối đa một** gợi ý; mở gợi ý thì tự hạ điểm "tự tin" khi báo Antigravity.
- Dữ liệu khác hẳn các lab đã làm: đọc kỹ bảng địa chỉ.

## Sơ đồ

```text
 Srv-HQ 10.10.40.10                                                       PC-CN2 (DHCP)     Laptop-CN2 (DHCP)
    │                                                                          │                ))) 
 G0/0 10.10.40.1                                                          SW-CN2 ── AP-CN2 (Port 0)
 [R-HQ] G0/1 203.0.113.10 ── 203.0.113.9 G0/0 [R-ISP] G0/1 198.51.100.9 ── 198.51.100.10 G0/1 [R-CN2] G0/0 172.16.2.1
    └──── Tunnel0 10.255.255.9 ═══════════ GRE ═══════════ 10.255.255.10 Tunnel0 ────┘
```

| Thiết bị | Mẫu | Cổng | IPv4 | Mask | Gateway |
|---|---|---|---|---|---|
| R-HQ | 2911 | G0/0 / G0/1 | 10.10.40.1 / 203.0.113.10 | /24, /30 | default → 203.0.113.9 |
| R-HQ | | Tunnel0 | 10.255.255.9 | 255.255.255.252 | |
| R-ISP | 2911 | G0/0 / G0/1 | 203.0.113.9 / 198.51.100.9 | /30, /30 | không có tuyến private |
| R-CN2 | 2911 | G0/1 / G0/0 | 198.51.100.10 / 172.16.2.1 | /30, /24 | default → 198.51.100.9 |
| R-CN2 | | Tunnel0 | 10.255.255.10 | 255.255.255.252 | |
| Srv-HQ | Server | Fa0 | 10.10.40.10 | 255.255.255.0 | 10.10.40.1; HTTP, DNS `web.saomai.local` → 10.10.40.10 |
| SW-CN2 | 2960-24TT | Gi0/1 → R-CN2 G0/0; Fa0/1 → PC-CN2; Fa0/2 → AP-CN2 | | | |
| AP-CN2 | AccessPoint-PT | SSID `SaoMai-CN2`, WPA2-PSK, AES, mật khẩu `SaoMai@CN2-2026`, kênh 6 | | | |
| Laptop-CN2 | Laptop + WPC300N | Wireless0 | DHCP 172.16.2.x | | |

## Chuẩn bị

Tạo file mới, lưu `bai-lam/c7-kt/mang.pkt`. Dựng đủ thiết bị và dây. Cấu hình R-ISP:

```text
hostname R-ISP
interface GigabitEthernet0/0
 ip address 203.0.113.9 255.255.255.252
 no shutdown
interface GigabitEthernet0/1
 ip address 198.51.100.9 255.255.255.252
 no shutdown
```

## Nhiệm vụ

### Nhiệm vụ 1 · Wi-Fi chi nhánh · [c7-b1]

Cấu hình AP-CN2 theo bảng, gắn card cho Laptop-CN2 và kết nối. Chụp Config › Port 1 của AP, lưu `ap-cn2.png`; chụp toàn sơ đồ (sau nhiệm vụ 4), lưu `so-do.png`.

### Nhiệm vụ 2 · Đầu đường hầm phía trụ sở · [c7-b2]

Tự cấu hình R-HQ: IP hai cổng, default route, `Tunnel0` về R-CN2 và một tuyến tĩnh đưa LAN chi nhánh 2 vào đường hầm. Lưu `show interfaces tunnel 0` và `show ip route` vào `R-HQ.txt`.

### Nhiệm vụ 3 · Cấu hình chi nhánh có lỗi · [c7-b2 + c7-b4]

Dán **nguyên văn** cấu hình kỹ thuật viên để lại vào R-CN2:

```text
hostname R-CN2
no ip domain-lookup
ip dhcp excluded-address 172.16.2.1 172.16.2.20
ip dhcp pool CN2
 network 172.16.2.0 255.255.255.0
 default-router 172.16.2.1
 dns-server 10.10.40.10
interface GigabitEthernet0/0
 description LAN-CN2
 ip address 172.16.2.1 255.255.255.0
 no shutdown
interface GigabitEthernet0/1
 description WAN-ISP
 ip address 198.51.100.10 255.255.255.252
 no shutdown
interface Tunnel0
 description GRE-ve-HQ
 ip address 10.255.255.10 255.255.255.252
 tunnel source GigabitEthernet0/0
 tunnel destination 203.0.113.9
ip route 0.0.0.0 0.0.0.0 198.51.100.9
ip route 10.10.40.0 255.255.255.0 198.51.100.9
```

Cấu hình này có **đúng 3 lỗi**. Kiểm tra từ Laptop-CN2 (`ipconfig /all`, `ping 10.10.40.10`, `tracert 10.10.40.10`) và trên R-CN2 trước khi sửa.

1. `loi-cn2.md`: với mỗi lỗi, ghi dòng sai, vì sao sai, hậu quả, dòng đúng.
2. `nhat-ky.md`: nhật ký xử lý 3 lỗi (triệu chứng · kiểm tra · nguyên nhân · sửa · kiểm lại · phương pháp), như c7-b4.
3. Sửa trên R-CN2 (xoá dòng sai bằng `no ...` nếu cần). Lưu `show running-config` và `show ip route` của R-CN2 vào `R-CN2-sau.txt`. Lưu `ipconfig /all` của Laptop-CN2 vào `laptop-cn2.txt`.

<details><summary>💡 Gợi ý</summary>Hai lỗi nằm trong <code>interface Tunnel0</code>, một lỗi nằm ở tuyến tĩnh. So từng dòng với bảng địa chỉ: IP nào là của R-HQ, IP nào là của R-ISP?</details>

### Nhiệm vụ 4 · Chứng minh · [c7-b2]

Từ Laptop-CN2: `tracert 10.10.40.10` và `nslookup web.saomai.local`, lưu `tracert.txt`. Mở trình duyệt `http://web.saomai.local`, chụp `web-cn2.png`.

### Nhiệm vụ 5 · Dữ liệu từ controller · [c7-b3]

Controller của Sao Mai trả lời một yêu cầu lấy danh sách thiết bị như sau. Lưu nguyên văn thành `thiet-bi.json`:

```json
{
  "version": "1.0",
  "response": [
    {"hostname": "R-HQ", "managementIp": "10.10.99.1", "role": "BORDER", "reachability": "Reachable", "upTimeDays": 120, "interfacesDown": 0},
    {"hostname": "R-CN1", "managementIp": "172.16.1.1", "role": "ACCESS", "reachability": "Reachable", "upTimeDays": 45, "interfacesDown": 1},
    {"hostname": "R-CN2", "managementIp": "172.16.2.1", "role": "ACCESS", "reachability": "Unreachable", "upTimeDays": null, "interfacesDown": null},
    {"hostname": "SW-HQ", "managementIp": "10.10.99.2", "role": "ACCESS", "reachability": "Reachable", "upTimeDays": 120, "interfacesDown": 3}
  ]
}
```

1. Tự viết `kiem-tra-tb.py` đọc file này và in hai dòng: thiết bị **không liên lạc được**, và thiết bị **có cổng down** kèm số cổng (bỏ qua giá trị `null`). Lưu output vào `thiet-bi.txt`.
2. `json-rest.md`: (a) kiểu JSON của `response`, của `upTimeDays` ở R-CN2, của phần tử đầu tiên trong `response`; (b) biểu thức Python lấy `managementIp` của SW-HQ; (c) ứng dụng lấy danh sách này bằng phương thức HTTP nào, mong đợi mã gì; thêm một thiết bị mới thì phương thức và mã gì; gửi sai token thì mã gì; (d) đây là northbound hay southbound API?

### Nhiệm vụ 6 · Kiểm thử và rủi ro · [c7-b5 + c7-b1 + c7-b2]

`rui-ro.md` gồm hai phần:

1. **Bảng kiểm thử** ít nhất 6 ca cho chi nhánh 2 (từ đâu · thử gì · mong đợi · thực tế · bằng chứng), trong đó ít nhất **2 ca phủ định** (phải thất bại), ví dụ laptop dùng sai mật khẩu Wi-Fi.
2. **Ít nhất 4 rủi ro còn lại** của chi nhánh 2 sau khi bạn sửa xong, mỗi rủi ro kèm đề xuất cụ thể (công nghệ, lệnh hoặc bài đã học).

### Nhiệm vụ 7 · Trả lời câu hỏi · [c7-b2]

Tạo `cau-hoi.md`:

1. Đường hầm bạn vừa làm có bảo vệ được dữ liệu trên đường qua R-ISP không? Cần thêm gì, gồm những thành phần nào (IKE, ESP...)?
2. Nhân viên chi nhánh 2 đi công tác, cần vào web công ty từ khách sạn: VPN kiểu nào? Khác đường hầm chi nhánh ở đâu?
3. Vì sao lúc tunnel còn sai đích, `show ip interface brief` trên R-CN2 vẫn có thể báo Tunnel0 `up/up`?

## 📤 Nộp bài

Trong `bai-lam/c7-kt/`:

| File | Nội dung |
|---|---|
| `mang.pkt`, `so-do.png`, `ap-cn2.png` | File Packet Tracer, sơ đồ, cấu hình AP |
| `R-HQ.txt` | Tunnel0 và bảng định tuyến của R-HQ |
| `loi-cn2.md`, `nhat-ky.md`, `R-CN2-sau.txt` | Ba lỗi, nhật ký, cấu hình R-CN2 sau khi sửa |
| `laptop-cn2.txt`, `tracert.txt`, `web-cn2.png` | Kiểm tra từ Laptop-CN2 |
| `thiet-bi.json`, `kiem-tra-tb.py`, `thiet-bi.txt`, `json-rest.md` | Phần dữ liệu controller |
| `rui-ro.md`, `cau-hoi.md` | Kiểm thử, rủi ro, câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | [c7-b1] AP-CN2 đúng SSID, WPA2-PSK, AES; Laptop-CN2 có đường sóng tới AP-CN2 | `ap-cn2.png`, `so-do.png` | 8 |
| 2 | [c7-b1 + c7-b4] Laptop-CN2 nhận 172.16.2.x (từ .21), gateway 172.16.2.1, DNS 10.10.40.10 | `laptop-cn2.txt` | 6 |
| 3 | [c7-b2] Tunnel0 R-HQ `up/up`, source 203.0.113.10 (G0/1), destination 198.51.100.10, `GRE/IP`; có `S 172.16.2.0/24 via 10.255.255.10` và default route | `R-HQ.txt` | 10 |
| 4 | [c7-b2 + c7-b4] Đúng 3 lỗi: `tunnel source` là cổng LAN G0/0 (phải G0/1); `tunnel destination 203.0.113.9` là IP của R-ISP (phải 203.0.113.10); tuyến 10.10.40.0/24 đi qua ISP (phải qua 10.255.255.9); mỗi lỗi có hậu quả | `loi-cn2.md` | 15 |
| 5 | [c7-b2 + c7-b4] R-CN2 sau sửa: source G0/1, destination 203.0.113.10, `S 10.10.40.0/24 via 10.255.255.9`, không còn tuyến 10.10.40.0 qua 198.51.100.9 | `R-CN2-sau.txt` | 8 |
| 6 | [c7-b2] tracert 3 chặng `172.16.2.1`, `10.255.255.9`, `10.10.40.10`; `nslookup` trả 10.10.40.10; trình duyệt mở được trang | `tracert.txt`, `web-cn2.png` | 10 |
| 7 | [c7-b3] (a) array, null, object; (b) `d["response"][3]["managementIp"]` (hoặc tìm theo hostname) | `json-rest.md` | 8 |
| 8 | [c7-b3] Script đọc file bằng `json`, in `R-CN2` không liên lạc được, `R-CN1 (1)` và `SW-HQ (3)` có cổng down, không lỗi khi gặp `null` | `kiem-tra-tb.py`, `thiet-bi.txt` | 8 |
| 9 | [c7-b3] (c) GET → 200; POST → 201; sai token → 401; (d) northbound | `json-rest.md` | 5 |
| 10 | [c7-b4] Nhật ký 3 dòng đủ cột, nêu phương pháp (ví dụ chia đôi từ Laptop, đi theo đường gói, so với bảng địa chỉ) | `nhat-ky.md` | 7 |
| 11 | [c7-b5 + c7-b1 + c7-b2] Ít nhất 6 ca kiểm thử có kết quả thật, 2 ca phủ định; ít nhất 4 rủi ro hợp lý (GRE chưa mã hoá → IPsec; PSK chung → WPA3/802.1X; chưa có ACL, SSH, port-security ở chi nhánh; một đường Internet duy nhất; chưa gửi log/NTP về trụ sở...) kèm đề xuất | `rui-ro.md` | 10 |
| 12 | [c7-b2] GRE không mã hoá, cần IPsec (IKE thoả thuận khoá, ESP mã hoá); remote access VPN cho từng người (IPsec hoặc TLS); up/up chỉ cần có tuyến tới destination | `cau-hoi.md` | 5 |
| | **Tổng** | | **100** |

## Sau khi xong

Antigravity ghi điểm vào dòng `c7-kt`. Dưới **80%**: xem các tiêu chí chưa đạt, ôn lại đúng bài có nhãn (ví dụ `[c7-b2]`), rồi làm lại. Đạt từ 80%: chạy `/danh-gia-course 7` trong Claude Code. Đây là bài kiểm tra cuối cùng của giáo trình: chúc mừng bạn! Xem gợi ý học tiếp ở [README của Course 7](../README.md).
