# Lab c4-kt · Khu văn phòng Thủ Đức

> 📖 Ôn tập trước khi làm: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** · Nộp bài vào `bai-lam/c4-kt/`

> **Tình huống:** *Sao Mai* thuê một khu ở Thủ Đức gồm **văn phòng** (R-CORE), **kho hàng** (R-KHO) và **xưởng** (R-XUONG), với đường Internet riêng. Bạn phụ trách R-CORE, R-KHO và R-ISP. R-XUONG đã được đồng nghiệp cấu hình OSPF từ hôm qua, nhưng xưởng báo "không thấy ai". Giữa kho và xưởng có một đường **4G dự phòng**: không chạy OSPF trên đó, chỉ dùng khi kho mất đường lên văn phòng, để phần mềm tồn kho giữa hai bên không bao giờ đứt.

## Luật chơi

- Làm **sau khi** xong cả 5 bài của Course 4. Thời gian gợi ý: **90–120 phút**.
- Lần đầu **không mở lại bài học**. Chỉ dùng `?` trong CLI và output `show` của chính bạn.
- Đạt từ **80/100** là qua course.
- Mỗi nhiệm vụ có **tối đa một** gợi ý. Mở gợi ý thì tự hạ một bậc điểm "tự tin" khi báo Antigravity.

## Sơ đồ

```text
                         R-ISP    Lo0 203.0.113.99/24
                           │ G0/0 .41
                           │ 198.51.100.40/29
                           │ G0/2 .42
                         R-CORE   Lo1 10.20.1.1/24 (van phong)
                G0/0 .17 ╱        ╲ G0/1 .21
       10.255.255.16/30 ╱          ╲ 10.255.255.20/30
                G0/0 .18╱            ╲G0/0 .22
                   R-KHO ─ ─ ─ ─ ─ ─ R-XUONG
                   G0/2 .25  4G du phong  .26 G0/2
                           10.255.255.24/30
                   G0/1 .1                G0/1 .1
          SW-KHO ── PC-KHO .10      SW-XUONG ── PC-XUONG .10
            10.20.10.0/24             10.20.20.0/24
```

| Thiết bị | Cổng | IPv4 | Mask | IPv6 |
|---|---|---|---|---|
| R-ISP | G0/0 | 198.51.100.41 | 255.255.255.248 | |
| R-ISP | Loopback0 | 203.0.113.99 | 255.255.255.0 | |
| R-CORE | G0/0 | 10.255.255.17 | 255.255.255.252 | 2001:db8:20:f0::1/64 |
| R-CORE | G0/1 | 10.255.255.21 | 255.255.255.252 | |
| R-CORE | G0/2 | 198.51.100.42 | 255.255.255.248 | |
| R-CORE | Loopback1 | 10.20.1.1 | 255.255.255.0 | 2001:db8:20:1::1/64 |
| R-KHO | G0/0 | 10.255.255.18 | 255.255.255.252 | 2001:db8:20:f0::2/64 |
| R-KHO | G0/1 | 10.20.10.1 | 255.255.255.0 | 2001:db8:20:10::1/64, link-local `fe80::1` |
| R-KHO | G0/2 | 10.255.255.25 | 255.255.255.252 | |
| R-XUONG | G0/0 | 10.255.255.22 | 255.255.255.252 | |
| R-XUONG | G0/1 | 10.20.20.1 | 255.255.255.0 | |
| R-XUONG | G0/2 | 10.255.255.26 | 255.255.255.252 | |
| PC-KHO | | 10.20.10.10 | 255.255.255.0, gw 10.20.10.1 | Automatic (SLAAC) |
| PC-XUONG | | 10.20.20.10 | 255.255.255.0, gw 10.20.20.1 | |

## Yêu cầu

| Mục | Yêu cầu |
|---|---|
| OSPF | Tiến trình **10**, mọi mạng ở **area 0**. RID: R-CORE `10.0.0.1`, R-KHO `10.0.0.2`, R-XUONG `10.0.0.3` |
| Cổng chạy OSPF | R-CORE: G0/0, G0/1, Loopback1 · R-KHO: G0/0, G0/1 · R-XUONG: G0/0, G0/1. **Không** chạy trên đường 4G (G0/2 của kho, xưởng) và đường ISP |
| Passive | Loopback1 của R-CORE, G0/1 của R-KHO và R-XUONG |
| Internet | R-CORE có default static ra R-ISP và quảng bá nó vào OSPF |
| R-ISP | **Một** tuyến tĩnh duy nhất về R-CORE cho mọi mạng `10.x` của Sao Mai |
| Đường 4G | Trên R-KHO và R-XUONG, mỗi bên một tuyến tĩnh tới LAN bên kia qua đường 4G, **chỉ** vào bảng khi OSPF mất đường |
| IPv6 | Chỉ R-CORE và R-KHO. R-KHO: default `::/0` về R-CORE. R-CORE: tuyến tới `2001:db8:20:10::/64` về R-KHO. PC-KHO lấy địa chỉ bằng SLAAC |

## Chuẩn bị

