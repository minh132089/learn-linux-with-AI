# Lab c5-b6 · Một chỗ để nhìn cả mạng

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** · Nộp bài vào `bai-lam/c5-b6/`

> **Tình huống:** Tuần trước ai đó sửa cấu hình R-CN1 lúc nửa đêm. Khi điều tra, *Sao Mai* mới phát hiện: log chỉ nằm trong bộ nhớ router (đã mất khi khởi động lại), và giờ của hai router lệch nhau 3 ngày. Sếp giao bạn: dựng máy chủ **Log-SaoMai** (giờ chuẩn + nhận log), cho mọi router đồng bộ giờ và gửi log về đó, cho phòng IT đọc thông tin router bằng SNMP, và ngừng "khai báo" thông tin thiết bị ra phía nhà mạng.

## Sơ đồ

Mạng của lab c5-b5, thêm máy chủ log và VLAN quản trị:

```text
                          Web-Internet ── R-ISP
                                            │ G0/0
                                            │        ← tắt CDP trên R-HQ G0/2
 PC-CN1 ── R-CN1 ──────── G0/0 R-HQ G0/2 ───┘
                               G0/1 ══ trunk ══ SW-HQ ─┬─ Fa0/12 Log-SaoMai 10.10.50.12 (VLAN 50)  ← mới
                                                       ├─ Fa0/3  PC-IT1 (MIB Browser)
                                                       └─ SVI VLAN 99: 10.10.99.2                  ← mới
```

| Thiết bị | Cổng | IPv4 | Mask | Gateway |
|---|---|---|---|---|
| Log-SaoMai (Server) | SW-HQ Fa0/12, VLAN 50 | 10.10.50.12 | 255.255.255.0 | 10.10.50.1 |
| R-HQ | G0/1.99 | 10.10.99.1 | 255.255.255.0 | VLAN 99 `QUAN-TRI` |
| SW-HQ | Vlan99 | 10.10.99.2 | 255.255.255.0 | `ip default-gateway 10.10.99.1` |

## Yêu cầu

| Mục | R-HQ | R-CN1 | SW-HQ |
|---|---|---|---|
| `ntp server 10.10.50.12` | có | có | nếu PT nhận lệnh |
| `clock timezone ICT 7` | nếu PT nhận lệnh | nếu PT nhận lệnh | |
| `service timestamps log datetime msec` | có | có | có |
| Gửi log tới 10.10.50.12, mức informational | có | có | nếu PT nhận lệnh |
| SNMP v2c chỉ đọc, community `SaoMai-RO` | có | | |
| CDP | tắt trên G0/2 | | |

Log-SaoMai: **Services › NTP** bật On; **Services › SYSLOG** bật On.

> `SaoMai-RO` là chuỗi lab. Ngoài đời community phải dài, ngẫu nhiên, và nên dùng SNMPv3.

## Chuẩn bị

Mở `bai-lam/c5-b5/mang.pkt`, **Save As** thành `bai-lam/c5-b6/mang.pkt`.

## Nhiệm vụ

### Nhiệm vụ 1: Máy chủ log và VLAN quản trị

Thêm Log-SaoMai, bật NTP và SYSLOG. Tạo VLAN 99 `QUAN-TRI` trên SW-HQ, subinterface G0/1.99 trên R-HQ, SVI `Vlan99` cho SW-HQ (ôn c3-b1). Từ R-CN1 và SW-HQ ping `10.10.50.12` phải thành công.

### Nhiệm vụ 2: Giờ chuẩn

Trên R-HQ và R-CN1, chạy `show clock` **trước** khi cấu hình, rồi cấu hình NTP và timestamps theo bảng. Bấm **Fast Forward Time** vài lần. Chạy `show clock` và `show ntp status` trên cả hai. Copy tất cả vào `ntp.txt`.

<details><summary>💡 Gợi ý</summary><code>show ntp status</code> chưa báo <code>synchronized</code>: kiểm tra router ping được Log-SaoMai không, dịch vụ NTP trên máy chủ đã On chưa, rồi chờ thêm (Fast Forward Time).</details>

