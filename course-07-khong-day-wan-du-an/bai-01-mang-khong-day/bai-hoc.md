# Bài 1 · Mạng không dây (WLAN)

> **Course 7: Không dây, WAN, tự động hoá & dự án** · Mã bài: `c7-b1` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Giải thích nguyên lý Wi-Fi: chuẩn 802.11, băng tần 2,4/5/6 GHz, **kênh không chồng lấn** 1, 6, 11, SSID, BSS và ESS.
- So sánh **AP tự quản** (autonomous) với **AP lightweight + WLC** (CAPWAP), và các chế độ AP.
- So sánh WEP, WPA, **WPA2**, **WPA3**; phân biệt **Personal (PSK)** với **Enterprise (802.1X/RADIUS)**.
- Nhận ra các mối đe doạ Wi-Fi: AP giả (evil twin, rogue AP), bẻ mật khẩu PSK, deauth, và cách phòng.
- Cấu hình trong Packet Tracer một mạng Wi-Fi nhân viên WPA2-PSK và một mạng khách tách riêng, bị ACL chặn vào LAN.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Sóng Wi-Fi đi xuyên tường, ra tới bãi xe và quán cà phê bên cạnh: ai trong tầm sóng cũng "cắm" được vào mạng của bạn mà không cần chạm vào ổ mạng nào. Một mật khẩu Wi-Fi yếu, một mạng khách không tách khỏi mạng nội bộ, hay một AP giả cùng tên với mạng công ty là những cửa vào phổ biến nhất của kẻ tấn công. Người làm bảo mật phải đánh giá được cấu hình Wi-Fi; kỹ sư mạng phải dựng được nó đúng ngay từ đầu.

- CCNA mục 1.11 (nguyên lý không dây), 2.6 (kiến trúc Wi-Fi của Cisco và chế độ AP), 2.7–2.9 (kết nối, truy cập quản trị và cấu hình WLAN trên WLC), 5.9 (WPA, WPA2, WPA3), 5.10 (cấu hình WLAN với WPA2 PSK trên giao diện đồ hoạ).

## 📘 Lý thuyết

### 1. Chuẩn 802.11

| Chuẩn | Tên thương mại | Băng tần | Tốc độ lý thuyết tối đa |
|---|---|---|---|
| 802.11b | | 2,4 GHz | 11 Mbps |
| 802.11g | | 2,4 GHz | 54 Mbps |
| 802.11n | Wi-Fi 4 | 2,4 và 5 GHz | 600 Mbps |
| 802.11ac | Wi-Fi 5 | 5 GHz | ~6,9 Gbps |
| 802.11ax | Wi-Fi 6 / 6E | 2,4, 5 (và 6 GHz với 6E) | ~9,6 Gbps |
| 802.11be | Wi-Fi 7 | 2,4, 5, 6 GHz | ~46 Gbps |

Wi-Fi là **bán song công** (half-duplex): trên một kênh, tại một thời điểm chỉ một thiết bị phát. Các máy tránh va chạm bằng **CSMA/CA** (nghe trước, chờ ngẫu nhiên, gói nào cũng cần ACK), khác Ethernet có dây dùng song công toàn phần (c1-b4).

### 2. Băng tần và kênh

- **2,4 GHz**: đi xa, xuyên tường tốt, nhưng đông đúc (lò vi sóng, Bluetooth cũng ở đây). Mỗi kênh rộng 22 MHz, các kênh cách nhau 5 MHz, nên chỉ có **3 kênh không chồng lấn: 1, 6, 11**. Hai AP cạnh nhau phải dùng hai kênh khác nhau trong ba kênh này.
- **5 GHz**: nhiều kênh 20 MHz không chồng lấn, gộp được thành 40/80/160 MHz cho nhanh; đi gần hơn.
- **6 GHz** (Wi-Fi 6E, 7): rất nhiều kênh sạch, chỉ thiết bị đời mới dùng được.

