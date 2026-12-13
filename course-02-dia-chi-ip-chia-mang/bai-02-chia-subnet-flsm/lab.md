# Lab c2-b2 · Bốn phòng, một khối /24

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** + vài lệnh trên **Kali** · Nộp bài vào `bai-lam/c2-b2/`

> **Tình huống:** Sao Mai thuê thêm tầng 4. Tổng công ty cấp cho tầng này khối `10.10.0.0/24` và yêu cầu: **bốn phòng, bốn subnet bằng nhau**, theo thứ tự Kế toán, Kinh doanh, IT, Kho. Mỗi phòng tối đa 50 thiết bị. Kho chưa có máy nào, subnet của Kho để dự phòng. Router chỉ có 3 cổng nên tạm nối 3 phòng đầu. Tuần sau, bộ phận an ninh gửi sang một danh sách IP lạ trong log và hỏi "các máy này ở phòng nào?"

## Sơ đồ

```text
                          R-SaoMai (2911)
             G0/0 ┌───────────┼───────────┐ G0/2
                  │         G0/1          │
             SW-KeToan  SW-KinhDoanh    SW-IT
                  │           │         │      │
             PC-KeToan  PC-KinhDoanh  PC-IT  PC-IT2
```

| Thiết bị | Cổng | IPv4 | Default gateway |
|---|---|---|---|
| R-SaoMai (2911) | G0/0 | host **đầu tiên** của subnet 0 (Kế toán) | |
| R-SaoMai | G0/1 | host đầu tiên của subnet 1 (Kinh doanh) | |
| R-SaoMai | G0/2 | host đầu tiên của subnet 2 (IT) | |
| PC-KeToan | | host **thứ 10** của subnet 0 | gateway của subnet |
| PC-KinhDoanh | | host thứ 10 của subnet 1 | gateway của subnet |
| PC-IT | | host thứ 10 của subnet 2 | gateway của subnet |
| PC-IT2 | | (nhiệm vụ 6) | gateway của subnet |

"Host thứ 10" = địa chỉ mạng + 10. Bạn tự tính mọi con số. Switch `2960-24TT` không cần cấu hình.

## Chuẩn bị

Tạo file Packet Tracer mới, lưu `bai-lam/c2-b2/mang.pkt`. Phần tính toán làm trên giấy trước.

## Nhiệm vụ

### Nhiệm vụ 1: Tính kế hoạch

Tạo `bai-lam/c2-b2/bang-dia-chi.md` gồm:

1. Bốn dòng trả lời: cần mượn **bao nhiêu bit**, prefix và **mask mới**, **block size**, **số host** mỗi subnet. Kiểm tra kế hoạch đủ cho phòng 50 thiết bị.
2. **Bảng subnet**: Subnet (0–3) | Phòng | Địa chỉ mạng/prefix | Host đầu – host cuối | Broadcast | Gateway.
3. **Bảng thiết bị**: điền IP thật cho mọi dòng của bảng ở trên (trừ PC-IT2).

<details><summary>💡 Gợi ý 1</summary>Cần 4 subnet: 2 mũ mấy thì ≥ 4? Rồi kiểm số host còn lại có ≥ 50 không.</details>
<details><summary>💡 Gợi ý 2</summary>Block size = 256 − octet cuối của mask. Các địa chỉ mạng là 0, block, 2×block, 3×block.</details>

### Nhiệm vụ 2: Tự kiểm lại trên Kali

**Sau khi** bảng subnet đã xong, chạy trên Kali:

```bash
python3 -c "import ipaddress; [print(s, s.netmask, s.broadcast_address) for s in ipaddress.ip_network('10.10.0.0/24').subnets(new_prefix=26)]" > kali-subnets.txt
```

Chép `kali-subnets.txt` sang `bai-lam/c2-b2/`. Khác bảng của bạn thì sửa bảng, nhưng ghi lại chỗ sai ở câu 6.

### Nhiệm vụ 3: Dựng mạng và cấu hình router

Dựng đúng sơ đồ (chưa cần PC-IT2), đổi tên thiết bị. Trên R-SaoMai: hostname, ba cổng theo bảng thiết bị, mỗi cổng một `description` ghi tên phòng (không dấu). Lưu cấu hình. Copy `show running-config` vào `R-run.txt`, `show ip route` vào `R-route.txt`.

### Nhiệm vụ 4: Cấu hình PC và kiểm tra

Đặt IP, mask, gateway cho 3 PC. Từ **PC-IT** ping: gateway của mình, gateway của Kế toán, PC-KeToan, PC-KinhDoanh. Tất cả phải có `Reply`. Copy vào `ping.txt`.

### Nhiệm vụ 5: Danh sách IP lạ

Bộ phận an ninh gửi 6 địa chỉ thấy trong log, tất cả dùng mask `/26` của tầng 4:

```text
10.10.0.100   10.10.0.63   10.10.0.129   10.10.0.200   10.10.0.64   10.10.0.45
```

Trong `cau-hoi.md` (tạo mới), mục **Câu 2**, kẻ bảng: Địa chỉ | Thuộc subnet nào (mạng/prefix) | Phòng | Là gì (host, gateway, địa chỉ mạng, broadcast). Đánh dấu địa chỉ nào **đáng ngờ nhất** và nói vì sao.

<details><summary>💡 Gợi ý</summary>Không phải mọi địa chỉ đều là "máy". Có địa chỉ là địa chỉ mạng, có địa chỉ là broadcast. Và có một phòng hiện chưa có máy nào...</details>

