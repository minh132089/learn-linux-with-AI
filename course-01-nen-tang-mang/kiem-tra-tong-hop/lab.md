# Lab c1-kt · Dựng chi nhánh Đà Nẵng

> 📖 Ôn tập: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** · Nộp bài vào `bai-lam/c1-kt/`

> **Tình huống:** *Sao Mai* mở **chi nhánh Đà Nẵng** gồm khu văn phòng và khu kho. Bạn là người duy nhất biết làm mạng. Sếp giao: dựng mạng hai khu, khoá thiết bị cẩn thận, chứng minh mọi máy thông nhau và vào được web nội bộ, rồi viết vài dòng giải thích cho người thay ca. Tiện thể, chi nhánh Hải Phòng gửi một cấu hình đang lỗi nhờ bạn xem giúp.

## Luật chơi

- Làm sau khi xong cả 6 bài của Course 1. Thời gian gợi ý: **90–120 phút**.
- Lần đầu **không mở lại bài học**, chỉ dùng `?` trong CLI và `ipconfig /?`, `tracert /?` trên PC.
- Mỗi nhiệm vụ có tối đa **một** gợi ý. Mở gợi ý thì khi báo Antigravity, tự hạ điểm "tự tin" một bậc.
- Đạt từ **80%** là qua course. Mỗi tiêu chí ghi mã bài: chưa đạt tiêu chí nào thì ôn lại đúng bài đó.

## Sơ đồ

```text
   Khu văn phòng 192.168.50.0/24                      Khu kho 192.168.60.0/24
 PC-VP1 .11 ─┐                                        ┌─ PC-Kho1 .11
 PC-VP2 .12 ─┼─ SW-VanPhong ── G0/0 [R-DaNang] G0/1 ── SW-Kho ─┴─ PC-Kho2 .12
 Web-DaNang .100 ─┘      Gi0/1                       Gi0/1
```

| Thiết bị | Mẫu | Cổng | IPv4 | Mask | Gateway |
|---|---|---|---|---|---|
| R-DaNang | 2911 | G0/0 | 192.168.50.1 | 255.255.255.0 | |
| R-DaNang | | G0/1 | 192.168.60.1 | 255.255.255.0 | |
| SW-VanPhong, SW-Kho | 2960-24TT | Gi0/1 nối router | | | |
| PC-VP1 | PC | | 192.168.50.11 | 255.255.255.0 | 192.168.50.1 |
| PC-VP2 | PC | | 192.168.50.12 | 255.255.255.0 | 192.168.50.1 |
| Web-DaNang | Server | | 192.168.50.100 | 255.255.255.0 | 192.168.50.1 |
| PC-Kho1 | PC | | 192.168.60.11 | 255.255.255.0 | 192.168.60.1 |
| PC-Kho2 | PC | | 192.168.60.12 | 255.255.255.0 | 192.168.60.1 |

Yêu cầu bảo mật cho **cả ba** thiết bị Cisco (router và hai switch):

| Mục | Giá trị |
|---|---|
| Hostname | như sơ đồ |
| Mật khẩu chế độ `#` (băm) | `DaNang@Enable1` |
| Mật khẩu console, có hỏi khi vào | `DaNang@Con1` |
| Console tự thoát sau 5 phút, không bị thông báo chen ngang | có |
| Mã hoá mật khẩu chữ thường, banner cảnh báo (không dấu), không tra DNS khi gõ sai | có |
| Đã lưu cấu hình | có |

## Nhiệm vụ

### Nhiệm vụ 1 · Dựng mạng · [c1-b1 + c1-b5]

Dựng đúng sơ đồ, đúng tên, đặt IP cho mọi máy. Lưu `bai-lam/c1-kt/mang.pkt`. Chụp sơ đồ khi mọi dây xanh, lưu `so-do.png`.

### Nhiệm vụ 2 · Router hai khu · [c1-b5]

Cấu hình hai cổng router (có `description`). Lưu output `show ip interface brief` vào `R-ip-int-br.txt` và `show ip route` vào `R-route.txt`.