Tạo file mới, lưu `bai-lam/c4-kt/mang.pkt`. Nên làm cấu hình nền (hostname, `enable secret SaoMai@Enable1`, `no ip domain-lookup`) cho mọi router.

## Nhiệm vụ

### Nhiệm vụ 1 · Dựng mạng · [c4-b1]

Dựng sơ đồ, đặt IPv4 theo bảng cho mọi thiết bị (IPv6 làm ở nhiệm vụ 6). Chụp sơ đồ khi dây xanh, lưu `so-do.png`.

### Nhiệm vụ 2 · OSPF cho văn phòng và kho · [c4-b3 + c4-b4]

Cấu hình OSPF trên R-CORE và R-KHO theo bảng yêu cầu (RID, cổng chạy OSPF, passive). Chọn `network` hay `ip ospf` tuỳ bạn.

<details><summary>💡 Gợi ý</summary>Mạng <code>10.255.255.16/30</code> có wildcard <code>0.0.0.3</code>. Sau khi đặt RID, nhớ cho nó có hiệu lực.</details>

### Nhiệm vụ 3 · Cấu hình của đồng nghiệp · [c4-b3 + c4-b4 + c4-b5]

Vào R-XUONG, đặt IP các cổng theo bảng, rồi dán **đúng** đoạn đồng nghiệp đã gõ:

```text
router ospf 10
 router-id 10.0.0.3
 network 10.255.255.20 0.0.0.3 area 1
 network 10.20.20.0 0.0.0.0 area 0
 passive-interface GigabitEthernet0/0
```

Đoạn này có **3 lỗi** so với bảng yêu cầu. Tìm và sửa từng lỗi. Ghi `loi-ospf.md` dạng bảng: dòng sai | triệu chứng | lệnh giúp bạn phát hiện | dòng sửa.

Khi sửa xong: `show ip ospf neighbor` trên R-CORE và R-XUONG → `ospf-neighbor.txt`; `show ip protocols` trên R-CORE, R-KHO, R-XUONG → `protocols.txt`.

<details><summary>💡 Gợi ý</summary>So từng dòng với ba câu hỏi: dòng này khớp cổng nào (tính IP và wildcard)? Cổng đó vào area nào? Cổng nào đang im lặng?</details>

### Nhiệm vụ 4 · Ra Internet · [c4-b2 + c4-b4]

Cấu hình default route và quảng bá trên R-CORE, tuyến về trên R-ISP theo bảng yêu cầu. Từ PC-KHO ping `10.20.20.10`, `10.20.1.1`, `203.0.113.99`; từ PC-XUONG ping `10.20.10.10`, `203.0.113.99`. Copy vào `ping.txt`. `show ip route` của R-CORE → `CORE-route.txt`.

### Nhiệm vụ 5 · Đường 4G dự phòng · [c4-b2 + c4-b3]

1. Cấu hình hai tuyến tĩnh dự phòng trên R-KHO và R-XUONG.
2. Lúc bình thường: `show ip route` của R-KHO và `tracert 10.20.20.10` từ PC-KHO → `kho-route-truoc.txt`.
3. `shutdown` cổng G0/0 của R-KHO. Chờ 10 giây. `show ip route` của R-KHO và R-XUONG, `tracert 10.20.20.10` từ PC-KHO → `du-phong.txt`.
4. `no shutdown` lại, chờ OSPF `FULL`.

<details><summary>💡 Gợi ý</summary>Tuyến tĩnh mặc định AD 1, OSPF AD 110. Muốn tĩnh chỉ là dự phòng thì AD phải thế nào so với 110?</details>

### Nhiệm vụ 6 · IPv6 cho kho · [c4-b5]

Cấu hình IPv6 trên R-CORE và R-KHO theo bảng, PC-KHO chọn Automatic. Gom vào `ipv6.txt`: `show ipv6 route` của R-KHO và R-CORE, `ipconfig /all` của PC-KHO, và PC-KHO ping `2001:db8:20:1::1`.

### Nhiệm vụ 7 · Lưu và trả lời · [c4-b1 + c4-b2]

Lưu cấu hình mọi router. Copy `show running-config` vào `CORE-run.txt`, `KHO-run.txt`, `XUONG-run.txt`, `ISP-run.txt`.

Tạo `bai-lam/c4-kt/cau-hoi.md`:

1. Theo `kho-route-truoc.txt`: gói từ kho tới `10.20.20.77` theo dòng nào, `[AD/metric]` bao nhiêu? Vì sao tuyến tĩnh dự phòng không có trong bảng?
2. Theo `du-phong.txt`: vì sao giờ tuyến tĩnh lại vào bảng? Nếu bạn đặt AD của nó là 100 thì lúc **bình thường** chuyện gì xảy ra?
3. Vì sao tuyến duy nhất trên R-ISP phải là `/8` mà không gộp được hẹp hơn?

## 🏆 Thử thách thêm (không chấm điểm)

1. Thêm xác thực MD5 trên hai đường nối của R-CORE.
2. Đặt `auto-cost reference-bandwidth 1000` trên ba router và đọc lại cost.

## 📤 Nộp bài

Trong `bai-lam/c4-kt/`:

| File | Nội dung |
|---|---|
| `mang.pkt`, `so-do.png` | File Packet Tracer và ảnh sơ đồ |
| `loi-ospf.md` | 3 lỗi trong cấu hình của đồng nghiệp |
| `ospf-neighbor.txt`, `protocols.txt` | OSPF sau khi sửa |
| `ping.txt`, `CORE-route.txt` | Kết nối và bảng định tuyến R-CORE |
| `kho-route-truoc.txt`, `du-phong.txt` | Đường 4G lúc bình thường và lúc dùng |
| `ipv6.txt` | IPv6 của kho |
| `CORE-run.txt`, `KHO-run.txt`, `XUONG-run.txt`, `ISP-run.txt` | Cấu hình cuối |
| `cau-hoi.md` | Trả lời 3 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | [c4-b1] R-CORE có C/L cho Lo1, hai đường nối và đường ISP; có tuyến `O` tới 10.20.10.0/24, 10.20.20.0/24; `Gateway of last resort is 198.51.100.41` | `CORE-route.txt` | 5 |
| 2 | [c4-b3 + c4-b4] R-CORE, R-KHO: tiến trình 10, area 0, đúng cổng (không có G0/2 nào, không có 198.51.100.40/29), RID 10.0.0.1 và 10.0.0.2 | `protocols.txt`, `CORE-run.txt`, `KHO-run.txt` | 10 |
| 3 | [c4-b3] R-CORE có 2 neighbor `FULL` là 10.0.0.2 và 10.0.0.3 | `ospf-neighbor.txt` | 10 |
| 4 | [c4-b4] Passive đúng ba cổng: R-CORE Lo1, R-KHO G0/1, R-XUONG G0/1 | `protocols.txt` | 5 |
| 5 | [c4-b3 + c4-b5] Lỗi dòng `network` của đường nối: chỉ ra area 1 khác area 0 của R-CORE, sửa về area 0 | `loi-ospf.md`, `XUONG-run.txt` | 8 |
| 6 | [c4-b3 + c4-b5] Lỗi dòng `network` của LAN: wildcard `0.0.0.0` chỉ khớp IP `.0`, sửa thành `0.0.0.255` (hoặc `10.20.20.1 0.0.0.0`) | `loi-ospf.md`, `XUONG-run.txt` | 8 |
| 7 | [c4-b4 + c4-b5] Lỗi passive: G0/0 là cổng nối router nên mất hello, sửa thành passive G0/1 | `loi-ospf.md`, `XUONG-run.txt` | 8 |
| 8 | [c4-b2 + c4-b4] R-CORE có default static tới 198.51.100.41 và `default-information originate`; R-KHO, R-XUONG có `O*E2 0.0.0.0/0`; 5 ping đều thành công | `CORE-run.txt`, `kho-route-truoc.txt`, `du-phong.txt`, `ping.txt` | 10 |
| 9 | [c4-b2] R-ISP có đúng một tuyến `10.0.0.0 255.0.0.0 198.51.100.42` | `ISP-run.txt` | 5 |
| 10 | [c4-b2 + c4-b3] Tuyến dự phòng AD > 110 trên R-KHO (tới 10.20.20.0/24 via .26) và R-XUONG (tới 10.20.10.0/24 via .25); lúc thường không có trong bảng, tracert qua 10.255.255.17; khi tắt G0/0 thì có `S ... [AD/0]` trên cả hai, tracert qua 10.255.255.26 | `kho-route-truoc.txt`, `du-phong.txt`, `*-run.txt` | 15 |
| 11 | [c4-b5] R-KHO `::/0` via `2001:DB8:20:F0::1`, R-CORE có `2001:DB8:20:10::/64` via `...F0::2`; PC-KHO có địa chỉ `2001:DB8:20:10:...`, ping `2001:db8:20:1::1` thành công | `ipv6.txt` | 10 |
| 12 | [c4-b1 + c4-b2] Câu 1: dòng `O 10.20.20.0/24 [110/...]`, tĩnh không vào vì AD lớn hơn 110; câu 2: OSPF mất tuyến nên tuyến AD cao vào thay, AD 100 thì tĩnh thắng OSPF ngay cả lúc bình thường (lưu lượng luôn đi 4G); câu 3: 10.20.x và 10.255.x chỉ chung octet đầu | `cau-hoi.md` | 6 |
| | **Tổng** | | **100** |

## Sau khi xong

1. Nhờ Antigravity chấm theo [PROMPT-ANTIGRAVITY.md](../../PROMPT-ANTIGRAVITY.md), điểm được ghi vào dòng `c4-kt` trong Excel.
2. **Dưới 80%**: xem tiêu chí chưa đạt, mỗi tiêu chí có nhãn mã bài (ví dụ `[c4-b3]`). Ôn lại đúng các bài đó, xoá cấu hình và làm lại bài kiểm tra.
3. **Từ 80% trở lên**: báo Antigravity độ khó, mức tự tin (nhớ trừ nếu đã mở gợi ý), giờ làm. Rồi mở Claude Code gõ `/danh-gia-course 4`.
