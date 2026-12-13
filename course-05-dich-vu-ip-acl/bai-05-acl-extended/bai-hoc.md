# Bài 5 · ACL extended

> **Course 5: Dịch vụ IP & ACL** · Mã bài: `c5-b5` · ⏱ ~2,5 giờ · Độ khó: ★★★★☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Viết ACL extended lọc theo **giao thức**, **IP nguồn**, **IP đích** và **cổng** (`eq 80`, `eq 443`, `eq 53`, `eq 22`...).
- Dùng **named ACL** và sửa ACL theo **số thứ tự dòng**: chèn, xoá một dòng mà không gõ lại cả danh sách.
- Đặt ACL extended **gần nguồn**, chọn đúng chiều `in`/`out`.
- Hiểu từ khoá `established` và giới hạn của ACL không trạng thái (stateless).
- Viết chính sách "khách chỉ được web + DNS" và "chặn ping từ Internet".

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

ACL standard chỉ hỏi "ai gửi". ACL extended hỏi đủ năm câu: **ai gửi, gửi cho ai, giao thức gì, cổng nguồn, cổng đích**. Đó là ngôn ngữ của mọi tường lửa: luật "cho mạng khách ra web, chặn vào mạng nội bộ" là chuẩn ở mọi văn phòng, quán cà phê, khách sạn. Câu c5-b3 còn bỏ ngỏ: static NAT mở **mọi cổng** của Web-SaoMai ra Internet. ACL extended đóng lại, chỉ chừa cổng 80. Security group của AWS và nftables (c6-b6) dùng cùng tư duy, chỉ khác cú pháp.

- CCNA mục 5.6 (cấu hình và kiểm tra ACL).

## 📘 Lý thuyết

### 1. Cú pháp

```text
permit|deny <giao thức> <nguồn> <wildcard> [cổng nguồn] <đích> <wildcard> [cổng đích] [tuỳ chọn]
```

| Phần | Ví dụ |
|---|---|
| Giao thức | `ip` (mọi thứ), `tcp`, `udp`, `icmp` |
| Nguồn / đích | `10.10.60.0 0.0.0.255`, `host 10.10.50.10`, `any` |
| So cổng | `eq 80`, `neq 23`, `lt 1024`, `gt 1023`, `range 20 21` |
| Tuỳ chọn | `echo`, `echo-reply` (với icmp), `established` (với tcp) |

Cổng hay gặp (đã gặp ở c1-b2 và c5-b2):

| Dịch vụ | Giao thức / cổng | Từ khoá IOS |
|---|---|---|
| HTTP | TCP 80 | `www` |
| HTTPS | TCP 443 | `443` |
| DNS | UDP 53 (và TCP 53) | `domain` |
| SSH / Telnet | TCP 22 / 23 | `22` / `telnet` |
| FTP | TCP 21 (+20) | `ftp` |
| DHCP | UDP 67 (server), 68 (client) | `67`, `68` (hoặc `bootps`, `bootpc`) |
| TFTP / SNMP / Syslog / NTP | UDP 69 / 161 / 514 / 123 | |

**Cổng nằm sau địa chỉ mà nó thuộc về.** `permit tcp any host 10.10.50.10 eq 80` = tới cổng **đích** 80. Viết `permit tcp any eq 80 host 10.10.50.10` là cổng **nguồn** 80: sai ý hoàn toàn.

Ví dụ:

```text
permit tcp 10.10.60.0 0.0.0.255 any eq 80                     ← khách duyệt web
permit udp 10.10.60.0 0.0.0.255 host 10.10.50.11 eq 53        ← khách hỏi DNS nội bộ
deny   ip  10.10.60.0 0.0.0.255 10.0.0.0 0.255.255.255        ← khách không vào mạng 10.x
deny   icmp any any echo                                      ← chặn ping (echo request)
```

### 2. Named ACL và số thứ tự dòng

