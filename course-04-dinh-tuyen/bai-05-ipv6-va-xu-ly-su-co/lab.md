# Lab c4-b5 · Phiếu thay đổi của anh Tuấn

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** · Nộp bài vào `bai-lam/c4-b5/`

> **Tình huống:** *Sao Mai* chạy thử **IPv6** ở chi nhánh 1 (chi nhánh 2 tạm tách khỏi mạng để nâng cấp). Bạn dựng IPv6 xong, mọi thứ thông. Tối thứ Sáu, anh Tuấn (cộng tác viên) áp một **phiếu thay đổi** "chuẩn hoá mô tả cổng và tuyến". Sáng thứ Hai, chi nhánh 1 báo: không vào được máy chủ trụ sở, không ra được Internet, IPv6 cũng chết. Anh Tuấn không nghe máy. Bạn phải tìm và sửa **từng lỗi**, ghi nhật ký đầy đủ.

## Sơ đồ

```text
                                                   Lo1 10.10.1.1/24           Lo0 203.0.113.1/24
                                                   2001:db8:acad:1::1/64      2001:db8:200::1/64
PC-CN1 ── SW-CN1 ── G0/1 [R-CN1] G0/0 ──────── G0/0 [R-HQ] G0/2 ──────── G0/0 [R-ISP]
 SLAAC          172.16.1.1   10.255.255.2   10.255.255.1      198.51.100.2   198.51.100.1
```

IPv4 giữ nguyên như lab c4-b2. Thêm IPv6:

| Thiết bị | Cổng | IPv6 | Ghi chú |
|---|---|---|---|
| R-CN1 | G0/1 | 2001:db8:acad:11::1/64 | link-local `fe80::1` |
| R-CN1 | G0/0 | 2001:db8:acad:f1::2/64 | |
| R-HQ | G0/0 | 2001:db8:acad:f1::1/64 | |
| R-HQ | Loopback1 | 2001:db8:acad:1::1/64 | |
| R-HQ | G0/2 | 2001:db8:100::2/64 | |
| R-ISP | G0/0 | 2001:db8:100::1/64 | |
| R-ISP | Loopback0 | 2001:db8:200::1/64 | "Internet IPv6" |
| PC-CN1 | | Automatic (SLAAC) | gateway tự nhận `FE80::1` |

## Yêu cầu định tuyến IPv6

| Router | Phải có (kiểu next-hop global) |
|---|---|
| R-CN1 | Default `::/0` về R-HQ |
| R-HQ | Tuyến tới `2001:db8:acad:11::/64` qua R-CN1; default `::/0` ra R-ISP |
| R-ISP | Đúng **một** tuyến tổng hợp `2001:db8:acad::/48` về R-HQ |

## Chuẩn bị

1. Mở `bai-lam/c4-b2/mang.pkt` (mạng **static**, không phải bản OSPF), **Save As** thành `bai-lam/c4-b5/mang.pkt`.
2. Xoá R-CN2, SW-CN2, PC-CN2. Trên R-HQ và R-CN1, xoá mọi tuyến tĩnh liên quan tới chi nhánh 2 (tuyến tới `172.16.2.0/24` và mọi tuyến AD 200). Còn lại: R-CN1 một default về R-HQ; R-HQ tuyến tới `172.16.1.0/24` và default ra ISP.
3. Kiểm tra R-ISP có **đúng** `ip route 10.0.0.0 255.0.0.0 198.51.100.2` và `ip route 172.16.0.0 255.255.0.0 198.51.100.2` (sửa cho giống nếu khác: phiếu thay đổi ở phần B dựa vào hai dòng này).

## Nhiệm vụ

### Phần A · Dựng IPv6

### Nhiệm vụ 1: Địa chỉ IPv6

Trên ba router: cho phép định tuyến IPv6, gán địa chỉ theo bảng. Chạy `show ipv6 interface brief` trên ba router, gom vào `ipv6-int-br.txt`.

<details><summary>💡 Gợi ý</summary>Thiếu một lệnh toàn cục thì router có địa chỉ IPv6 nhưng không chuyển gói và không gửi RA. Lệnh đó có chữ <code>unicast</code>.</details>

### Nhiệm vụ 2: PC lấy địa chỉ tự động

PC-CN1: **Desktop › IP Configuration**, mục IPv6 chọn **Automatic**. Trong Command Prompt chạy `ipconfig /all`, copy vào `pc-ipv6.txt`.

### Nhiệm vụ 3: Tuyến tĩnh IPv6

Gõ các tuyến theo bảng yêu cầu. Chạy `show ipv6 route` trên ba router, gom vào `ipv6-route.txt`.

