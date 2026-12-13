# Lab c5-b4 · Ai được vào đâu

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** · Nộp bài vào `bai-lam/c5-b4/`

> **Tình huống:** Kiểm toán nội bộ của *Sao Mai* phát hiện hai chuyện: (1) máy phòng **Kinh doanh** truy cập thoải mái vào máy phòng **Kế toán** (nơi có bảng lương); (2) ai trong công ty cũng thử SSH vào R-HQ được, chỉ còn mật khẩu là rào chắn. Yêu cầu: chặn Kinh doanh vào Kế toán nhưng **không** làm họ mất máy chủ và Internet; chỉ phòng **IT** được quản trị router. Đồng nghiệp đề xuất đặt ACL "ngay cổng Kinh doanh cho gọn"; bạn thử trước để xem đề xuất đó ra sao.

## Sơ đồ

Mạng của lab c5-b3 (NAT đang chạy):

```text
                                   R-ISP ── Web-Internet 203.0.113.10
                                     │
 PC-CN1 ── R-CN1 ── G0/0 ──── G0/0 R-HQ G0/2
                                   G0/1 ══ trunk ══ SW-HQ
                        .10 KE-TOAN    10.10.10.0/24   PC-KT1
                        .20 KINH-DOANH 10.10.20.0/24   PC-KD1
                        .30 IT         10.10.30.0/24   PC-IT1
                        .50 SERVER     10.10.50.0/24   Web-SaoMai .10, DNS-SaoMai .11
```

## Yêu cầu

| Mục | Yêu cầu |
|---|---|
| ACL 10 (standard, số) | Chặn mọi máy Kinh doanh (`10.10.20.0/24`) vào mạng Kế toán; mọi lưu lượng khác vào Kế toán vẫn qua. Có dòng `remark` không dấu |
| Vị trí ACL 10 | Cuối cùng: đặt **gần đích** (sau nhiệm vụ 3) |
| SSH trên R-HQ | `ip domain-name saomai.local`, user `admin` secret `SaoMai@Ssh1`, khoá RSA 1024 bit, SSH phiên bản 2, `line vty 0 4`: chỉ SSH, đăng nhập bằng user cục bộ |
| Mật khẩu chế độ `#` | `enable secret SaoMai@Enable1` (nếu chưa có) |
| ACL 5 (standard, số) | Chỉ mạng IT `10.10.30.0/24` được vào VTY của R-HQ; có `remark` |

> Mật khẩu ở đây chỉ dùng cho lab.

## Chuẩn bị

Mở `bai-lam/c5-b3/mang.pkt`, **Save As** thành `bai-lam/c5-b4/mang.pkt`. Xem IP hiện tại của PC-KT1 (`ipconfig`) để dùng khi ping.

## Nhiệm vụ

### Nhiệm vụ 1: Luyện wildcard

Tạo `bai-lam/c5-b4/wildcard.md`, viết cặp `địa chỉ wildcard` (hoặc `host`, `any`) cho:

| | Cần khớp | Bạn viết |
|---|---|---|
| a | Mạng 10.10.50.0/24 | |
| b | Mạng 172.16.1.0/25 | |
| c | Mạng 10.10.30.16/28 | |
| d | Chỉ máy 10.10.50.10 | |
| e | Mọi mạng 10.10.x.x của trụ sở | |

Thêm hai câu: (f) dòng `permit 10.10.20.0 0.0.0.255` khớp địa chỉ nào trong `10.10.20.200`, `10.10.21.5`, `10.10.2.20`? (g) dòng `deny 10.10.30.0 0.0.0.63` có khớp `10.10.30.70` không, vì sao?

### Nhiệm vụ 2: Trước khi chặn

PC-KD1 ping PC-KT1 và `10.10.50.10`. Copy vào `truoc.txt` (cả hai phải thành công).

### Nhiệm vụ 3: Thử đề xuất của đồng nghiệp

Tạo ACL 10 theo yêu cầu, nhưng áp ở **G0/1.20 chiều in** (gần nguồn). Từ PC-KD1 ping: PC-KT1, `10.10.50.10`, `203.0.113.10`. Copy vào `sai-cho.txt`.

<details><summary>💡 Gợi ý</summary>Hai dòng: một dòng chặn mạng Kinh doanh, một dòng cho phép mọi thứ còn lại. Thiếu dòng thứ hai thì ACL chặn hết.</details>

### Nhiệm vụ 4: Đặt đúng chỗ

Gỡ ACL 10 khỏi G0/1.20. Áp nó ở chỗ đúng (gần đích, đúng chiều). Rồi:

- PC-KD1 ping PC-KT1, `10.10.50.10`, `203.0.113.10`
- PC-IT1 ping PC-KT1
- R-HQ: `show access-lists` và `show ip interface g0/1.10`

Copy tất cả vào `dung-cho.txt`.

<details><summary>💡 Gợi ý</summary>Gói từ Kinh doanh sang Kế toán <b>rời</b> router qua subinterface nào? Chiều đó là <code>in</code> hay <code>out</code> so với router?</details>

### Nhiệm vụ 5: Bật SSH cho R-HQ

Cấu hình SSH theo bảng yêu cầu (ôn c3-b1). Từ PC-IT1: `ssh -l admin 10.10.30.1`, đăng nhập thành công rồi `exit`. Chưa cần lưu bằng chứng ở bước này.

<details><summary>💡 Gợi ý</summary>Cần có hostname và domain-name trước khi tạo khoá RSA. Packet Tracer hỏi số bit: gõ 1024.</details>