### Nhiệm vụ 3: Log về một chỗ

Cấu hình gửi log trên R-HQ và R-CN1 theo bảng. Tạo sự kiện để có log:

1. Trên R-CN1: tạo `interface loopback 9`, rồi `shutdown`, `no shutdown` nó.
2. Trên R-HQ: vào `configure terminal` rồi `end`.

Chụp bảng log trong **Services › SYSLOG** của Log-SaoMai, thấy log của **cả hai** router, lưu `syslog.png`. Trên R-HQ chạy `show logging`, copy vào `logging.txt`.

<details><summary>💡 Gợi ý</summary>Bảng SYSLOG trống: router có đường tới 10.10.50.12 không? Đã có lệnh gửi log tới host đó chưa? Đã tạo sự kiện <b>sau</b> khi cấu hình chưa?</details>

### Nhiệm vụ 4: Log của chi nhánh đi đâu?

1. Trên R-CN1 đổi mức gửi log thành `warnings`. `shutdown`/`no shutdown` Loopback9 lần nữa. Xem bảng SYSLOG: có dòng mới của R-CN1 không?
2. Chạy `show logging` trên R-CN1.
3. Đổi lại mức `informational`, tạo sự kiện lần nữa, kiểm tra log mới đã về.

Copy output và ghi chú ngắn (thấy/không thấy log mới ở mỗi bước) vào `loi-trap.txt`.

### Nhiệm vụ 5: Đọc router bằng SNMP

Cấu hình SNMP trên R-HQ theo bảng. Trên PC-IT1: **Desktop › MIB Browser › Advanced**: địa chỉ `10.10.30.1`, community đọc `SaoMai-RO`, phiên bản v2. Trong cây MIB chọn `sysName` (thuộc nhánh *system*), chọn **GET**. Chụp kết quả thấy giá trị `R-HQ`, lưu `snmp.png`. Thử lại với community `public` và ghi lại kết quả vào `cau-hoi.md` (câu 5).

<details><summary>💡 Gợi ý</summary>OID của <code>sysName</code> là <code>.1.3.6.1.2.1.1.5.0</code>. Không có trả lời: xem lại chuỗi community (phân biệt hoa thường) và chữ <code>ro</code> ở cuối lệnh.</details>

### Nhiệm vụ 6: Ngừng khai báo với nhà mạng

1. R-HQ: `show cdp neighbors` và `show cdp neighbors detail`. R-ISP: `show cdp neighbors`. Copy vào `cdp-truoc.txt`.
2. Tắt CDP trên G0/2 của R-HQ (chỉ cổng đó). Chờ hết holdtime (Fast Forward Time).
3. R-ISP: `show cdp neighbors`. R-HQ: `show cdp neighbors`. Copy vào `cdp-sau.txt`.

### Nhiệm vụ 7: Lưu và trả lời

Lưu cấu hình. Copy `show running-config` của R-HQ vào `HQ-run.txt`, của R-CN1 vào `CN1-run.txt`.

Tạo `bai-lam/c5-b6/cau-hoi.md`:

1. Trước NTP, `show clock` của hai router ghi gì? Vì sao giờ lệch làm hỏng cuộc điều tra "ai sửa R-CN1 lúc nửa đêm"?
2. Trong `syslog.png`, log của R-HQ và R-CN1 đến từ địa chỉ IP nào? Vì sao R-CN1 không gửi bằng `172.16.1.1`?
3. Tìm một dòng `%LINEPROTO-5-UPDOWN` hoặc `%SYS-5-CONFIG_I`: mức độ là mấy, tên mức là gì? Vì sao `%SYS-5-CONFIG_I` đáng được theo dõi?
4. Nhiệm vụ 4: vì sao ở mức `warnings`, sự kiện cổng lên/xuống không về máy chủ?
5. Với community `public`, MIB Browser nhận được gì? Kẻ bắt gói giữa PC-IT1 và R-HQ nhìn thấy gì trong gói SNMPv2c? Nêu ba cách làm SNMP an toàn hơn.
6. `show cdp neighbors detail` cho kẻ xấu biết những gì về R-ISP? Vì sao bạn chỉ tắt CDP trên G0/2 mà không tắt toàn bộ (`no cdp run`)?