<details><summary>💡 Gợi ý</summary>R-ISP chỉ cần một dòng cho mọi mạng của Sao Mai. Sao Mai dùng chung 48 bit đầu nào?</details>

### Nhiệm vụ 4: Ảnh chụp lúc khoẻ

Từ PC-CN1 ping bốn đích, copy vào `kiem-tra-truoc.txt`. Cả bốn phải thành công trước khi sang phần B:

1. `10.10.1.1`
2. `203.0.113.1`
3. `2001:db8:acad:1::1`
4. `2001:db8:200::1`

Lưu file `.pkt`. Bốn phép thử này là **bộ kiểm tra chuẩn** bạn sẽ chạy lại nhiều lần.

### Phần B · Sự cố sáng thứ Hai

### Nhiệm vụ 5: Áp phiếu thay đổi

Vào `configure terminal` trên từng router, dán **đúng** các dòng dưới (đây là phiếu anh Tuấn đã áp):

```text
! ===== R-HQ =====
banner motd #Chi nguoi duoc cap quyen moi duoc truy cap. Thay doi phai co phieu.#
interface loopback 1
 description LAN tru so (chuan hoa)
 ip address 10.10.10.1 255.255.255.0
interface g0/2
 description Duong Internet - nha mang
end

! ===== R-CN1 =====
interface g0/0
 description Noi R-HQ
 no ipv6 address 2001:db8:acad:f1::2/64
 ipv6 address 2001:db8:acad:f2::2/64
interface g0/1
 description LAN chi nhanh 1
end

! ===== R-ISP =====
no ip route 172.16.0.0 255.255.0.0 198.51.100.2
ip route 172.16.0.0 255.255.0.0 198.51.100.3
no ipv6 route 2001:db8:acad::/48 2001:db8:100::2
ipv6 route 2001:db8:acad::/64 2001:db8:100::2
interface loopback 0
 description Internet gia lap
end
```

Chạy lại **bộ kiểm tra chuẩn** từ PC-CN1, thêm `ping 203.0.113.1` từ chính R-CN1. Copy vào `trieu-chung.txt`. Đừng sửa gì trước khi chép xong triệu chứng.

### Nhiệm vụ 6: Tìm và sửa từng lỗi

Phiếu có **4 dòng gây lỗi**, lẫn trong các dòng vô hại. Đi theo quy trình 5 bước của bài học, **sửa từng lỗi một**, sau mỗi lần sửa chạy lại bộ kiểm tra chuẩn.

Ghi `bai-lam/c4-b5/nhat-ky.md` dạng bảng, mỗi lỗi một dòng:

| # | Triệu chứng | Đã kiểm tra (lệnh, thấy gì) | Nguyên nhân (dòng nào của phiếu) | Cách sửa | Kiểm tra lại |
|---|---|---|---|---|---|

<details><summary>💡 Gợi ý 1</summary>Bắt đầu bằng câu hỏi "IPv4 hay IPv6, tới đâu thì được, tới đâu thì không". Thử cả từ PC lẫn từ router: kết quả khác nhau là manh mối về <b>tuyến về</b>.</details>
<details><summary>💡 Gợi ý 2</summary>Có lỗi chỉ lộ ra <b>sau khi</b> sửa lỗi khác. Nếu sửa xong một lỗi mà một phép thử vẫn hỏng, đừng nghĩ bạn sửa sai: đi lại quy trình từ bước 1 cho phép thử đó.</details>

### Nhiệm vụ 7: Nghiệm thu

Khi bộ kiểm tra chuẩn đều thành công:

1. Chạy nó lần cuối, copy vào `kiem-tra-sau.txt`.
2. Lưu cấu hình. Copy `show running-config` của ba router vào `HQ-run.txt`, `CN1-run.txt`, `ISP-run.txt`.

### Nhiệm vụ 8: Trả lời câu hỏi

Tạo `bai-lam/c4-b5/cau-hoi.md`:

1. Khi có lỗi, gói từ PC-CN1 tới `10.10.1.1` bị đưa sang R-ISP. Vì sao R-HQ lại gửi nó ra ISP, và vì sao nó không bao giờ tới đích?
2. Vì sao R-CN1 ping được `203.0.113.1` mà PC-CN1 thì không?
3. Có lỗi nào bị một lỗi khác **che** không? Giải thích bằng nhật ký của bạn, và vì sao phải chạy lại toàn bộ bộ kiểm tra sau mỗi lần sửa.
4. `2001:db8:acad::/64` khác `2001:db8:acad::/48` thế nào? Mạng `2001:db8:acad:11::/64` nằm trong cái nào?
5. Giả sử phiếu này do kẻ xấu gõ chứ không phải đồng nghiệp. Nêu hai cách giúp phát hiện hoặc lần ra thay đổi sớm hơn "người dùng gọi điện báo".