### Nhiệm vụ 6: Máy mới của phòng IT

1. Thêm **PC-IT2**, cắm vào SW-IT. Đặt **cố ý** IP `10.10.0.200`, mask `/26`, gateway là gateway của IT.
2. Từ PC-IT ping PC-IT2, rồi từ PC-IT2 ping PC-KeToan. Copy cả hai vào `ping-loi.txt`.
3. Tìm lỗi. Đổi PC-IT2 thành **host thứ 20** của subnet IT, ping lại cả hai. Thêm kết quả vào cuối `ping-loi.txt`, kèm dòng `--- sau khi sửa ---`.

<details><summary>💡 Gợi ý</summary>Đọc kỹ thông báo lỗi ở PC-IT: ai trả lời, nói gì? So với các mạng <code>C</code> trong <code>R-route.txt</code>.</details>

### Nhiệm vụ 7: Trả lời câu hỏi

Trong `bai-lam/c2-b2/cau-hoi.md`:

1. Nếu tổng công ty bắt chia `/27` thay vì `/26`: bao nhiêu subnet, mỗi subnet bao nhiêu host? Còn đủ cho phòng 50 thiết bị không?
2. (bảng ở nhiệm vụ 5)
3. Nhiệm vụ 6: PC-IT nhận thông báo gì, từ địa chỉ nào? Vì sao router trả lời như vậy?
4. Subnet 3 (Kho): dải host, broadcast. Khi Kho có máy và router có thêm cổng, gateway của Kho là gì?
5. Ban giám đốc muốn thêm phòng thứ 5 và thứ 6, mỗi phòng 50 thiết bị, vẫn trong `10.10.0.0/24`. Được không? Vì sao?
6. Bảng của bạn có sai chỗ nào so với `kali-subnets.txt` không? Nếu có, sai ở bước nào?

## 🏆 Thử thách thêm (không chấm điểm)

1. Trên R-SaoMai, thử gán địa chỉ `10.10.0.127 255.255.255.192` cho một cổng loopback (`interface loopback 0`). IOS báo gì?
2. Viết lại bảng subnet nếu tầng 4 được cấp `172.16.40.0/24` và cần 8 phòng.

## 📤 Nộp bài

Trong `bai-lam/c2-b2/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer (PC-IT2 đã sửa) |
| `bang-dia-chi.md` | Phép tính, bảng subnet, bảng thiết bị |
| `kali-subnets.txt` | Output kiểm lại bằng `python3` |
| `R-run.txt`, `R-route.txt` | `show running-config`, `show ip route` của router |
| `ping.txt` | Ping từ PC-IT tới 4 đích |
| `ping-loi.txt` | Ping khi PC-IT2 sai và sau khi sửa |
| `cau-hoi.md` | Trả lời 6 câu (câu 2 là bảng) |

## ✅ Tiêu chí chấm

> Bảng này có ý đáp án để AI chấm. Làm xong hẵng đọc.

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Mượn 2 bit, `/26` = 255.255.255.192, block 64, 62 host mỗi subnet (đủ 50) | `bang-dia-chi.md` | 10 |
| 2 | Bảng subnet đúng: `.0/26` (.1–.62, bc .63), `.64/26` (.65–.126, bc .127), `.128/26` (.129–.190, bc .191), `.192/26` (.193–.254, bc .255), gán đúng thứ tự phòng | `bang-dia-chi.md` | 15 |
| 3 | Bảng thiết bị: G0/0 `.1`, G0/1 `.65`, G0/2 `.129`; PC-KeToan `.10`, PC-KinhDoanh `.74`, PC-IT `.138` | `bang-dia-chi.md` | 10 |
| 4 | Ba cổng đúng IP, mask 255.255.255.192, có `description`; bảng định tuyến có 3 dòng `C` `.0/26`, `.64/26`, `.128/26` | `R-run.txt`, `R-route.txt` | 15 |
| 5 | Có `python3` thật liệt kê 4 subnet | `kali-subnets.txt` | 5 |
| 6 | PC-IT ping được 4 đích (cho phép mất gói đầu) | `ping.txt` | 10 |
| 7 | Có ping lỗi khi PC-IT2 là `.200`; sau khi sửa PC-IT2 là `10.10.0.148`, ping thành công cả hai | `ping-loi.txt` | 10 |
| 8 | Câu 1: 8 subnet, 30 host, không đủ 50; câu 4: Kho `.193–.254`, bc `.255`, gateway `10.10.0.193` | `cau-hoi.md` | 10 |
| 9 | Câu 2: `.100` Kinh doanh (host); `.63` broadcast Kế toán; `.129` gateway IT; `.200` thuộc Kho, **đáng ngờ** vì Kho chưa có máy; `.64` địa chỉ mạng Kinh doanh; `.45` Kế toán. Câu 3: `Destination host unreachable` từ `10.10.0.129` vì router không có mạng `10.10.0.192/26` | `cau-hoi.md` | 10 |
| 10 | Câu 5: không, `/24` chia `/26` chỉ có 4 subnet, cần khối mới hoặc chia lại (VLSM, bài sau); câu 6 trung thực | `cau-hoi.md` | 5 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Nếu bạn nhầm subnet thứ mấy (đếm từ 1 thay vì từ 0), ghi lại: lỗi này hay quay lại ở bài kiểm tra.
