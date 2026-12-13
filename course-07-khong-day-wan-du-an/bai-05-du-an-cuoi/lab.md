# Lab c7-b5 · Dự án cuối: mạng Sao Mai từ A tới Z

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** (~4 giờ, nên chia 2–3 buổi) · Nộp bài vào `bai-lam/c7-b5/`

> **Tình huống:** *Sao Mai* chuyển trụ sở mới và mở chi nhánh 1. Ban giám đốc thuê bạn làm trọn gói: **thiết kế, dựng, bảo mật, kiểm thử** mạng cho cả hai nơi, và nộp một **báo cáo kỹ thuật** để họ quyết định có cần đầu tư thêm. Không có ai cho sẵn cấu hình: chỉ có yêu cầu dưới đây và mọi thứ bạn đã học từ Course 1.

## Sơ đồ

```text
                                                     Internet-Srv 198.51.100.10
                                                            │ G0/1 198.51.100.1/24
                                                         [R-ISP]
                                                            │ G0/0 203.0.113.1/29
                                                            │ G0/1 203.0.113.2/29 (NAT outside)
  SW-HQ (2960) Gi0/1 ══ trunk ══ G0/0 [R-HQ] G0/2 10.255.255.1/30 ── 10.255.255.2/30 G0/1 [R-CN1] G0/0 172.16.1.1/24 ── SW-CN1 ── PC-CN1
   Fa0/1  PC-KT        (VLAN 10)        subinterface .10 .20 .30 .40 .50 .99
   Fa0/6  PC-KD        (VLAN 20)
   Fa0/11 PC-IT        (VLAN 30)
   Fa0/16 Srv-SaoMai   (VLAN 40)
   Fa0/20 AP-Khach     (VLAN 50)  ))) Laptop-Khach
```

| VLAN | Tên | Mạng | Gateway (R-HQ) | Cổng SW-HQ |
|---|---|---|---|---|
| 10 | KETOAN | 10.10.10.0/24 | G0/0.10 10.10.10.1 | Fa0/1–5 |
| 20 | KINHDOANH | 10.10.20.0/24 | G0/0.20 10.10.20.1 | Fa0/6–10 |
| 30 | IT | 10.10.30.0/24 | G0/0.30 10.10.30.1 | Fa0/11–15 |
| 40 | SERVER | 10.10.40.0/24 | G0/0.40 10.10.40.1 | Fa0/16–19 |
| 50 | KHACH | 10.10.50.0/24 | G0/0.50 10.10.50.1 | Fa0/20 |
| 99 | QUANTRI | 10.10.99.0/24 | G0/0.99 10.10.99.1 | SVI của SW-HQ: 10.10.99.2 |
| 999 | BLACKHOLE | không có IP | | Fa0/21–24, Gi0/2; native VLAN của trunk |

| Máy | IP | Ghi chú |
|---|---|---|
| Srv-SaoMai | 10.10.40.10/24, gateway .1 | HTTP; DNS (`web.saomai.local` A 10.10.40.10); SYSLOG; NTP. Ra Internet bằng **static NAT** 203.0.113.5 |
| Internet-Srv | 198.51.100.10/24, gateway 198.51.100.1 | HTTP, giả làm một website ngoài Internet |
| PC-KT, PC-KD, PC-IT, Laptop-Khach | DHCP từ R-HQ (chừa .1–.20 mỗi mạng) | DNS 10.10.40.10 |
| PC-CN1 | DHCP từ R-CN1, mạng 172.16.1.0/24 (chừa .1–.20) | DNS 10.10.40.10 |

## Yêu cầu

**Định tuyến và dịch vụ**

- R1. Inter-VLAN bằng router-on-a-stick trên R-HQ (c3-b4).
- R2. OSPF area 0 giữa R-HQ và R-CN1, `passive-interface` trên mọi cổng/subinterface hướng người dùng; R-HQ có default route ra R-ISP và quảng bá nó vào OSPF (c4-b3, c4-b4). R-ISP **không** biết mạng private nào.
- R3. NAT trên R-HQ: PAT `overload` cho mọi máy nội bộ và chi nhánh; static NAT Srv-SaoMai ↔ 203.0.113.5 (c5-b3).

**Bảo mật**

