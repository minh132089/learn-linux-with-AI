# Lab c2-kt · Bảng địa chỉ cho chi nhánh Đà Nẵng

> 📖 Ôn tập: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer**, phần tính toán trên giấy · Nộp bài vào `bai-lam/c2-kt/`

> **Tình huống:** Sao Mai mở **chi nhánh Đà Nẵng**. Tổng công ty giao cho bạn toàn bộ kế hoạch địa chỉ của chi nhánh: IPv4 cho bốn phòng, đường nối về trụ sở, IPv6 cho từng mạng. Bạn còn phải dựng router chi nhánh để chứng minh kế hoạch chạy, xử lý một máy "không vào được mạng", và soát giúp bảng địa chỉ chi nhánh Hải Phòng do một đồng nghiệp lập mà sếp nghi có sai sót.

## Luật chơi

- Làm **sau khi** đã xong cả 5 bài của Course 2. Thời gian gợi ý: **90–120 phút**.
- Lần đầu làm: **không** mở lại bài học, không dùng trang tính subnet online. Chỉ dùng giấy bút, `?` trong CLI và `--help`/`man` trên Kali. Bước kiểm bằng `python3` không có trong bài này.
- Đạt từ **80/100** là qua course.
- Mỗi nhiệm vụ có tối đa **một** gợi ý. Mở gợi ý thì tự hạ điểm "tự tin" khi báo Antigravity.

## Dữ liệu tổng công ty cấp

| Mục | Giá trị |
|---|---|
| Khối IPv4 cho LAN chi nhánh | `172.16.20.0/23` |
| Nhu cầu (số thiết bị) | Kinh doanh 200 · Kho 90 · Kế toán 40 · IT 12 |
| Đường nối WAN | Chia `10.255.255.0/24` thành các `/30`. Trụ sở đã dùng **4 subnet đầu**. Chi nhánh lấy subnet `/30` **tiếp theo**: R-DaNang lấy host đầu, R-HQ lấy host thứ hai |
| Khối IPv6 của Sao Mai | `2001:db8:acad::/48` |
| Subnet ID IPv6 của chi nhánh | `20`, `21`, `22`, `23` (hex), cấp theo **cùng thứ tự** với kế hoạch IPv4 của bạn |
| Địa chỉ router | IPv4: host đầu của mỗi mạng · IPv6: `::1` của mỗi mạng, link-local `fe80::1` |

## Sơ đồ

```text
  PC-KD1 ── SW-KinhDoanh ── G0/0 ┐
                                 [R-DaNang] G0/2 ─────── G0/0 [R-HQ]
  PC-IT1 ─┬─ SW-IT ──────── G0/1 ┘          (đường nối WAN)
  PC-Moi ─┘
```

| Thiết bị | IPv4 | IPv6 |
|---|---|---|
| R-DaNang G0/0 | gateway mạng Kinh doanh | `::1` của mạng Kinh doanh + `fe80::1` |
| R-DaNang G0/1 | gateway mạng IT | `::1` của mạng IT + `fe80::1` |
| R-DaNang G0/2 | host đầu của đường nối | (không cần) |
| R-HQ G0/0 | host thứ hai của đường nối | (không cần) |
| PC-KD1 | host thứ 10 của Kinh doanh | Automatic |
| PC-IT1 | host thứ 5 của IT | Automatic |
| PC-Moi | DHCP (nhiệm vụ 7) | |

## Chuẩn bị

Tạo file mới, lưu `bai-lam/c2-kt/mang.pkt`. Mọi bảng tính ghi vào `bai-lam/c2-kt/bang-dia-chi.md`.

## Nhiệm vụ

### Nhiệm vụ 1 · Bảng địa chỉ IPv4 (VLSM) · [c2-b1 + c2-b3]

Trong `bang-dia-chi.md`, mục **IPv4**: bảng theo thứ tự cấp phát, cột Mạng | Nhu cầu | Prefix | Mask dạng chấm | Địa chỉ mạng | Host đầu – cuối | Broadcast | Gateway. Bắt đầu từ `172.16.20.0`.

<details><summary>💡 Gợi ý</summary>Mạng 200 thiết bị cần trọn một <code>/24</code>. Ba mạng còn lại nằm trong <code>/24</code> thứ hai.</details>

### Nhiệm vụ 2 · Đường nối WAN · [c2-b2]

Mục **WAN**: `10.255.255.0/24` chia `/30` được bao nhiêu subnet? Subnet của chi nhánh là gì (mạng, hai host, broadcast)? Ghi rõ IP của R-DaNang và R-HQ.

### Nhiệm vụ 3 · Tuyến tổng hợp và phần còn trống · [c2-b3]

Mục **Summary**: R-HQ cần **một** tuyến duy nhất trỏ về mọi LAN của chi nhánh. Prefix đó là gì? Giải thích bằng nhị phân. Liệt kê phần địa chỉ IPv4 **còn trống** trong khối chi nhánh (dạng mạng/prefix).

