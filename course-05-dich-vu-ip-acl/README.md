# Course 5 · Dịch vụ IP & ACL

> Course thứ năm của giáo trình **Mạng máy tính cho Cybersecurity & CCNA**. Tổng thời lượng: **~15 giờ** (6 bài, mỗi bài có một lab trong Packet Tracer, và 1 bài kiểm tra tổng hợp).

## 🎯 Mục tiêu của course

Học xong course này, bạn có thể:

- Cấp địa chỉ tự động bằng **DHCP** trên router và trên máy chủ trung tâm qua **relay**, nhận ra dấu hiệu DHCP hỏng.
- Dựng **DNS** nội bộ (A, CNAME), tra tên bằng `nslookup`, `dig`; sao lưu cấu hình qua TFTP.
- Đưa cả công ty ra Internet bằng **PAT**, công bố máy chủ web bằng **static NAT**, và hiểu vì sao NAT không phải tường lửa.
- Lọc lưu lượng bằng **ACL standard** và **ACL extended**: wildcard, thứ tự dòng, deny ngầm, đặt đúng chỗ, đúng chiều; khoá đường quản trị VTY.
- Gom **giờ chuẩn** (NTP) và **log** (Syslog) về một máy chủ, đọc thiết bị bằng SNMP, kiểm soát CDP/LLDP.

## 🗺️ Mạng xuyên suốt course

Course 5 dùng lại trụ sở, chi nhánh 1 và ISP của Course 4, nhưng trụ sở giờ có **LAN thật** chia VLAN (router-on-a-stick, đã học ở c3-b4) và một dãy máy chủ. Mạng lớn dần qua từng bài.

```text
                                       R-ISP ── Web-Internet 203.0.113.10   (thêm ở c5-b3)
                                        │ 198.51.100.0/29
                                        │ G0/2 .2
 PC-CN1 ── SW-CN1 ── G0/1 [R-CN1] G0/0 ── G0/0 [R-HQ] G0/1 ══ trunk ══ SW-HQ
   (DHCP qua relay)  172.16.1.0/24   10.255.255.0/30      │
                                                           ├─ VLAN 10 KE-TOAN    10.10.10.0/24
                                                           ├─ VLAN 20 KINH-DOANH 10.10.20.0/24
                                                           ├─ VLAN 30 IT         10.10.30.0/24
                                                           ├─ VLAN 50 SERVER     10.10.50.0/24
                                                           │    DNS-SaoMai .11, Web-SaoMai .10, Log-SaoMai .12
                                                           ├─ VLAN 60 KHACH      10.10.60.0/24 (thêm ở c5-b5)
                                                           └─ VLAN 99 QUAN-TRI   10.10.99.0/24 (thêm ở c5-b6)
```

## 📚 Danh sách bài học

| # | Bài | Mã | Thời lượng | Kỹ năng chính | Học | Lab |
|---|---|---|---|---|---|---|
| 1 | DHCP | `c5-b1` | ~2 giờ | DHCP pool trên router, excluded-address, ip helper-address, DORA | [bai-hoc](bai-01-dhcp/bai-hoc.md) | [lab](bai-01-dhcp/lab.md) |
| 2 | DNS và các dịch vụ trong mạng | `c5-b2` | ~2 giờ | bản ghi A/CNAME, DNS server trong PT, nslookup, dig, TFTP | [bai-hoc](bai-02-dns/bai-hoc.md) | [lab](bai-02-dns/lab.md) |
| 3 | NAT và PAT | `c5-b3` | ~2,5 giờ | static NAT, PAT overload, inside/outside, show ip nat translations | [bai-hoc](bai-03-nat-pat/bai-hoc.md) | [lab](bai-03-nat-pat/lab.md) |
| 4 | ACL standard | `c5-b4` | ~2 giờ | wildcard mask, access-list, ip access-group, giới hạn VTY | [bai-hoc](bai-04-acl-standard/bai-hoc.md) | [lab](bai-04-acl-standard/lab.md) |
| 5 | ACL extended | `c5-b5` | ~2,5 giờ | lọc theo giao thức và cổng, named ACL, vị trí đặt ACL | [bai-hoc](bai-05-acl-extended/bai-hoc.md) | [lab](bai-05-acl-extended/lab.md) |
| 6 | Quản trị mạng: NTP, Syslog, SNMP, CDP/LLDP | `c5-b6` | ~2 giờ | ntp server, logging host, snmp-server, show cdp neighbors | [bai-hoc](bai-06-ntp-syslog-snmp/bai-hoc.md) | [lab](bai-06-ntp-syslog-snmp/lab.md) |