## 🏆 Thử thách thêm (không chấm điểm)

1. `lldp run` trên R-HQ và R-CN1, rồi `show lldp neighbors`. (Packet Tracer báo `Invalid input` thì bỏ qua.)
2. Xác thực NTP: `ntp authenticate`, `ntp authentication-key 1 md5 <khoá>`, `ntp trusted-key 1`, thêm `key 1` vào `ntp server` (máy chủ PT cũng phải bật xác thực cùng khoá).
3. Giới hạn SNMP chỉ cho phòng IT: `snmp-server community SaoMai-RO ro 5` (ACL 5 của c5-b4). Thử GET từ PC-KD1.

## 📤 Nộp bài

Trong `bai-lam/c5-b6/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer |
| `ntp.txt` | Giờ trước/sau và trạng thái NTP của hai router |
| `syslog.png`, `logging.txt` | Bảng log trên Log-SaoMai, `show logging` R-HQ |
| `loi-trap.txt` | Thử mức `warnings` trên R-CN1 |
| `snmp.png` | MIB Browser GET `sysName` |
| `cdp-truoc.txt`, `cdp-sau.txt` | CDP trước và sau khi tắt trên G0/2 |
| `HQ-run.txt`, `CN1-run.txt` | Cấu hình hai router |
| `cau-hoi.md` | Trả lời 6 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Cả hai router có `ntp server 10.10.50.12`, `service timestamps log datetime msec`, gửi log tới 10.10.50.12 (`logging host 10.10.50.12` hoặc `logging 10.10.50.12`) và `logging trap informational` | `HQ-run.txt`, `CN1-run.txt` | 15 |
| 2 | `show ntp status` trên cả hai báo đồng bộ với 10.10.50.12; giờ sau khi đồng bộ khác hẳn giờ trước | `ntp.txt` | 15 |
| 3 | Bảng SYSLOG có log của cả R-HQ và R-CN1, có ngày giờ, có sự kiện cổng lên/xuống hoặc `CONFIG_I` | `syslog.png` | 15 |
| 4 | `show logging` của R-HQ cho thấy đang gửi log tới 10.10.50.12 | `logging.txt` | 5 |
| 5 | Có `show logging` R-CN1 ở mức `warnings`, ghi chú không thấy log mới; sau khi đổi lại `informational` thì có log mới | `loi-trap.txt` | 10 |
| 6 | R-HQ có `snmp-server community SaoMai-RO RO`; MIB Browser GET `sysName` ra `R-HQ` | `HQ-run.txt`, `snmp.png` | 10 |
| 7 | Trước: R-HQ thấy SW-HQ, R-CN1, R-ISP, detail có IP và phiên bản; R-ISP thấy R-HQ. Sau: R-ISP không còn thấy R-HQ, R-HQ vẫn thấy SW-HQ và R-CN1; G0/2 có `no cdp enable` | `cdp-truoc.txt`, `cdp-sau.txt`, `HQ-run.txt` | 15 |
| 8 | Câu 1–6: giờ sai/khác nhau, không ghép được trình tự sự kiện; R-HQ gửi từ 10.10.50.1, R-CN1 từ 10.255.255.2 (IP cổng ra về phía máy chủ); mức 5 notifications, CONFIG_I cho biết có người vừa sửa cấu hình; `warnings` chỉ gửi 0–4; `public` không nhận được gì (timeout), gói v2c lộ community dạng chữ thường; SNMPv3, chỉ RO, ACL giới hạn máy hỏi (hoặc chuỗi mạnh); CDP lộ tên, model, IOS, IP, tắt ở cổng không tin cậy và giữ nội bộ để vận hành | `cau-hoi.md` | 15 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Xong bài này là xong 6 bài của Course 5: tiếp theo là [bài kiểm tra tổng hợp](../kiem-tra-tong-hop/bai-hoc.md).