### Nhiệm vụ 4 · IPv6 cho từng mạng · [c2-b5]

Mục **IPv6**: với bốn mạng LAN, ghi prefix `/64` và địa chỉ router, **viết gọn đúng chuẩn**.

### Nhiệm vụ 5 · Dựng R-DaNang · [c2-b1 + c2-b3 + c2-b5]

Dựng sơ đồ, đổi tên thiết bị. Cấu hình R-DaNang (IPv4 + IPv6 trên G0/0, G0/1; IPv4 trên G0/2) và R-HQ (chỉ G0/0) theo bảng của bạn, có `description`. Lưu cấu hình. Copy từ R-DaNang:

- `show running-config` → `R-run.txt`
- `show ip interface brief` → `R-ip-int-br.txt`
- `show ipv6 interface brief` → `R-ipv6-br.txt`

### Nhiệm vụ 6 · Kiểm tra kết nối · [c2-b2 + c2-b3 + c2-b5]

Đặt địa chỉ cho PC-KD1, PC-IT1. Chạy `ipconfig` trên PC-KD1, copy vào `pc-kd1-ipconfig.txt`. Copy vào `ping.txt`:

- Từ PC-KD1: ping IPv4 tới PC-IT1, ping IPv6 tới địa chỉ global của PC-IT1.
- Từ R-DaNang: ping R-HQ.

### Nhiệm vụ 7 · Máy không vào mạng và log lạ · [c2-b4]

1. PC-Moi (cắm vào SW-IT) để IPv4 **DHCP**. Chạy `ipconfig`, copy vào `apipa.txt`.
2. Trong `cau-hoi.md`, mục **Câu 1**: giải thích địa chỉ PC-Moi nhận được, vì sao, và chi nhánh còn thiếu gì.
3. Mục **Câu 2**: phân loại 6 địa chỉ trong log của chi nhánh (private, public, loopback, APIPA, CGNAT, multicast...):

```text
172.31.255.1   172.15.0.1   169.254.10.10   100.100.1.1   224.0.0.6   127.1.1.1
```

### Nhiệm vụ 8 · Soát bảng địa chỉ Hải Phòng · [c2-b1 + c2-b2 + c2-b3]

Đồng nghiệp lập bảng cho chi nhánh Hải Phòng (khối `172.16.30.0/24`):

| # | Mạng | Địa chỉ mạng | Thiết bị | IP thiết bị | Gateway đặt trên thiết bị |
|---|---|---|---|---|---|
| 1 | Kinh doanh | 172.16.30.0/25 | PC-HP1 | 172.16.30.20 | 172.16.30.1 |
| 2 | Kinh doanh | 172.16.30.0/25 | PC-HP2 | 172.16.30.100 | 172.16.30.129 |
| 3 | Kho | 172.16.30.128/26 | PC-Kho1 | 172.16.30.150 | 172.16.30.129 |
| 4 | Kế toán | 172.16.30.160/27 | PC-KT1 | 172.16.30.170 | 172.16.30.161 |
| 5 | IT | 172.16.30.224/28 | May-In-IT | 172.16.30.239 | 172.16.30.225 |
| 6 | Camera | 172.16.30.240/29 | Cam-01 | 172.16.30.245 | 172.16.30.241 |
| 7 | Đường nối | 172.16.30.248/30 | R-HP / R-HQ | .249 / .250 | |

Bảng có đúng **3 lỗi**. Tạo `tim-loi.md`: với mỗi lỗi ghi số dòng, lỗi kiểu gì, hậu quả khi chạy thật, và cách sửa cụ thể (nếu phải đổi mạng thì chọn mạng trong phần còn trống của khối Hải Phòng).

<details><summary>💡 Gợi ý</summary>Ba kiểu lỗi khác nhau: một lỗi về chồng lấn, một lỗi về địa chỉ không được gán cho máy, một lỗi về gateway.</details>

### Nhiệm vụ 9 · Hai câu IPv6 ngắn · [c2-b5]

Trong `cau-hoi.md`:

- **Câu 3**: viết gọn `2001:0db8:0000:0000:0000:0000:0a00:0001` và mở rộng `fd00:12::1`.
- **Câu 4**: tính Interface ID EUI-64 từ MAC `5C26.0A12.3456`, ghi các bước.

## 📤 Nộp bài