Cường độ tín hiệu đo bằng **dBm** (số âm, càng gần 0 càng mạnh): khoảng −30 dBm là rất mạnh, −67 dBm đủ tốt cho gọi thoại, dưới −80 dBm là chập chờn.

### 3. SSID, BSS, ESS

| Khái niệm | Nghĩa |
|---|---|
| **SSID** | Tên mạng người dùng nhìn thấy, ví dụ `SaoMai-Staff` |
| **BSSID** | MAC của sóng phát trên AP, định danh một BSS |
| **BSS** | Một AP và các máy nối vào nó |
| **ESS** | Nhiều AP cùng SSID, nối chung một mạng có dây: máy đi lại vẫn giữ kết nối (**roaming**) |
| **IBSS** (ad hoc) | Các máy nối thẳng với nhau, không có AP |

Một AP phát được nhiều SSID, mỗi SSID gắn với một VLAN (c3-b2). **Ẩn SSID không phải bảo mật**: tên vẫn lộ trong gói của máy đang kết nối.

### 4. AP tự quản, AP lightweight và WLC

| Kiến trúc | Cách chạy | Hợp với |
|---|---|---|
| **Autonomous AP** | Mỗi AP tự cấu hình riêng, cổng switch nối AP là **trunk** nếu có nhiều SSID/VLAN | Văn phòng nhỏ, 1–3 AP |
| **Lightweight AP + WLC** | AP chỉ lo sóng; **WLC** (Wireless LAN Controller) giữ cấu hình, xác thực, roaming cho mọi AP (*split-MAC*) | Doanh nghiệp nhiều AP |
| **Cloud-managed** | Quản trị qua cloud (ví dụ Meraki) | Nhiều chi nhánh, ít người IT |

AP lightweight nói chuyện với WLC qua **CAPWAP**: UDP **5246** (điều khiển, mã hoá DTLS) và **5247** (dữ liệu). Mọi SSID đi trong đường hầm CAPWAP, nên cổng switch nối AP lightweight (chế độ local) là **access**. Chế độ AP hay gặp: *local* (phục vụ người dùng), *FlexConnect* (chi nhánh, chuyển dữ liệu tại chỗ khi mất kết nối WLC), *monitor* (chỉ quét sóng, tìm AP lạ), *sniffer*, *bridge*.

WLC nối vào switch qua **cổng hệ thống phân phối** (distribution system port, thường là trunk, gộp được bằng LAG), có **interface quản trị** và các **dynamic interface** gắn mỗi WLAN vào một VLAN. Quản trị AP/WLC bằng console, SSH, HTTPS (tắt Telnet, HTTP), xác thực người quản trị qua RADIUS hoặc TACACS+.

### 5. Bảo mật Wi-Fi

| Chuẩn | Mã hoá | Đánh giá |
|---|---|---|
| Open | Không | Ai cũng đọc được (trừ khi dùng OWE "Enhanced Open" của WPA3) |
| WEP | RC4, IV 24 bit | **Bẻ được trong vài phút**, cấm dùng |
| WPA | TKIP | Bản vá tạm của WEP, đã lỗi thời |
| **WPA2** | **AES-CCMP** | Chuẩn phổ biến; PSK yếu thì bẻ được offline |
| **WPA3** | AES (GCMP-256 với 192-bit) | **SAE** thay cho PSK, bắt buộc PMF; chống dò mật khẩu offline |

Hai cách xác thực:

- **Personal (PSK)**: mọi người dùng chung một mật khẩu. Kẻ bắt được bắt tay 4 bước (4-way handshake) của WPA2-PSK có thể **thử mật khẩu offline** tới khi trúng: mật khẩu ngắn, dễ đoán thì rơi rất nhanh. WPA3-Personal dùng **SAE** nên không thử offline được.
- **Enterprise (802.1X)**: mỗi người một tài khoản. Ba vai: **supplicant** (máy người dùng), **authenticator** (AP hoặc WLC), **authentication server** (**RADIUS**). Nghỉ việc thì khoá đúng tài khoản đó, không phải đổi mật khẩu cả công ty.