### Nhiệm vụ 6: Chỉ IT được quản trị

Tạo ACL 5 và gắn nó vào `line vty 0 4`. Thử SSH lần lượt:

1. PC-IT1 → `10.10.30.1` (đăng nhập, gõ `show users`, rồi `exit`)
2. PC-KD1 → `10.10.20.1`
3. PC-CN1 → `10.255.255.1`

Trên R-HQ chạy `show access-lists`. Copy cả ba lần thử và output vào `vty.txt`.

<details><summary>💡 Gợi ý</summary>Lệnh gắn ACL vào line không phải <code>ip access-group</code>. Nó bắt đầu bằng <code>access-</code>.</details>

### Nhiệm vụ 7: Lưu và trả lời

Lưu cấu hình R-HQ, copy `show running-config` vào `HQ-run.txt`.

Tạo `bai-lam/c5-b4/cau-hoi.md`:

1. Theo `sai-cho.txt`: vì sao đặt ACL 10 ở G0/1.20 chiều in lại chặn cả máy chủ và Internet của Kinh doanh?
2. Theo `dung-cho.txt`: số match của dòng `deny` tăng khi nào? Vì sao dòng `permit any` cũng có match?
3. Nếu xoá dòng `permit any`, những ai còn vào được mạng Kế toán? (Gợi nhớ: gói do router tự tạo.)
4. Vì sao khoá SSH bằng `access-class` trên `line vty` tốt hơn đặt ACL lên từng cổng của router?
5. PC-KD1 dù biết mật khẩu `admin` vẫn không vào được. Đây là ví dụ của nguyên tắc nào? Nếu kẻ xấu chiếm được một máy phòng IT thì ACL 5 còn giúp được gì không, cần thêm biện pháp nào?

## 🏆 Thử thách thêm (không chấm điểm)

1. Viết lại ACL 10 thành named ACL `CHAN-KD-VAO-KT`, thay thế ACL số trên cổng.
2. Thêm `R-CN1` vào danh sách được SSH: chỉ đúng một máy `172.16.1.11` (dùng `host`).
3. Trên R-HQ gõ một ACL thử (không áp lên cổng nào): `access-list 11 deny 10.10.20.0 255.255.255.0` (mask thay cho wildcard). `show access-lists` hiện gì? Dòng này khớp những địa chỉ nào? Xoá ACL 11 khi xong.

## 📤 Nộp bài

Trong `bai-lam/c5-b4/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer (ACL ở đúng chỗ) |
| `wildcard.md` | Bài luyện wildcard |
| `truoc.txt`, `sai-cho.txt`, `dung-cho.txt` | Ping trước ACL, khi đặt sai chỗ, khi đặt đúng chỗ |
| `vty.txt` | Ba lần thử SSH và `show access-lists` |
| `HQ-run.txt` | Cấu hình R-HQ |
| `cau-hoi.md` | Trả lời 5 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | a `10.10.50.0 0.0.0.255`; b `172.16.1.0 0.0.0.127`; c `10.10.30.16 0.0.0.15`; d `host 10.10.50.10`; e `10.10.0.0 0.0.255.255`; f chỉ `10.10.20.200`; g không, vì dải là .0–.63 | `wildcard.md` | 10 |
| 2 | Trước ACL, PC-KD1 ping được PC-KT1 và Web-SaoMai | `truoc.txt` | 5 |
| 3 | Khi đặt ở G0/1.20 in: PC-KD1 không tới được cả PC-KT1, Web-SaoMai lẫn Internet | `sai-cho.txt` | 10 |
| 4 | Khi đặt đúng: PC-KD1 bị chặn tới PC-KT1 nhưng tới được Web-SaoMai và Internet; PC-IT1 tới được PC-KT1; `show access-lists` có match ở dòng deny; G0/1.10 hiện `Outgoing access list is 10` | `dung-cho.txt` | 20 |
| 5 | ACL 10 có `remark`, `deny 10.10.20.0 0.0.0.255`, `permit any`; chỉ có `ip access-group 10 out` dưới G0/1.10, không còn ở G0/1.20 | `HQ-run.txt` | 10 |
| 6 | Có `ip domain-name saomai.local`, `username admin secret ...`, `ip ssh version 2`; `line vty 0 4` có `transport input ssh` và `login local` | `HQ-run.txt` | 10 |
| 7 | ACL 5 có `remark` và `permit 10.10.30.0 0.0.0.255`; `line vty 0 4` có `access-class 5 in` | `HQ-run.txt` | 10 |
| 8 | PC-IT1 SSH thành công (thấy dấu nhắc R-HQ và `show users`); PC-KD1 và PC-CN1 bị từ chối; ACL 5 có match | `vty.txt` | 15 |
| 9 | Câu 1–5: ACL standard chỉ xét nguồn nên đặt gần nguồn chặn nguồn đó đi mọi nơi; deny đếm gói Kinh doanh→Kế toán, permit any đếm gói hợp lệ từ phòng khác/Internet; bỏ permit any thì chỉ còn gói do router tự tạo (như DHCP) tới được; access-class bảo vệ mọi IP của router một lần; nhiều lớp bảo vệ (defense in depth), máy IT bị chiếm thì ACL không cứu, cần mật khẩu mạnh, MFA/AAA, log đăng nhập | `cau-hoi.md` | 10 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Nếu bạn từng tự khoá mình khỏi router trong lúc làm, ghi lại: đó là bài học đắt giá nhất về ACL.
