# Lab c5-b5 · Wi-Fi khách và cửa ngõ Internet

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** · Nộp bài vào `bai-lam/c5-b5/`

> **Tình huống:** *Sao Mai* mở phòng chờ cho khách với mạng **KHACH** (VLAN 60). Khách chỉ được lên web và tra tên miền, tuyệt đối không chạm vào máy của công ty. Cùng lúc, bạn phải đóng lỗ hổng đã thấy ở c5-b3: từ Internet vào được cả FTP và ping của Web-SaoMai. Sếp nhắc: "Đừng để nhân viên mất Internet đấy".

## Sơ đồ

Mạng của lab c5-b4, thêm VLAN khách:

```text
                          Web-Internet 203.0.113.10 ── R-ISP
                                                         │ 198.51.100.0/29
 PC-CN1 ── R-CN1 ──────── G0/0 R-HQ G0/2 (outside) ◄── ACL TU-INTERNET (in)
                               G0/1 ══ trunk ══ SW-HQ
                .10 KE-TOAN   .20 KINH-DOANH   .30 IT   .50 SERVER
                .60 KHACH 10.10.60.0/24  ◄── ACL KHACH-IN (in)   ── Fa0/6 PC-Khach1
```

| Thiết bị | Cổng | IPv4 | Ghi chú |
|---|---|---|---|
| SW-HQ | Fa0/6 | | access VLAN 60 `KHACH` |
| R-HQ | G0/1.60 | 10.10.60.1/24 | `ip nat inside` |
| PC-Khach1 | | DHCP | pool `KHACH` trên R-HQ: loại trừ .1–.10, gw 10.10.60.1, DNS 10.10.50.11 |

> Nếu ở c5-b3 bạn viết `access-list 1` theo từng mạng /24, thêm `10.10.60.0 0.0.0.255` để khách ra được Internet qua PAT.

## Yêu cầu ACL

**`KHACH-IN`** (named extended, áp **in** trên G0/1.60):

| Khách được | Khách không được |
|---|---|
| Xin IP bằng DHCP | Bất cứ thứ gì khác tới `10.0.0.0/8` và `172.16.0.0/12` |
| DNS (UDP 53) tới DNS-SaoMai | Ping ra Internet |
| HTTP tới Web-SaoMai | |
| HTTP và HTTPS tới mọi nơi khác (Internet) | |

**`TU-INTERNET`** (named extended, áp **in** trên G0/2):

| Từ Internet được | Từ Internet không được |
|---|---|
| HTTP (80) và HTTPS (443) tới `198.51.100.5` | Mọi thứ khác tới `198.51.100.5` (ping, FTP...) |
| Gói trả lời cho nhân viên đi ra (web, ping) | Ping (echo) tới bất kỳ địa chỉ nào của Sao Mai |

Mỗi ACL có ít nhất một dòng `remark` không dấu.

## Chuẩn bị

Mở `bai-lam/c5-b4/mang.pkt`, **Save As** thành `bai-lam/c5-b5/mang.pkt`. Viết hai ACL ra giấy trước khi gõ: mỗi dòng một câu "ai → đâu, giao thức, cổng".

## Nhiệm vụ

### Nhiệm vụ 1: Mạng khách, chưa có rào

Tạo VLAN 60 trên SW-HQ, subinterface G0/1.60, pool DHCP `KHACH`, `ip nat inside` cho G0/1.60. PC-Khach1 lấy IP bằng DHCP. Từ PC-Khach1: `ipconfig`, ping PC-KT1, ping `10.10.50.10`, ping `203.0.113.10`. Copy vào `khach-truoc.txt`. (Khách đang vào được máy Kế toán: đó là vấn đề cần giải quyết.)

### Nhiệm vụ 2: Rào mạng khách

Viết `KHACH-IN` theo yêu cầu, áp lên G0/1.60. Từ PC-Khach1:

1. `ipconfig /release` rồi `ipconfig /renew` (khách vẫn xin được IP).
2. `nslookup www.saomai.local`.
3. Ping PC-KT1, ping `10.10.50.10`, ping `203.0.113.10` (cả ba phải **thất bại**).

