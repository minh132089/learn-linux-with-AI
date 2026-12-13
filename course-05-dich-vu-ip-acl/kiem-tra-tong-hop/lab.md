# Lab c5-kt · Chi nhánh Cần Thơ

> 📖 Ôn tập trước khi làm: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** · Nộp bài vào `bai-lam/c5-kt/`

> **Tình huống:** *Sao Mai* mở **chi nhánh 3** ở Cần Thơ, có đường Internet riêng và một máy chủ hạ tầng **SRV-CN3** lo DHCP, DNS, giờ và log cho cả chi nhánh. Khối `172.16.3.0/24` đã được chia VLSM cho bốn mạng. Đồng nghiệp đã soạn sẵn ACL cho VTY và cho mạng khách, nhưng chưa kịp thử: bạn phải dán vào, kiểm thử, và sửa nếu sai. Sáng mai chi nhánh khai trương.

## Luật chơi

- Làm **sau khi** xong cả 6 bài của Course 5. Thời gian gợi ý: **90–120 phút**.
- Lần đầu **không mở lại bài học**. Chỉ dùng `?` trong CLI và output `show` của chính bạn.
- Đạt từ **80/100** là qua course.
- Mỗi nhiệm vụ có **tối đa một** gợi ý. Mở gợi ý thì tự hạ một bậc điểm "tự tin" khi báo Antigravity.

## Sơ đồ

```text
 PC-NV1    (VLAN 10) Fa0/1  ─┐
 PC-IT3    (VLAN 30) Fa0/2  ─┤
 PC-Khach3 (VLAN 60) Fa0/5  ─┼─ SW-CN3 Gi0/1 ══ trunk ══ G0/1 [R-CN3] G0/2 ─── G0/0 [R-ISP] G0/1 ─── Web-Internet
 SRV-CN3   (VLAN 50) Fa0/10 ─┘                                   .26  198.51.100.24/29  .25     .254   203.0.113.80
```

| Thiết bị | Cổng | IPv4 / prefix | Gateway, DNS | Ghi chú |
|---|---|---|---|---|
| R-CN3 (2911) | G0/1.10 | 172.16.3.1/25 | | VLAN 10 `NHAN-VIEN` |
| R-CN3 | G0/1.30 | 172.16.3.145/28 | | VLAN 30 `IT` |
| R-CN3 | G0/1.50 | 172.16.3.129/28 | | VLAN 50 `SERVER` |
| R-CN3 | G0/1.60 | 172.16.3.193/26 | | VLAN 60 `KHACH` |
| R-CN3 | G0/2 | 198.51.100.26/29 | default route → 198.51.100.25 | ra ISP |
| R-ISP (2911) | G0/0 | 198.51.100.25/29 | | không có tuyến tĩnh |
| R-ISP | G0/1 | 203.0.113.254/24 | | |
| Web-Internet (Server) | | 203.0.113.80/24 | gw 203.0.113.254 | |
| SRV-CN3 (Server) | | 172.16.3.130/28 | gw 172.16.3.129, DNS 172.16.3.130 | |
| PC-IT3 | | 172.16.3.150/28 (tĩnh) | gw 172.16.3.145, DNS 172.16.3.130 | |
| PC-NV1, PC-Khach3 | | DHCP | | |

## Yêu cầu

| Mục | Yêu cầu |
|---|---|
| SRV-CN3 · DHCP | Pool `NHANVIEN`: gw 172.16.3.1, DNS 172.16.3.130, bắt đầu 172.16.3.20, mask /25, tối đa 100. Pool `KHACH`: gw 172.16.3.193, DNS 172.16.3.130, bắt đầu 172.16.3.200, mask /26, tối đa 50 |
| SRV-CN3 · DNS | `portal.saomai.local` A 172.16.3.130; `cn3.saomai.local` CNAME `portal.saomai.local` |
| SRV-CN3 · khác | HTTP On (trang hiện `Portal CN3 noi bo`), NTP On, SYSLOG On |
| R-CN3 · DHCP | Relay cho mạng nhân viên và mạng khách |
| R-CN3 · NAT | PAT cho cả `172.16.3.0/24` bằng IP của G0/2 |
| R-CN3 · SSH | `enable secret SaoMai@Enable1`, `ip domain-name saomai.local`, user `admin` secret `SaoMai@Ssh3`, RSA 1024, SSH v2, `line vty 0 4` chỉ SSH, `login local` |
| R-CN3 · VTY | **Chỉ** mạng IT `172.16.3.144/28` được SSH |
| R-CN3 · khách | Khách chỉ được: DHCP, DNS tới SRV-CN3, HTTP/HTTPS ra Internet. Không gì khác tới `172.16.0.0/12` |
| R-CN3 · quản trị | NTP từ SRV-CN3, log có ngày giờ (msec), gửi log mức informational về SRV-CN3, tắt CDP trên G0/2 |

## Chuẩn bị

Tạo file mới, lưu `bai-lam/c5-kt/mang.pkt`. Phần switch đã có sẵn (Course 3), dán vào SW-CN3 ở chế độ `configure terminal`:

```text
hostname SW-CN3
vlan 10
 name NHAN-VIEN
vlan 30
 name IT
vlan 50
 name SERVER
vlan 60
 name KHACH
interface FastEthernet0/1
 switchport mode access
 switchport access vlan 10
interface FastEthernet0/2
 switchport mode access
 switchport access vlan 30
interface FastEthernet0/5
 switchport mode access
 switchport access vlan 60
interface FastEthernet0/10
 switchport mode access
 switchport access vlan 50
interface GigabitEthernet0/1
 switchport mode trunk
end
```

## Nhiệm vụ

### Nhiệm vụ 1 · Dựng mạng · [c5-b1]

Dựng sơ đồ, cấu hình 4 subinterface và G0/2 của R-CN3, R-ISP, Web-Internet, SRV-CN3, PC-IT3 theo bảng. Từ R-CN3 ping SRV-CN3 và `198.51.100.25` phải thành công.

### Nhiệm vụ 2 · Máy chủ hạ tầng · [c5-b1 + c5-b2]

Cấu hình DHCP, DNS, HTTP, NTP, SYSLOG trên SRV-CN3 theo bảng. Chụp danh sách pool DHCP → `srv-dhcp.png`, danh sách bản ghi DNS → `srv-dns.png`.

### Nhiệm vụ 3 · Relay và NAT · [c5-b1 + c5-b3]

Cấu hình DHCP relay, default route và PAT trên R-CN3. PC-NV1 lấy IP bằng DHCP.

<details><summary>💡 Gợi ý</summary>Relay đặt trên subinterface của mạng có máy xin DHCP. NAT: subinterface nào là inside, cổng nào là outside?</details>

### Nhiệm vụ 4 · ACL của đồng nghiệp · [c5-b4 + c5-b5]

Cấu hình SSH theo bảng. Rồi dán **đúng** đoạn đồng nghiệp đã soạn vào R-CN3 (`configure terminal`):

```text
access-list 5 remark Chi phong IT duoc SSH
access-list 5 permit 172.16.3.144 0.0.0.255
line vty 0 4
 access-class 5 in
ip access-list extended KHACH-CN3
 remark Khach chi duoc DHCP, DNS, web Internet
 permit tcp 172.16.3.192 0.0.0.63 any eq www
 permit tcp 172.16.3.192 0.0.0.63 any eq 443
 permit udp any any eq 67
 permit udp 172.16.3.192 0.0.0.63 host 172.16.3.130 eq domain
 deny ip 172.16.3.192 0.0.0.63 172.16.0.0 0.15.255.255
interface GigabitEthernet0/1.60
 ip access-group KHACH-CN3 out
end
```

Đoạn này có **3 lỗi** so với bảng yêu cầu. Kiểm thử (SSH từ PC-NV1 và PC-IT3, mọi thứ từ PC-Khach3), tìm và sửa từng lỗi. Ghi `loi-acl.md` dạng bảng: dòng sai | triệu chứng thấy khi thử | lệnh hoặc phép thử phát hiện | cách sửa.

<details><summary>💡 Gợi ý</summary>Ba câu hỏi cho ba lỗi: wildcard này thật sự khớp những địa chỉ nào? Dòng nào được xét trước dòng nào? Gói của khách đi <b>vào</b> hay <b>ra</b> router qua G0/1.60?</details>

### Nhiệm vụ 5 · Giờ, log và CDP · [c5-b6]

Cấu hình phần quản trị của R-CN3 theo bảng. Tạo vài sự kiện (vào/ra config, tắt/bật một loopback). Chụp bảng SYSLOG của SRV-CN3 → `srv-syslog.png`. `show ntp status` → `ntp.txt`.

### Nhiệm vụ 6 · Kiểm thử nghiệm thu · [c5-b3 + c5-b5]

Khi đã sửa hết lỗi, chạy và copy vào `kiem-thu.txt` (mỗi phần có tiêu đề):

- **PC-NV1**: `ipconfig /all`, `nslookup cn3.saomai.local`, `ping 203.0.113.80`, `ssh -l admin 172.16.3.1`
- **PC-IT3**: `ssh -l admin 172.16.3.145` (đăng nhập được thì gõ `exit`)
- **PC-Khach3**: `ipconfig /all`, `nslookup portal.saomai.local`, ping IP của PC-NV1, `ping 203.0.113.80`
- **R-CN3**: `show ip nat translations`, `show access-lists`

Trên trình duyệt PC-Khach3: mở `http://203.0.113.80` (phải được) → `khach-web.png`; mở `http://portal.saomai.local` (phải **không** được) → `khach-portal.png`.

### Nhiệm vụ 7 · Lưu và trả lời · [c5-b3 + c5-b4 + c5-b6]

Lưu cấu hình. `show running-config` của R-CN3 → `CN3-run.txt`.

Tạo `bai-lam/c5-kt/cau-hoi.md`:

1. Vì sao cần relay trên G0/1.10 và G0/1.60 nhưng không cần trên G0/1.30?
2. Khi PC-Khach3 duyệt `203.0.113.80`, Web-Internet thấy địa chỉ nguồn nào? Nhìn từ Internet, phân biệt được khách với nhân viên không? Muốn lần ra thì cần gì?
3. Khách thử SSH vào `172.16.3.193`. Bị chặn bởi những lớp nào?

## 📤 Nộp bài

Trong `bai-lam/c5-kt/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer |
| `srv-dhcp.png`, `srv-dns.png`, `srv-syslog.png` | Dịch vụ trên SRV-CN3 |
| `loi-acl.md` | 3 lỗi trong ACL của đồng nghiệp |
| `ntp.txt` | `show ntp status` của R-CN3 |
| `kiem-thu.txt`, `khach-web.png`, `khach-portal.png` | Kiểm thử nghiệm thu |
| `CN3-run.txt` | Cấu hình R-CN3 |
| `cau-hoi.md` | Trả lời 3 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | [c5-b1] Hai pool trên SRV-CN3 đúng gateway, DNS, IP bắt đầu, mask theo bảng | `srv-dhcp.png` | 8 |
| 2 | [c5-b1] `ip helper-address 172.16.3.130` trên G0/1.10 và G0/1.60; PC-NV1 nhận 172.16.3.20 trở lên, mask /25, gw .1, DNS .130 | `CN3-run.txt`, `kiem-thu.txt` | 10 |
| 3 | [c5-b1 + c5-b5] PC-Khach3 nhận 172.16.3.200 trở lên, mask /26, gw .193 khi `KHACH-CN3` đã áp đúng | `kiem-thu.txt` | 7 |
| 4 | [c5-b2] Có A `portal` và CNAME `cn3` → `portal.saomai.local`; PC-NV1 tra `cn3.saomai.local` ra 172.16.3.130 | `srv-dns.png`, `kiem-thu.txt` | 8 |
| 5 | [c5-b3] `access-list 1` bao 172.16.3.0/24; inside trên 4 subinterface, outside trên G0/2, PAT `overload` trên G0/2; bảng NAT có inside global 198.51.100.26; PC-NV1 ping 203.0.113.80 thành công | `CN3-run.txt`, `kiem-thu.txt` | 12 |
| 6 | [c5-b4] SSH đủ theo bảng; PC-IT3 vào được, PC-NV1 bị từ chối | `CN3-run.txt`, `kiem-thu.txt` | 8 |
| 7 | [c5-b4] Lỗi wildcard: `0.0.0.255` khớp cả /24 nên ai trong chi nhánh cũng SSH được; sửa thành `172.16.3.144 0.0.0.15` | `loi-acl.md`, `CN3-run.txt` | 8 |
| 8 | [c5-b4 + c5-b5] Lỗi thứ tự: dòng web `any` đứng trước dòng chặn 172.16.0.0/12 nên khách vào được portal; sửa để dòng chặn (và các dòng cho DHCP, DNS) đứng trước dòng web ra ngoài | `loi-acl.md`, `kiem-thu.txt` | 8 |
| 9 | [c5-b5] Lỗi chiều: `out` trên G0/1.60 xét gói đi tới khách nên chặn gần hết; sửa thành `in` | `loi-acl.md`, `CN3-run.txt` | 8 |
| 10 | [c5-b5] Sau khi sửa: khách tra DNS được, mở được web Internet, không mở được portal, không ping được PC-NV1 và Internet | `kiem-thu.txt`, `khach-*.png` | 8 |
| 11 | [c5-b6] R-CN3 có `ntp server 172.16.3.130`, `service timestamps log datetime msec`, gửi log tới 172.16.3.130, `no cdp enable` trên G0/2; NTP đồng bộ; SYSLOG có log của R-CN3 kèm ngày giờ | `CN3-run.txt`, `ntp.txt`, `srv-syslog.png` | 10 |
| 12 | [c5-b3 + c5-b4 + c5-b6] Câu 1: G0/1.30 dùng IP tĩnh, không có máy xin DHCP; câu 2: thấy 198.51.100.26, không phân biệt được, cần bảng/log NAT có giờ chuẩn; câu 3: `KHACH-CN3` (chặn 172.16.0.0/12) và ACL 5 trên VTY | `cau-hoi.md` | 5 |
| | **Tổng** | | **100** |

## Sau khi xong

1. Nhờ Antigravity chấm theo [PROMPT-ANTIGRAVITY.md](../../PROMPT-ANTIGRAVITY.md), điểm được ghi vào dòng `c5-kt` trong Excel.
2. **Dưới 80%**: xem tiêu chí chưa đạt, mỗi tiêu chí có nhãn mã bài (ví dụ `[c5-b4]`). Ôn lại đúng các bài đó, xoá cấu hình và làm lại bài kiểm tra.
3. **Từ 80% trở lên**: báo Antigravity độ khó, mức tự tin (nhớ trừ nếu đã mở gợi ý), giờ làm. Rồi mở Claude Code gõ `/danh-gia-course 5`.