<details><summary>💡 Gợi ý</summary>Dây router–switch đỏ: đọc cột Status trong <code>show ip interface brief</code>.</details>

### Nhiệm vụ 3 · Khoá thiết bị · [c1-b3]

Làm đủ bảng yêu cầu bảo mật trên router và hai switch, lưu cấu hình. Copy `show running-config` vào `R-run.txt`, `SW-VanPhong-run.txt`, `SW-Kho-run.txt`, và `show startup-config` của router vào `R-start.txt`.

<details><summary>💡 Gợi ý</summary>Sau khi xong, thoát hẳn khỏi CLI rồi bấm Enter: nếu không bị hỏi mật khẩu thì còn thiếu một lệnh dưới <code>line console 0</code>.</details>

### Nhiệm vụ 4 · Chứng minh thông mạng · [c1-b5 + c1-b6]

Từ **PC-Kho1**: ping PC-VP1, ping Web-DaNang, rồi `tracert 192.168.50.100`. Copy tất cả vào `ping.txt`.

### Nhiệm vụ 5 · Nhìn một yêu cầu web · [c1-b2]

Sang **Simulation**, filter **TCP** và **HTTP**. Từ PC-Kho2 mở trình duyệt `http://192.168.50.100`. Chụp:

- `pdu-http.png`: Outbound PDU Details của gói HTTP **tại PC-Kho2**, thấy các lớp header.
- `osi-router.png`: tab OSI Model của gói đó **tại R-DaNang**.

### Nhiệm vụ 6 · Bảng MAC khu văn phòng · [c1-b4 + c1-b6]

Về Realtime. Trên SW-VanPhong: `clear mac address-table dynamic`. Từ PC-VP1 ping PC-Kho1. Ngay sau đó `show mac address-table` trên SW-VanPhong, copy vào `SW-VanPhong-mac.txt`. Trên PC-VP1 chạy `ipconfig /all` và `arp -a`, copy vào `pc-vp1.txt`. Trên router chạy `show arp`, copy vào `R-arp.txt`.

### Nhiệm vụ 7 · Cấu hình lỗi của Hải Phòng · [c1-b3 + c1-b5 + c1-b6]

Chi nhánh Hải Phòng có một router và một PC. Họ báo: "PC không ra được mạng ngoài, ai cắm cáp console cũng vào được router". Đây là cấu hình họ gửi:

```text
hostname R-HaiPhong
enable password HaiPhong123
!
interface GigabitEthernet0/0
 description LAN-HaiPhong
 ip address 192.168.70.1 255.255.255.0
 shutdown
!
line con 0
 password HP@Con1
!
end
```

```text
PC-HP1:  IPv4 192.168.70.25   Mask 255.255.255.0   Gateway 192.168.70.254
```

Có **4 lỗi** (về kết nối và về bảo mật). Ghi vào `cau-hoi.md`: mỗi lỗi là gì, gây ra triệu chứng nào, sửa bằng lệnh hoặc thiết lập nào. (Không cần dựng trong Packet Tracer, nhưng dựng thử để kiểm chứng thì càng tốt.)

### Nhiệm vụ 8 · Giải thích cho người thay ca · [c1-b1 + c1-b2 + c1-b4 + c1-b6]

Trong `cau-hoi.md`, trả lời thêm:

1. Mạng Đà Nẵng có bao nhiêu **miền đụng độ**, bao nhiêu **miền quảng bá**? Giải thích.
2. Trong `SW-VanPhong-mac.txt`, ở cổng Gi0/1 bạn thấy MAC của ai: PC-Kho1 hay thiết bị khác? Vì sao? (So với `pc-vp1.txt` và `R-arp.txt`.)
3. Khi gói ping đi từ PC-VP1 sang PC-Kho1, **địa chỉ IP** và **địa chỉ MAC** trong gói thay đổi thế nào khi qua R-DaNang?
4. Theo `osi-router.png`, router xử lý tới tầng mấy? Khác switch ở đâu?

## 📤 Nộp bài