- S1. Cấu hình nền trên mọi router và switch: hostname, `enable secret SaoMai@Enable1`, console `SaoMai@Con1` có `login` và `exec-timeout`, banner cảnh báo, `no ip domain-lookup` (c1-b3).
- S2. SSH v2 trên R-HQ, R-CN1, SW-HQ: `ip domain-name saomai.local`, user `admin` secret `SaoMai@Admin1`, RSA 1024 bit, VTY chỉ SSH, `login local` (c3-b1).
- S3. Chỉ VLAN 30 (IT) được vào VTY của R-HQ, R-CN1, SW-HQ: ACL standard `QUAN-TRI` + `access-class` (c5-b4).
- S4. Khách (VLAN 50) chỉ được: xin DHCP, hỏi DNS tới 10.10.40.10, ra Internet. **Không** vào bất kỳ mạng nội bộ nào (`10.0.0.0/8`, `172.16.0.0/12`). ACL extended tên `KHACH-VAO` (c5-b5, c7-b1).
- S5. Port-security trên Fa0/1, Fa0/6, Fa0/11, Fa0/16: `maximum 1`, `mac-address sticky`, `violation restrict` (c3-b6).
- S6. Cổng không dùng của SW-HQ: `shutdown` và VLAN 999; trunk Gi0/1: native VLAN 999, `nonegotiate` (c3-b3, c3-b6).
- S7. R-HQ và R-CN1 lấy giờ từ 10.10.40.10, gửi log về 10.10.40.10, log có thời gian tới mili giây (c5-b6).
- S8. Wi-Fi khách: AP-Khach SSID `SaoMai-Guest`, WPA2-PSK, AES, mật khẩu `SaoMai@Guest2026` (c7-b1).
- S9. Tắt CDP trên cổng R-HQ G0/1 (hướng ISP) (c5-b6).

## Chuẩn bị

Tạo file mới, lưu `bai-lam/c7-b5/mang.pkt`. Sau mỗi nhiệm vụ, **Save As** thêm một bản (`du-an-nv2.pkt`, `du-an-nv3.pkt`...) để quay lại khi cần. Đọc hết lab trước khi kéo thiết bị đầu tiên.

## Nhiệm vụ

### Nhiệm vụ 1: Thiết kế trên giấy

Tạo `bao-cao.md` theo khung ở mục 6 bài học. Điền trước phần 2 (bảng địa chỉ đầy đủ: mọi cổng router, SVI, máy IP tĩnh, dải DHCP) và phần 3 (ít nhất 5 quyết định thiết kế, mỗi cái "chọn gì, vì sao, phương án khác"). Ví dụ: vì sao router-on-a-stick thay cho switch lớp 3, vì sao ACL khách đặt ở G0/0.50 chiều `in`.

### Nhiệm vụ 2: Tầng 1–2

Dựng đủ thiết bị, nối đúng cổng. Cấu hình VLAN, cổng access, trunk, cổng không dùng (S6), SVI quản trị của SW-HQ và `ip default-gateway`. Kiểm tra bằng `show vlan brief`, `show interfaces trunk`.

### Nhiệm vụ 3: Tầng 3

Subinterface trên R-HQ (R1), IP các cổng WAN, OSPF và default route (R2). Từ PC-IT ping được gateway mọi VLAN và PC-CN1.

<details><summary>💡 Gợi ý</summary>R-CN1 phải thấy tuyến <code>O*E2 0.0.0.0/0</code>. Không có thì kiểm tra R-HQ đã có default route tĩnh <b>trước</b> khi <code>default-information originate</code> chưa.</details>

### Nhiệm vụ 4: Dịch vụ

DHCP (R-HQ cho VLAN 10, 20, 30, 50; R-CN1 cho chi nhánh), dịch vụ trên Srv-SaoMai và Internet-Srv, NAT/PAT (R3), NTP và Syslog (S7).

<details><summary>💡 Gợi ý</summary>Cổng nào là <code>ip nat inside</code>? Mọi subinterface của G0/0 <b>và</b> G0/2 (chi nhánh đi Internet qua trụ sở). Chỉ G0/1 là <code>outside</code>.</details>

### Nhiệm vụ 5: Bảo mật

Làm S1, S2, S3, S4, S5, S9. Sau mỗi yêu cầu, thử lại vài ping cũ để chắc không làm hỏng gì.

<details><summary>💡 Gợi ý</summary>ACL <code>KHACH-VAO</code>: thứ tự quyết định. DHCP và DNS phải được <code>permit</code> <b>trước</b> các dòng <code>deny</code> mạng nội bộ; dòng cuối cho ra mọi nơi khác.</details>