Học **theo thứ tự**: lab c5-b1 dựng mạng nền, mỗi lab sau mở lại file `.pkt` của lab trước và thêm một lớp dịch vụ.

> Cần nền: VLAN, trunk, router-on-a-stick, SSH (Course 3), static route (c4-b2), wildcard mask (c4-b3).

## 🚀 Cách bắt đầu

Với mỗi bài:

1. Đọc `bai-hoc.md`, mở Packet Tracer làm theo ví dụ (đừng chỉ đọc).
2. Làm `lab.md` cạnh bài học. Kẹt thì mở **💡 Gợi ý** từng nấc, hoặc hỏi AI kèm output `show ...`.
3. Lưu bằng chứng vào `bai-lam/<mã bài>/` theo mục **📤 Nộp bài** cuối lab. Mẹo copy output và chụp màn hình: [bai-lam/README.md](../bai-lam/README.md).
4. Mở Antigravity tại thư mục giáo trình, dán **Lời nhắc 1** trong [PROMPT-ANTIGRAVITY.md](../PROMPT-ANTIGRAVITY.md). Lab thường cần **100%**: chưa đạt thì sửa và nộp lại.
5. Trả lời AI: độ khó (1–5), mức tự tin (1–5), giờ học và chỗ vướng.

> 💡 Với ACL, luôn viết ra giấy **trước khi gõ**: lọc ai, tới đâu, giao thức gì, đặt ở cổng nào, chiều nào. Một ACL sai có thể khoá luôn chính bạn khỏi router.

## 🧪 Kiểm tra tổng hợp (`c5-kt`, ~2 giờ)

Học xong 6 bài thì làm bài kiểm tra tổng hợp trước khi đánh giá course:

1. Ôn nhanh: [kiem-tra-tong-hop/bai-hoc.md](kiem-tra-tong-hop/bai-hoc.md), bản đồ kiến thức và câu hỏi tự kiểm tra.
2. Làm lab: [kiem-tra-tong-hop/lab.md](kiem-tra-tong-hop/lab.md). Lần đầu đừng mở lại bài học, chỉ dùng `?` trong CLI.
3. Đạt từ **80%** là qua course. Mỗi tiêu chí ghi mã bài, tiêu chí nào chưa đạt thì ôn lại đúng bài đó.

## ✅ Khi xong course

1. Kiểm tra 7 dòng `c5-b1` → `c5-kt` trong Excel đã là **✅ Xong**, có điểm lab và ghi chú chỗ vướng.
2. Mở **Claude Code** tại thư mục giáo trình và gõ:

   ```text
   /danh-gia-course 5
   ```

3. AI đọc tiến độ, kết quả chấm và ghi chú của bạn, rồi chỉ ra điểm mạnh, chỗ cần ôn và cách học Course 6 hiệu quả hơn.

> 🎓 Xong Course 5 là bạn đã đi qua phần lớn đề CCNA 200-301 (mục 1.0–5.0). Đây là lúc tốt để làm thêm đề luyện thi (xem mục "Muốn thi CCNA?" trong [GIAO-TRINH.md](../GIAO-TRINH.md)).

➡️ **Course tiếp theo:** [Course 6 · Mạng cho cybersecurity trên Kali](../course-06-mang-cho-cybersecurity/README.md)