Copy vào `khach-sau.txt`. Trên trình duyệt PC-Khach1 mở `http://www.saomai.local` và `http://203.0.113.10`, chụp hai ảnh `khach-web-noi-bo.png`, `khach-web-ngoai.png`.

<details><summary>💡 Gợi ý 1</summary>Thứ tự là tất cả: các dòng <b>cho phép</b> đi vào mạng nội bộ (DHCP, DNS, web tới Web-SaoMai) phải đứng <b>trước</b> các dòng chặn mạng nội bộ. Các dòng cho web ra Internet đứng sau cùng.</details>
<details><summary>💡 Gợi ý 2</summary>DHCP DISCOVER có nguồn <code>0.0.0.0</code>, đích <code>255.255.255.255</code>, UDP cổng đích 67: dùng <code>any any</code>. DNS là UDP, không phải TCP.</details>

### Nhiệm vụ 3: Sửa một dòng

Sếp đổi ý: khách được **ping gateway** `10.10.60.1` để tự kiểm tra mạng. Chèn **một** dòng vào `KHACH-IN` bằng số thứ tự, đúng chỗ để nó có tác dụng. Không xoá và gõ lại ACL. Chạy `show access-lists KHACH-IN`, rồi từ PC-Khach1 ping `10.10.60.1` (thành công) và ping PC-KT1 (vẫn thất bại). Copy vào `sua-dong.txt`.

<details><summary>💡 Gợi ý</summary>Xem số thứ tự trong <code>show access-lists</code>. Dòng mới phải có số nhỏ hơn số của dòng chặn <code>10.0.0.0</code>. Gateway là địa chỉ của chính router: ACL chiều <code>in</code> vẫn xét gói tới nó.</details>

### Nhiệm vụ 4: Cửa ngõ Internet

Viết `TU-INTERNET` theo yêu cầu, áp lên G0/2. Kiểm tra và copy vào `tu-internet.txt`:

- Từ **Web-Internet**: ping `198.51.100.5`, `ftp 198.51.100.5`, ping `198.51.100.2` (cả ba thất bại).
- Từ **PC-KD1**: ping `203.0.113.10` (thành công).

Trên trình duyệt Web-Internet mở `http://198.51.100.5`, chụp `ngoai-vao-web.png`.

### Nhiệm vụ 5: Thiếu một dòng

1. Trong `TU-INTERNET`, xoá dòng **cuối cùng** bằng `no <số>`.
2. Từ PC-KD1 ping `203.0.113.10` và mở `http://203.0.113.10`.
3. Gõ lại dòng đó với đúng số thứ tự cũ, thử lại.

Copy các bước (kèm `show access-lists TU-INTERNET` trước và sau) vào `loi-thieu-dong.txt`.

### Nhiệm vụ 6: Lưu cấu hình

Lưu cấu hình R-HQ. `show running-config` → `HQ-run.txt`; `show access-lists` → `acl-cuoi.txt`.

### Nhiệm vụ 7: Trả lời câu hỏi

Tạo `bai-lam/c5-b5/cau-hoi.md`:

1. Vì sao `KHACH-IN` cần dòng cho DHCP? Khách mới cắm vào sẽ bị gì nếu thiếu?
2. Vì sao dòng cho web tới Web-SaoMai phải đứng trước dòng chặn `10.0.0.0/8`?
3. Nếu thay vì đặt `KHACH-IN` chiều in trên G0/1.60, bạn đặt các ACL chiều out trên G0/1.10, .20, .30, .50, G0/0: có chạy được không, bất tiện ở đâu?
4. Vì sao `TU-INTERNET` dùng địa chỉ `198.51.100.5` chứ không phải `10.10.50.10`?
5. Nhiệm vụ 5: ACL chỉ áp chiều **vào**, sao nhân viên đi **ra** Internet lại hỏng? Từ khoá `established` giúp gì, và giới hạn của nó là gì?
6. Nếu đây là security group trên AWS (stateful, chỉ có luật cho phép), chính sách `TU-INTERNET` sẽ gọn hơn ở điểm nào?