### Nhiệm vụ 6: Wi-Fi khách

Cấu hình AP-Khach (S8), gắn WPC300N cho Laptop-Khach, kết nối và nhận IP 10.10.50.x.

### Nhiệm vụ 7: Kiểm thử như người dùng và như kẻ tấn công

Chạy đủ 12 ca dưới, copy output vào `kiem-thu.txt` (mỗi ca một tiêu đề `== T1 ==`...), điền bảng kiểm thử trong phần 5 của `bao-cao.md` (mong đợi, thực tế, đạt/chưa). Ca nào **chưa đạt**: tìm lỗi theo c7-b4, sửa, chạy lại, ghi cả hai lần vào báo cáo.

| Ca | Từ | Thử | Mong đợi |
|---|---|---|---|
| T1 | PC-KT | `ipconfig /all` | 10.10.10.x, gateway .1, DNS 10.10.40.10 |
| T2 | PC-KT | Trình duyệt `http://web.saomai.local` (chụp `web-noi-bo.png`) | Mở được |
| T3 | PC-CN1 | `ipconfig`, `ping 10.10.40.10` | 172.16.1.x; ping được |
| T4 | PC-CN1 | `ping 198.51.100.10` | Được (PAT qua R-HQ) |
| T5 | Internet-Srv | Trình duyệt `http://203.0.113.5` (chụp `web-ngoai.png`) | Mở được trang Sao Mai |
| T6 | Laptop-Khach | `ipconfig`, `nslookup web.saomai.local`, `ping 198.51.100.10` | 10.10.50.x; phân giải được; ping được |
| T7 | Laptop-Khach | `ping` PC-KT, `10.10.40.10`, `172.16.1.1` | **Cả ba bị chặn** |
| T8 | PC-IT | `ssh -l admin 10.10.99.1` | Vào được |
| T9 | PC-KD | `ssh -l admin 10.10.99.1`, `telnet 10.10.99.1` | **Cả hai bị từ chối** |
| T10 | "Laptop-La" | Rút dây PC-KT, cắm một laptop mới vào Fa0/1, ping 10.10.10.1; xem `show port-security interface fa0/1` | **Bị chặn**, bộ đếm vi phạm tăng |
| T11 | R-HQ, Srv-SaoMai | `show ntp status`, `show clock`; tab SYSLOG của server (chụp `syslog.png`) | Đồng bộ giờ; có log từ R-HQ |
| T12 | Laptop-Khach | `telnet 10.10.50.1`, `ssh -l admin 10.10.50.1` | **Bị chặn** |

Sau T10: rút Laptop-La, cắm lại PC-KT, khôi phục cổng (xoá MAC sticky của laptop lạ nếu cần), ping lại để chứng minh PC-KT dùng được, ghi vào `kiem-thu.txt`.

### Nhiệm vụ 8: Thu bằng chứng và hoàn thiện báo cáo

Lưu output (gõ `terminal length 0` trước):

| File | Lệnh |
|---|---|
| `R-HQ-run.txt`, `R-CN1-run.txt`, `SW-HQ-run.txt` | `show running-config` |
| `SW-HQ-l2.txt` | `show vlan brief`, `show interfaces trunk`, `show port-security` |
| `R-HQ-l3.txt` | `show ip interface brief`, `show ip route`, `show ip ospf neighbor` |
| `R-CN1-route.txt` | `show ip route` |
| `R-HQ-dv.txt` | `show ip dhcp binding`, `show ip nat translations`, `show access-lists`, `show ip ssh` |

Hoàn thiện `bao-cao.md`: phần 4 (bảo mật đã áp dụng, mỗi dòng chống mối đe doạ nào), phần 6 (**ít nhất 4 rủi ro còn lại** kèm đề xuất), phần 7 (hạn chế của Packet Tracer, việc kiểm thử từ Kali được thay bằng gì).

## 🏆 Thử thách thêm (không chấm điểm)

1. Nối chi nhánh bằng đường hầm GRE qua R-ISP (c7-b2) thay cho dây riêng G0/2, chạy OSPF trong đường hầm.
2. Thêm Wi-Fi nhân viên `SaoMai-Staff` ở VLAN 20 qua một AP thứ hai, kênh khác AP-Khach.
3. Chạy script `kiem-tra-cong.py` (c7-b3) trên các file `show ip interface brief` của dự án.

## 📤 Nộp bài