### 6. Mối đe doạ và cách phòng

| Mối đe doạ | Cách làm | Phòng |
|---|---|---|
| **Evil twin** | AP giả cùng SSID, sóng mạnh hơn, dụ máy nối vào rồi đứng giữa | 802.1X kiểm chứng chỉ server, WIPS phát hiện AP lạ, cảnh giác người dùng |
| **Rogue AP** | Nhân viên tự cắm router Wi-Fi vào ổ mạng | Port-security, 802.1X trên cổng switch, AP chế độ monitor quét |
| Bẻ PSK | Bắt bắt tay 4 bước, thử mật khẩu offline | Mật khẩu dài, WPA3-SAE, hoặc Enterprise |
| Deauth | Gửi khung huỷ kết nối giả, buộc máy nối lại (để bắt bắt tay, hoặc làm tê liệt) | **PMF** (802.11w), bắt buộc trong WPA3 |
| Mạng khách đi vào LAN | Khách cùng mạng với nhân viên | SSID khách ở VLAN/mạng riêng, ACL chặn vào nội bộ (c5-b5) |

> ⚖️ Bắt bắt tay, phát deauth, dựng AP giả với mạng **không phải của bạn** là vi phạm pháp luật. Chỉ học khái niệm ở đây.

### 7. Cấu hình Wi-Fi trong Packet Tracer

**AP** (`AccessPoint-PT` trong *Network Devices › Wireless Devices*): là cầu nối, sóng phía *Port 1* nối thẳng ra cổng có dây *Port 0*. Bấm AP › tab **Config** › **Port 1**:

```text
Port Status      [x] On
SSID             SaoMai-Staff
Channel          1                (2,4 GHz; nếu bản PT của bạn có ô này)
Authentication   ( ) Disabled ( ) WEP ( ) WPA-PSK (•) WPA2-PSK ( ) WPA2 ...
PSK Pass Phrase  SaoMai@Staff2026
Encryption Type  AES
```

**Laptop**: mặc định có card có dây. Tab **Physical**: bấm nút nguồn tắt máy, kéo module có dây ra, kéo module **WPC300N** vào ô trống, bật lại. Sau đó tab **Config › Wireless0** (hoặc **Desktop › PC Wireless › Connect**) nhập đúng SSID, WPA2-PSK, mật khẩu, AES. Nối được thì trên sơ đồ có các đường sóng từ laptop tới AP. IP lấy bằng DHCP (c5-b1) như máy có dây.

**Mạng khách**: AP thứ hai với SSID `SaoMai-Guest`, mật khẩu khác, kênh khác (6 hoặc 11), nối vào **cổng router khác** (mạng khác). Trên router, ACL extended (c5-b5) chặn mạng khách đi vào mạng nội bộ, chỉ cho ra ngoài.

`Home Router` (WRT300N) cũng phát Wi-Fi, cấu hình qua tab **GUI** giống router gia đình. `WLC-2504` + `LAP-PT` mô phỏng kiến trúc có controller, cấu hình qua trình duyệt web: khó hơn, để ở phần thử thách.

### 8. Tạo WLAN trên giao diện WLC (đề CCNA hay hỏi)

Trên WLC (giao diện web), tạo một WLAN gồm: **WLAN ID**, **Profile name**, **SSID**; tab **General** chọn **interface/VLAN** cho WLAN và bật *Enabled*; tab **Security › Layer 2** chọn **WPA2 + AES**, **PSK** (hoặc 802.1X với RADIUS); tab **QoS** chọn hồ sơ: *Platinum* (thoại), *Gold* (video), *Silver* (mặc định), *Bronze* (nền, ví dụ mạng khách); tab **Advanced** có tuỳ chọn như thời gian phiên, FlexConnect.