## 🏆 Thử thách thêm (không chấm điểm)

1. Thay dòng cuối của `TU-INTERNET` bằng các dòng chặt hơn: `permit tcp any any established`, `permit icmp any any echo-reply`, `permit icmp any any unreachable`. Nhân viên có còn duyệt web, ping ra được không? (Nếu Packet Tracer báo `Invalid input` với `established`, bỏ qua.)
2. Thêm dòng cho khách dùng HTTPS tới Web-SaoMai (máy chủ PT bật HTTPS sẵn) và thử `https://www.saomai.local`.

## 📤 Nộp bài

Trong `bai-lam/c5-b5/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer |
| `khach-truoc.txt`, `khach-sau.txt` | Mạng khách trước và sau ACL |
| `khach-web-noi-bo.png`, `khach-web-ngoai.png` | Khách duyệt web nội bộ và Internet |
| `sua-dong.txt` | Chèn dòng theo số thứ tự |
| `tu-internet.txt`, `ngoai-vao-web.png` | Kiểm tra cửa ngõ Internet |
| `loi-thieu-dong.txt` | Xoá và gõ lại dòng cuối |
| `HQ-run.txt`, `acl-cuoi.txt` | Cấu hình và ACL cuối |
| `cau-hoi.md` | Trả lời 6 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | PC-Khach1 có IP 10.10.60.x từ DHCP; trước ACL ping được PC-KT1 | `khach-truoc.txt` | 5 |
| 2 | G0/1.60 đúng IP, có `ip nat inside` và `ip access-group KHACH-IN in`; có pool `KHACH` và dòng loại trừ | `HQ-run.txt` | 10 |
| 3 | `KHACH-IN`: có remark; cho UDP 67, UDP 53 tới host 10.10.50.11, TCP 80 tới host 10.10.50.10 **trước** các dòng chặn 10.0.0.0/8 và 172.16.0.0/12; sau đó cho TCP 80 và 443 tới any; không có dòng cho ICMP ra Internet | `acl-cuoi.txt` | 15 |
| 4 | Khách renew được IP, nslookup ra 10.10.50.10, mở được web nội bộ và web Internet; ping PC-KT1, Web-SaoMai, Internet đều thất bại | `khach-sau.txt`, `khach-web-*.png` | 20 |
| 5 | Dòng `permit icmp ... host 10.10.60.1 echo` (hoặc tương đương) có số thứ tự nhỏ hơn dòng chặn 10.0.0.0/8; ping gateway thành công, ping PC-KT1 vẫn thất bại | `sua-dong.txt` | 10 |
| 6 | `TU-INTERNET`: có remark; cho TCP 80 và 443 tới host 198.51.100.5; chặn phần còn lại tới 198.51.100.5; chặn ICMP echo; cuối cùng cho lưu lượng trả lời; áp `in` trên G0/2 | `acl-cuoi.txt`, `HQ-run.txt` | 10 |
| 7 | Từ Internet: web 198.51.100.5 thành công, ping .5, FTP .5, ping .2 thất bại; PC-KD1 ping Internet thành công | `tu-internet.txt`, `ngoai-vao-web.png` | 15 |
| 8 | Thiếu dòng cuối thì PC-KD1 mất Internet; gõ lại thì trở lại bình thường | `loi-thieu-dong.txt` | 5 |
| 9 | Câu 1–6: thiếu DHCP thì khách mới bị APIPA; khớp dòng đầu tiên là dừng nên permit hẹp phải trước deny rộng; đặt out ở nhiều cổng chạy được nhưng nhiều ACL, gói đi xa mới bị chặn; ACL trên outside xét trước khi NAT đổi về địa chỉ trong; ACL stateless nên gói trả lời đi vào cũng bị deny ngầm, `established` cho gói TCP có ACK nhưng có thể bị giả cờ và không áp cho UDP/ICMP; security group tự nhớ kết nối nên không cần dòng cho gói trả lời, chỉ cần luật cho 80/443 | `cau-hoi.md` | 10 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. ACL extended là phần dễ sai thứ tự nhất: ghi lại dòng nào bạn phải đổi chỗ nhiều lần.