## 🏆 Thử thách thêm (không chấm điểm)

1. Đặt `ipv6 address fe80::2 link-local` trên G0/0 của R-HQ và viết lại default IPv6 của R-CN1 theo kiểu cổng + link-local.
2. Dùng ping mở rộng trên R-HQ với nguồn `10.10.1.1` tới `203.0.113.1`. Kết quả khác ping thường thế nào?
3. Trên PC-CN1, `tracert 2001:db8:200::1`.

## 📤 Nộp bài

Trong `bai-lam/c4-b5/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer (đã sửa hết lỗi) |
| `ipv6-int-br.txt`, `ipv6-route.txt` | IPv6 của ba router (phần A) |
| `pc-ipv6.txt` | `ipconfig /all` của PC-CN1 |
| `kiem-tra-truoc.txt` | Bộ kiểm tra chuẩn lúc khoẻ |
| `trieu-chung.txt` | Bộ kiểm tra sau khi áp phiếu, ping từ R-CN1 |
| `nhat-ky.md` | Nhật ký xử lý 4 lỗi |
| `kiem-tra-sau.txt` | Bộ kiểm tra sau khi sửa |
| `HQ-run.txt`, `CN1-run.txt`, `ISP-run.txt` | Cấu hình cuối |
| `cau-hoi.md` | Trả lời 5 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Ba router có `ipv6 unicast-routing`; mọi cổng trong bảng IPv6 đúng địa chỉ, `[up/up]` (R-CN1 G0/1 có `FE80::1`) | `ipv6-int-br.txt`, `*-run.txt` | 15 |
| 2 | PC-CN1 có địa chỉ trong `2001:DB8:ACAD:11::/64` và gateway `FE80::1` | `pc-ipv6.txt` | 5 |
| 3 | R-CN1 `::/0` via `2001:DB8:ACAD:F1::1`; R-HQ có tuyến `2001:DB8:ACAD:11::/64` via `...F1::2` và `::/0` via `2001:DB8:100::1`; R-ISP có `2001:DB8:ACAD::/48` via `2001:DB8:100::2` | `ipv6-route.txt` | 15 |
| 4 | Bốn phép thử lúc khoẻ đều thành công | `kiem-tra-truoc.txt` | 5 |
| 5 | Có đủ triệu chứng sau khi áp phiếu (4 phép thử từ PC + ping từ R-CN1), chép trước khi sửa | `trieu-chung.txt` | 5 |
| 6 | Lỗi IPv4 làm PC-CN1 không tới LAN trụ sở: nhật ký chỉ đúng dòng gây lỗi, có lệnh kiểm tra thấy lỗi; cấu hình cuối của R-HQ khớp bảng địa chỉ | `nhat-ky.md`, `HQ-run.txt` | 10 |
| 7 | Lỗi IPv4 làm PC-CN1 không ra Internet dù R-CN1 ra được: chỉ đúng dòng gây lỗi; R-ISP cuối có đúng hai tuyến như phần Chuẩn bị | `nhat-ky.md`, `ISP-run.txt` | 10 |
| 8 | Lỗi IPv6 làm PC-CN1 không tới đâu cả: chỉ đúng dòng gây lỗi; R-CN1 cuối khớp bảng IPv6 | `nhat-ky.md`, `CN1-run.txt` | 10 |
| 9 | Lỗi IPv6 chỉ làm hỏng đường ra Internet: chỉ đúng dòng gây lỗi; R-ISP cuối có tuyến IPv6 đúng bảng yêu cầu | `nhat-ky.md`, `ISP-run.txt` | 10 |
| 10 | Bốn phép thử cuối đều thành công | `kiem-tra-sau.txt` | 5 |
| 11 | Câu 1–5: R-HQ mất mạng nối trực tiếp nên dùng default ra ISP, ISP gửi lại (10/8) → vòng lặp tới hết TTL; router dùng IP cổng `10.255.255.2` có đường về còn LAN thì không; lỗi IPv6 ở R-CN1 che lỗi /64 ở R-ISP; /64 chỉ là một mạng `2001:db8:acad:0::/64`, `:11::/64` nằm trong /48; phát hiện: so cấu hình với bản chuẩn, log cấu hình về Syslog, kiểm soát ai được vào thiết bị | `cau-hoi.md` | 10 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Ghi rõ bạn tìm ra mỗi lỗi bằng **lệnh nào**: đó là phần quan trọng nhất của bài. Xong bài này là xong 5 bài của Course 4: tiếp theo là [bài kiểm tra tổng hợp](../kiem-tra-tong-hop/bai-hoc.md).