Trong `bai-lam/c1-kt/`:

| File | Nội dung |
|---|---|
| `mang.pkt`, `so-do.png` | File Packet Tracer và ảnh sơ đồ |
| `R-ip-int-br.txt`, `R-route.txt` | Cổng và bảng định tuyến của router |
| `R-run.txt`, `R-start.txt`, `SW-VanPhong-run.txt`, `SW-Kho-run.txt` | Cấu hình |
| `ping.txt` | Ping và tracert từ PC-Kho1 |
| `pdu-http.png`, `osi-router.png` | Ảnh Simulation |
| `SW-VanPhong-mac.txt`, `pc-vp1.txt`, `R-arp.txt` | Bảng MAC, MAC/ARP của PC-VP1, ARP của router |
| `cau-hoi.md` | Nhiệm vụ 7 và 8 |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | [c1-b1 + c1-b5] Sơ đồ đúng thiết bị, đúng tên, mọi dây xanh | `so-do.png` | 5 |
| 2 | [c1-b5] Hai cổng router đúng IP, `up / up`, có `description`; bảng định tuyến có `C` và `L` cho cả hai mạng | `R-ip-int-br.txt`, `R-route.txt`, `R-run.txt` | 10 |
| 3 | [c1-b3] Router đủ yêu cầu bảo mật: hostname, `enable secret`, console có `password` + `login` + `exec-timeout 5 0` + `logging synchronous`, `service password-encryption`, banner, `no ip domain-lookup` | `R-run.txt` | 10 |
| 4 | [c1-b3] Hai switch đủ các yêu cầu như trên | `SW-*-run.txt` | 10 |
| 5 | [c1-b3] Cấu hình router đã lưu: startup-config có các dòng bảo mật | `R-start.txt` | 5 |
| 6 | [c1-b5 + c1-b6] PC-Kho1 ping được PC-VP1 và Web-DaNang; tracert 2 chặng, chặng 1 là 192.168.60.1 | `ping.txt` | 10 |
| 7 | [c1-b2] PDU tại PC-Kho2 thấy Ethernet, IP, TCP, HTTP; OSI Model tại router có xử lý tầng 3 | `pdu-http.png`, `osi-router.png` | 10 |
| 8 | [c1-b4 + c1-b6] Bảng MAC có MAC của PC-VP1 ở cổng Fa0/x và MAC cổng G0/0 của router ở Gi0/1 (khớp `R-arp.txt`); `arp -a` của PC-VP1 có gateway, không có PC-Kho1 | `SW-VanPhong-mac.txt`, `pc-vp1.txt`, `R-arp.txt` | 10 |
| 9 | [c1-b3] Tìm đúng 2 lỗi bảo mật Hải Phòng: dùng `enable password` thay vì `enable secret`; console thiếu `login` | `cau-hoi.md` | 10 |
| 10 | [c1-b5 + c1-b6] Tìm đúng 2 lỗi kết nối Hải Phòng: cổng G0/0 đang `shutdown`; gateway PC sai (`.254` thay vì `.1`), kèm cách sửa | `cau-hoi.md` | 10 |
| 11 | [c1-b1 + c1-b4] 7 miền đụng độ (mỗi dây nối switch/router một miền), 2 miền quảng bá (router tách) | `cau-hoi.md` | 5 |
| 12 | [c1-b2 + c1-b6] Câu 2–4: thấy MAC của router vì ra mạng khác thì gửi tới gateway; IP giữ nguyên, MAC thay ở mỗi chặng; router xử lý tới tầng 3, switch tầng 2 | `cau-hoi.md` | 5 |
| | **Tổng** | | **100** |

## Sau khi xong

Antigravity ghi điểm vào dòng `c1-kt`. Dưới **80%**: ôn lại các bài có nhãn ở tiêu chí chưa đạt, rồi làm lại (có thể đổi IP sang `192.168.150.0/24` và `192.168.160.0/24` để không làm theo trí nhớ). Đạt: mở Claude Code tại thư mục giáo trình, gõ `/danh-gia-course 1`.