```text
R-HQ(config)# ip access-list extended KHACH-IN
R-HQ(config-ext-nacl)# remark Mang khach: chi DHCP, DNS, web
R-HQ(config-ext-nacl)# permit udp any any eq 67
R-HQ(config-ext-nacl)# permit udp 10.10.60.0 0.0.0.255 host 10.10.50.11 eq 53
R-HQ(config-ext-nacl)# deny ip 10.10.60.0 0.0.0.255 10.0.0.0 0.255.255.255
...
```

IOS tự đánh số 10, 20, 30... Sửa từng dòng mà không đụng phần còn lại:

```text
R-HQ(config)# ip access-list extended KHACH-IN
R-HQ(config-ext-nacl)# 25 permit icmp 10.10.60.0 0.0.0.255 host 10.10.60.1 echo   ← chèn giữa 20 và 30
R-HQ(config-ext-nacl)# no 50                                                     ← xoá đúng dòng 50
```

```text
R-HQ# show access-lists KHACH-IN
Extended IP access list KHACH-IN
    10 permit udp any any eq bootps (3 match(es))
    20 permit udp 10.10.60.0 0.0.0.255 host 10.10.50.11 eq domain (6 match(es))
    25 permit icmp 10.10.60.0 0.0.0.255 host 10.10.60.1 echo
    30 deny ip 10.10.60.0 0.0.0.255 10.0.0.0 0.255.255.255 (4 match(es))
```

IOS có thể hiện tên thay số cổng (`bootps`, `domain`, `www`). Với ACL số kiểu cũ (100–199), `no access-list 101 ...` xoá **cả** ACL; named ACL an toàn hơn nhiều.

### 3. Đặt ACL extended ở đâu

ACL extended biết **cả đích**, nên đặt **gần nguồn**: gói bị bỏ sớm, không tốn đường truyền đi xa rồi mới bị chặn.

```text
Mạng khách (VLAN 60) ──► G0/1.60 [R-HQ] ──► mọi nơi
                         ^ đặt KHACH-IN chiều IN ở đây
```

Chọn chiều bằng cách đứng **trong router** nhìn ra: gói từ khách **đi vào** router qua G0/1.60 → `in`.

Chú ý:

- ACL `in` trên một cổng cũng lọc gói gửi **tới chính router** (DHCP, ping gateway, SSH). Quên cho DHCP là khách không nhận được IP.
- ACL `in` trên cổng outside (G0/2) xét gói **trước** khi NAT đổi địa chỉ: đích là địa chỉ công cộng (`198.51.100.5`), không phải `10.10.50.10`.

### 4. Không trạng thái và `established`

ACL Cisco là **stateless**: mỗi gói được xét riêng, ACL không nhớ "gói này là trả lời cho kết nối tôi đã cho ra". Vì vậy ACL chiều **vào** từ Internet phải tự cho phép gói trả lời.

```text
permit tcp any any established        ← khớp gói TCP có cờ ACK hoặc RST
```

`established` cho qua gói TCP "đang giữa cuộc nói chuyện" (có ACK), chặn gói mở kết nối mới (chỉ SYN). Nó chỉ đúng với TCP, và kẻ xấu vẫn tự đặt cờ ACK được. Tường lửa **stateful** (nftables ở c6-b6, tường lửa thật) nhớ từng kết nối nên an toàn hơn.

### 5. ICMP: chặn cái gì

| Loại | Nghĩa | Thường làm |
|---|---|---|
| `echo` | Yêu cầu ping | Chặn từ Internet vào (giảm trinh sát) |
| `echo-reply` | Trả lời ping | Cho vào, để nhân viên ping ra được |
| `unreachable`, `time-exceeded` | Báo lỗi, traceroute | Thường cho vào, chặn hết gây khó chẩn đoán |

`deny icmp any any echo` chặn người ngoài ping vào mà không làm hỏng ping từ trong ra.

### 6. Ví dụ chính sách cho đường Internet

Static NAT của c5-b3 mở mọi cổng của Web-SaoMai. ACL vào trên G0/2:

```text
ip access-list extended TU-INTERNET
 remark Chi mo web cong khai
 permit tcp any host 198.51.100.5 eq www
 deny   ip  any host 198.51.100.5
 deny   icmp any any echo
 permit ip any any
```

Đọc từ trên xuống: web vào `198.51.100.5` được; mọi thứ khác vào `198.51.100.5` (ping, FTP) bị chặn; không ai ping vào được; còn lại (trả lời cho nhân viên đi ra qua PAT) cho qua. Dòng cuối rộng rãi, đơn giản cho lab; mạng thật thay bằng luật chặt hơn (`established`, hoặc tường lửa stateful).

### 7. Kiểm tra

- `show access-lists` (số match từng dòng), `show ip interface <cổng>` (ACL nào, chiều nào).
- Thử bằng **đúng dịch vụ**: ping chỉ thử ICMP; muốn thử web thì mở trình duyệt, thử DNS thì `nslookup`.
- Dòng có match tăng bất ngờ = ACL đang khớp thứ bạn không định khớp.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Chế độ | Tác dụng |
|---|---|---|
| `ip access-list extended <tên>` | config | Tạo/sửa named ACL extended |
| `permit\|deny <gt> <nguồn> <wc> <đích> <wc> eq <cổng>` | ext-nacl | Thêm dòng |
| `<số> permit\|deny ...` | ext-nacl | Chèn dòng theo số thứ tự |
| `no <số>` | ext-nacl | Xoá một dòng |
| `access-list <100-199> ...` | config | ACL extended kiểu số |
| `ip access-group <tên> in\|out` | interface | Áp ACL |
| `show access-lists [tên]` | `#` | Dòng, số thứ tự, match |

## ⚠️ Lỗi hay gặp

- **Đặt cổng nhầm phía**: `eq 80` sau địa chỉ nguồn thay vì sau địa chỉ đích.
- **Lọc DNS bằng `tcp`**: câu hỏi DNS thường là **UDP** 53.
- **Quên DHCP** trong ACL `in` của mạng dùng DHCP: máy mới không có IP (APIPA).
- **Dòng `deny` rộng đứng trước dòng `permit` hẹp**: dòng permit không bao giờ được xét.
- **ACL vào từ Internet quên gói trả lời**: nhân viên mất Internet. Cần `permit ... established`, `echo-reply`, hoặc `permit ip any any` cuối.
- **Chặn hết ICMP**: traceroute và báo lỗi MTU hỏng theo, khó chẩn đoán.

## ✅ Tự kiểm tra nhanh

1. Viết dòng cho phép mạng `10.10.60.0/24` truy cập HTTPS tới mọi nơi.
2. `permit tcp any eq 80 host 10.10.50.10`: dòng này cho phép gì?
3. Vì sao ACL extended nên đặt gần nguồn?
4. Muốn chèn một dòng vào giữa dòng 20 và 30 của named ACL, làm thế nào?
5. `deny icmp any any echo` có làm nhân viên mất khả năng ping ra Internet không?

<details><summary>Đáp án</summary>

1. `permit tcp 10.10.60.0 0.0.0.255 any eq 443`
2. Gói TCP từ **cổng nguồn** 80 của bất kỳ ai tới 10.10.50.10 (thường là trả lời của một web server), không phải "web tới 10.10.50.10".
3. Nó biết cả đích, nên chặn sớm mà không chặn nhầm; gói bị bỏ trước khi tốn tài nguyên trên đường.
4. Vào `ip access-list extended <tên>`, gõ `25 permit|deny ...`.
5. Không: nó chỉ chặn echo request **đi vào**; echo-reply trả về cho nhân viên vẫn qua.

</details>

## 🔗 Tham khảo thêm

- LabEx: *AWS VPC › Security Group* (khái niệm): security group là tường lửa **stateful**, chỉ có luật allow, so sánh với ACL stateless ở đây.
- CCNA 200-301: mục 5.6.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