## 🧾 Bảng lệnh tóm tắt

| Việc | Ở đâu | Cách làm |
|---|---|---|
| Đặt SSID, WPA2-PSK, AES, kênh | AccessPoint-PT | Config › Port 1 |
| Gắn card Wi-Fi cho laptop | Laptop | Physical: tắt nguồn, thay module **WPC300N**, bật lại |
| Kết nối Wi-Fi | Laptop | Config › Wireless0, hoặc Desktop › PC Wireless |
| Cấp IP cho máy Wi-Fi | Router | `ip dhcp pool` (c5-b1) |
| Chặn khách vào LAN | Router | `ip access-list extended ...`, `ip access-group ... in` (c5-b5) |
| Xem Wi-Fi đang dùng trên Windows thật | PowerShell | `netsh wlan show interfaces` |

## ⚠️ Lỗi hay gặp

- **Laptop không thấy mạng**: quên thay module WPC300N, hoặc quên bật lại nguồn sau khi thay.
- **Thấy mạng mà không nối được**: sai mật khẩu, hoặc lệch kiểu bảo mật (AP WPA2-PSK/AES, laptop chọn WPA-PSK/TKIP).
- **Nối Wi-Fi rồi mà IP là `169.254.x.x`**: AP chỉ là cầu nối, DHCP nằm ở router; kiểm tra pool, cổng router và dây từ AP về.
- **Hai AP cạnh nhau cùng kênh, hoặc dùng kênh 3, 8**: nhiễu lẫn nhau. Ở 2,4 GHz chỉ dùng 1, 6, 11.
- **ACL mạng khách chặn luôn DHCP**: dòng `permit` chỉ khớp nguồn `10.10.50.0` thì gói DHCP Discover (nguồn `0.0.0.0`) rơi vào `deny` ngầm. Thêm dòng cho DHCP (`permit udp any any eq bootps`) lên đầu.
- **Tưởng ẩn SSID hay lọc MAC là bảo mật**: SSID vẫn lộ khi có máy kết nối, MAC giả được (c1-b4).

## ✅ Tự kiểm tra nhanh

1. Văn phòng có ba AP 2,4 GHz đặt cạnh nhau. Chọn kênh nào cho mỗi AP?
2. WPA2-Personal và WPA3-Personal khác nhau ở điểm nào khiến WPA3 chống được dò mật khẩu offline?
3. Trong 802.1X, AP đóng vai gì, RADIUS đóng vai gì?
4. AP lightweight nói chuyện với WLC bằng giao thức nào, cổng nào?
5. Một nhân viên tự cắm router Wi-Fi mua ở chợ vào ổ mạng phòng họp. Đó là mối đe doạ gì, phòng thế nào?

<details><summary>Đáp án</summary>

1. 1, 6, 11: ba kênh không chồng lấn.
2. WPA3 dùng SAE thay cho PSK: kẻ bắt được bắt tay không có dữ liệu để thử mật khẩu offline, mỗi lần đoán phải tương tác với AP.
3. AP (hoặc WLC) là authenticator, chuyển yêu cầu; RADIUS là authentication server, quyết định cho hay không.
4. CAPWAP, UDP 5246 (điều khiển) và 5247 (dữ liệu).
5. Rogue AP: mở cửa sau vào LAN. Phòng bằng port-security hoặc 802.1X trên cổng switch, AP chế độ monitor quét AP lạ, quy định rõ cho nhân viên.

</details>

## 🔗 Tham khảo thêm

- LabEx: chưa có lab Wi-Fi phù hợp; luyện bằng Packet Tracer.
- CCNA 200-301: mục 1.11, 2.6–2.9, 5.9, 5.10.
- Cisco NetAcad: khoá *Switching, Routing, and Wireless Essentials*, chương WLAN Concepts và WLAN Configuration.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