Trong `bai-lam/c7-b5/`:

| File | Nội dung |
|---|---|
| `mang.pkt`, `so-do.png` | File Packet Tracer cuối cùng, ảnh toàn bộ sơ đồ |
| `bao-cao.md` | Báo cáo 7 phần |
| `kiem-thu.txt`, `web-noi-bo.png`, `web-ngoai.png`, `syslog.png` | Bằng chứng kiểm thử T1–T12 |
| `R-HQ-run.txt`, `R-CN1-run.txt`, `SW-HQ-run.txt` | Cấu hình đang chạy |
| `SW-HQ-l2.txt`, `R-HQ-l3.txt`, `R-CN1-route.txt`, `R-HQ-dv.txt` | Output kiểm tra |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Sơ đồ đủ thiết bị đúng tên; bảng địa chỉ trong báo cáo khớp `show` thật | `so-do.png`, `bao-cao.md`, `R-HQ-l3.txt` | 8 |
| 2 | VLAN 10, 20, 30, 40, 50, 99, 999 đúng tên, đúng cổng; trunk native 999, `nonegotiate`; cổng không dùng `shutdown` ở VLAN 999 | `SW-HQ-l2.txt`, `SW-HQ-run.txt` | 8 |
| 3 | Sáu subinterface `up/up` đúng IP; OSPF FULL với R-CN1; `passive-interface` đúng chỗ; R-CN1 có `O*E2 0.0.0.0/0` và các mạng 10.10.x | `R-HQ-l3.txt`, `R-CN1-route.txt`, `R-HQ-run.txt` | 10 |
| 4 | DHCP có binding ở VLAN 10, 20, 30, 50; PC-CN1 nhận 172.16.1.x (T1, T3, T6) | `R-HQ-dv.txt`, `kiem-thu.txt` | 6 |
| 5 | DNS và web nội bộ chạy bằng tên (T2) | `web-noi-bo.png`, `kiem-thu.txt` | 4 |
| 6 | Có bản dịch PAT và static `203.0.113.5` ↔ `10.10.40.10`; T4 và T5 đạt | `R-HQ-dv.txt`, `web-ngoai.png` | 8 |
| 7 | `KHACH-VAO` cho DHCP, DNS tới 10.10.40.10, chặn 10/8 và 172.16/12, cho phần còn lại; áp G0/0.50 chiều `in`; T6 đạt, T7 và T12 bị chặn | `R-HQ-run.txt`, `R-HQ-dv.txt`, `kiem-thu.txt` | 10 |
| 8 | SSH v2, VTY `transport input ssh` + `login local` + `access-class QUAN-TRI` trên ba thiết bị; T8 vào được, T9 bị từ chối | `*-run.txt`, `R-HQ-dv.txt`, `kiem-thu.txt` | 8 |
| 9 | Port-security đúng bốn cổng; T10 có vi phạm, sau đó PC-KT dùng lại được | `SW-HQ-l2.txt`, `kiem-thu.txt` | 6 |
| 10 | Cấu hình nền (S1) trên mọi thiết bị; `no cdp enable` trên G0/1 của R-HQ | `*-run.txt` | 5 |
| 11 | NTP đồng bộ (hoặc `show clock` lấy giờ từ NTP), `service timestamps log datetime msec`, server SYSLOG có log của router (T11) | `kiem-thu.txt`, `syslog.png`, `*-run.txt` | 5 |
| 12 | Wi-Fi khách WPA2-PSK, AES; Laptop-Khach có IP 10.10.50.x | `so-do.png`, `kiem-thu.txt` | 4 |
| 13 | Báo cáo có ít nhất 5 quyết định thiết kế có lý do, và bảng bảo mật nối mỗi biện pháp với mối đe doạ | `bao-cao.md` | 8 |
| 14 | Bảng kiểm thử đủ T1–T12 (mong đợi, thực tế, bằng chứng), có ca phủ định; ít nhất 4 rủi ro còn lại thực tế kèm đề xuất (ví dụ PSK chung cho khách, đường chi nhánh không mã hoá, R-HQ là điểm hỏng duy nhất, cổng AP không có port-security, chưa có IDS); có phần hạn chế môi trường | `bao-cao.md` | 10 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học (tổng các buổi) và chỗ vướng. Lưu kỹ `bao-cao.md`: đó là sản phẩm bạn có thể đưa vào hồ sơ xin việc (bỏ mật khẩu lab ra trước khi chia sẻ).