Trong `bai-lam/c2-kt/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer |
| `bang-dia-chi.md` | Mục IPv4, WAN, Summary, IPv6 |
| `R-run.txt`, `R-ip-int-br.txt`, `R-ipv6-br.txt` | Cấu hình và trạng thái R-DaNang |
| `pc-kd1-ipconfig.txt` | `ipconfig` của PC-KD1 |
| `ping.txt` | Ping IPv4, IPv6 và ping R-HQ |
| `apipa.txt` | `ipconfig` của PC-Moi |
| `tim-loi.md` | 3 lỗi của bảng Hải Phòng |
| `cau-hoi.md` | Câu 1–4 |

## ✅ Tiêu chí chấm

> Bảng này có ý đáp án để AI chấm. Làm xong hẵng đọc.

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | [c2-b3] Thứ tự và địa chỉ mạng đúng: Kinh doanh `172.16.20.0/24`, Kho `172.16.21.0/25`, Kế toán `172.16.21.128/26`, IT `172.16.21.192/28` | `bang-dia-chi.md` | 12 |
| 2 | [c2-b1 + c2-b3] Mask, gateway, dải host, broadcast đúng cả 4 dòng: Kinh doanh `255.255.255.0`, gw `20.1`, bc `20.255`; Kho `255.255.255.128`, gw `21.1`, bc `21.127`; Kế toán `255.255.255.192`, gw `21.129`, bc `21.191`; IT `255.255.255.240`, gw `21.193`, bc `21.207` (dải host từ gateway tới broadcast − 1) | `bang-dia-chi.md` | 10 |
| 3 | [c2-b2] 64 subnet `/30`; chi nhánh `10.255.255.16/30`: R-DaNang `.17`, R-HQ `.18`, broadcast `.19` | `bang-dia-chi.md` | 6 |
| 4 | [c2-b3] Summary `172.16.20.0/23`, giải thích bằng bit chung; còn trống `172.16.21.208/28` và `172.16.21.224/27` | `bang-dia-chi.md` | 6 |
| 5 | [c2-b5] IPv6: Kinh doanh `2001:db8:acad:20::/64`, Kho `:21::/64`, Kế toán `:22::/64`, IT `:23::/64`; router `::1`; viết gọn đúng | `bang-dia-chi.md` | 8 |
| 6 | [c2-b1 + c2-b3] R-DaNang: G0/0 `172.16.20.1 255.255.255.0`, G0/1 `172.16.21.193 255.255.255.240`, G0/2 `10.255.255.17 255.255.255.252`, cả ba `up/up` | `R-run.txt`, `R-ip-int-br.txt` | 10 |
| 7 | [c2-b5] Có `ipv6 unicast-routing`; G0/0 `2001:DB8:ACAD:20::1`, G0/1 `2001:DB8:ACAD:23::1`, link-local `FE80::1`; PC-KD1 có địa chỉ `2001:DB8:ACAD:20:...` tự lấy | `R-run.txt`, `R-ipv6-br.txt`, `pc-kd1-ipconfig.txt` | 8 |
| 8 | [c2-b2 + c2-b3 + c2-b5] PC-KD1 ping được PC-IT1 (`172.16.21.197`) cả IPv4 lẫn IPv6; R-DaNang ping được `10.255.255.18` | `ping.txt` | 10 |
| 9 | [c2-b4] PC-Moi có `169.254.x.y/16`; câu 1: không xin được DHCP nên tự gán APIPA, chi nhánh chưa có máy chủ DHCP | `apipa.txt`, `cau-hoi.md` | 6 |
| 10 | [c2-b4] Câu 2: private; public (`172.15` ngoài dải); APIPA; CGNAT; multicast (OSPF); loopback | `cau-hoi.md` | 8 |
| 11 | [c2-b1 + c2-b2 + c2-b3] Đủ 3 lỗi: dòng 2 gateway `.129` ngoài mạng `.0/25` (sửa `.1`); dòng 4 Kế toán `.160/27` chồng Kho `.128/26` (sửa `172.16.30.192/27`, gateway `.193`); dòng 5 `.239` là broadcast của `.224/28` (sửa host `.226–.238`). Mỗi lỗi có hậu quả và cách sửa | `tim-loi.md` | 12 |
| 12 | [c2-b5] Câu 3: `2001:db8::a00:1`, `fd00:0012:0000:0000:0000:0000:0000:0001`; câu 4: `5E26:0AFF:FE12:3456` (`5C` → `5E`) | `cau-hoi.md` | 4 |
| | **Tổng** | | **100** |

## Sau khi xong

1. Nhờ Antigravity chấm (Lời nhắc 1 trong [PROMPT-ANTIGRAVITY.md](../../PROMPT-ANTIGRAVITY.md)). Điểm ghi vào dòng `c2-kt` trong Excel.
2. **Dưới 80%**: xem các tiêu chí chưa đạt, mỗi tiêu chí có nhãn bài (ví dụ `[c2-b3]`). Ôn lại đúng bài đó, làm lại lab của bài, rồi làm lại bài kiểm tra này sau ít nhất một ngày.
3. **Từ 80%**: báo Antigravity độ khó, mức tự tin (nhớ trừ nếu đã mở gợi ý), giờ làm và chỗ vướng. Sau đó mở Claude Code, gõ `/danh-gia-course 2`.
