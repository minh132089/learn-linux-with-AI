# Lab c2-b1 · Ba phòng, ba mask lẻ

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** + vài lệnh trên **Kali** · Nộp bài vào `bai-lam/c2-b1/`

> **Tình huống:** Sao Mai chuyển sang văn phòng mới. Anh trưởng IT cũ để lại một tờ giấy: "router chia `10.10.1.0/24` thành ba mạng cho Kế toán, Kinh doanh và IT, mỗi mạng một mask khác nhau", rồi nghỉ việc. Bạn phải dựng lại đúng như vậy. Ngày đầu, một nhân viên IT mới tự đặt IP cho máy mình "cho giống máy bên cạnh" và kêu không vào được mạng...

## Sơ đồ

```text
                         R-SaoMai (2911)
            G0/0 ┌──────────┼──────────┐ G0/2
                 │        G0/1         │
            SW-KeToan  SW-KinhDoanh   SW-IT
                 │          │        │      │
            PC-KeToan  PC-KinhDoanh  PC-IT  PC-Moi
```

| Thiết bị | Cổng | IPv4 | Prefix | Default gateway |
|---|---|---|---|---|
| R-SaoMai (2911) | G0/0 | 10.10.1.1 | /25 | |
| R-SaoMai | G0/1 | 10.10.1.129 | /26 | |
| R-SaoMai | G0/2 | 10.10.1.193 | /27 | |
| PC-KeToan | | 10.10.1.10 | /25 | 10.10.1.1 |
| PC-KinhDoanh | | 10.10.1.140 | /26 | 10.10.1.129 |
| PC-IT | | 10.10.1.200 | /27 | 10.10.1.193 |
| PC-Moi | | (nhiệm vụ 6) | /27 | 10.10.1.193 |

Bảng chỉ ghi prefix: **bạn tự đổi ra mask dạng chấm** khi cấu hình. Ba switch `2960-24TT` không cần cấu hình. PC cắm cổng Fa0/x, router cắm cổng Gi0/1 của mỗi switch.

## Chuẩn bị

1. Lấy giấy bút. Phần tính tay làm **trước**, không dùng công cụ online.
2. Tạo file Packet Tracer mới, lưu `bai-lam/c2-b1/mang.pkt`.

## Nhiệm vụ

### Nhiệm vụ 1: Khởi động bằng tay

Tạo `bai-lam/c2-b1/cau-hoi.md`, mục **Phần 1**, điền hai bảng sau. Ghi cả bước làm (ví dụ dòng AND, hoặc block size).

**Bảng A: đổi**

| # | Đề | Kết quả |
|---|---|---|
| a | 200 → nhị phân | |
| b | 10110110 → thập phân | |
| c | 01011101 → thập phân | |
| d | 255.255.255.224 → prefix | |
| e | /21 → mask dạng chấm | |
| f | 255.255.255.160 có phải mask hợp lệ? Vì sao? | |
| g | /30 → mask dạng chấm | |

**Bảng B: tìm mạng**

| Địa chỉ | Địa chỉ mạng | Broadcast | Host đầu – host cuối | Số host |
|---|---|---|---|---|
| 10.10.5.99/27 | | | | |
| 172.16.20.130/25 | | | | |
| 192.168.50.13/29 | | | | |
| 10.10.75.9/20 | | | | |

<details><summary>💡 Gợi ý 1</summary>Bảng B: trước hết tìm octet "thú vị" (octet mà mask không phải 0 hay 255). Với <code>/20</code> đó là octet thứ ba.</details>
<details><summary>💡 Gợi ý 2</summary>Block size = 256 − giá trị mask ở octet thú vị. Liệt kê các bội số của block, xem octet của IP rơi vào khoảng nào.</details>

### Nhiệm vụ 2: Kế hoạch ba mạng của router

Vẫn trong `cau-hoi.md`, mục **Phần 2**, điền **Bảng C** cho ba mạng ở sơ đồ: mạng của G0/0, G0/1, G0/2. Cột: Cổng | Địa chỉ mạng/prefix | Mask dạng chấm | Broadcast | Host đầu – host cuối. Kiểm tra ba mạng **không chồng lên nhau**.

### Nhiệm vụ 3: Dựng mạng và cấu hình router

Dựng đúng sơ đồ, đổi tên thiết bị. Trên R-SaoMai: hostname, ba cổng theo bảng (mask do bạn đổi ở nhiệm vụ 2), mỗi cổng có `description`. Lưu cấu hình. Copy `show running-config` vào `R-run.txt` và `show ip route` vào `R-route.txt`.

<details><summary>💡 Gợi ý</summary>Dây vẫn đỏ phía router: cổng router mặc định tắt (đã học ở c1-b5).</details>

### Nhiệm vụ 4: Cấu hình PC và kiểm tra

Đặt IP cho PC-KeToan, PC-KinhDoanh, PC-IT theo bảng. Từ **PC-IT** ping lần lượt: gateway của mình, PC-KeToan, PC-KinhDoanh. Cả ba phải có `Reply`. Copy vào `ping.txt`.

### Nhiệm vụ 5: Thử một mask sai

Trên R-SaoMai, vào `interface g0/2`, gõ thử `ip address 10.10.1.193 255.255.255.160`. Copy lệnh và phản hồi của IOS vào `bad-mask.txt`. Nếu IOS lỡ nhận lệnh, gõ lại ngay mask đúng của G0/2.

### Nhiệm vụ 6: Sự cố của nhân viên mới

1. Thêm **PC-Moi**, cắm vào SW-IT. Đặt **cố ý** như nhân viên mới đã làm: IP `10.10.1.180`, prefix `/27`, gateway `10.10.1.193`.
2. Từ PC-IT ping PC-Moi, rồi từ PC-Moi ping PC-IT. Copy cả hai vào `ping-loi.txt`.
3. Dùng phép AND hoặc block size để tìm lỗi. Đổi IP của PC-Moi thành một host hợp lệ của mạng IT (không trùng máy khác), ping lại hai chiều. Thêm kết quả vào cuối `ping-loi.txt`, kèm một dòng `--- sau khi sửa ---`.

<details><summary>💡 Gợi ý 1</summary><code>.180</code> và <code>.200</code> trông gần nhau. Nhưng với <code>/27</code> (block 32), mỗi số thuộc khoảng nào?</details>
<details><summary>💡 Gợi ý 2</summary>Gói trả lời từ PC-IT tới <code>10.10.1.180</code> đi qua router. Router tra bảng định tuyến: <code>10.10.1.180</code> khớp mạng <code>C</code> nào trong <code>R-route.txt</code>, ra cổng nào?</details>

### Nhiệm vụ 7: Tự kiểm lại trên Kali

**Sau khi** đã điền xong Bảng B bằng tay, chạy trên Kali:

```bash
for a in 10.10.5.99/27 172.16.20.130/25 192.168.50.13/29 10.10.75.9/20; do
  python3 -c "import ipaddress,sys; n=ipaddress.ip_interface(sys.argv[1]).network; print(sys.argv[1], '->', n, n.netmask, 'bc', n.broadcast_address, 'host', n.num_addresses-2)" "$a"
done > kali-kiemtra.txt
```

Chép `kali-kiemtra.txt` sang `bai-lam/c2-b1/`. **Không sửa** Bảng B cho khớp: sai thì để nguyên, ghi nhận xét ở câu 4 dưới đây.

### Nhiệm vụ 8: Trả lời câu hỏi

Trong `cau-hoi.md`, mục **Phần 3**:

1. `10.10.1.180/27` thuộc mạng nào? Theo `R-route.txt`, router coi `10.10.1.180` nằm sau cổng nào? Từ đó giải thích vì sao ping ở nhiệm vụ 6 thất bại.
2. Theo `bad-mask.txt`, IOS phản ứng thế nào với mask `255.255.255.160`? Viết 160 ra nhị phân để giải thích.
3. `R-route.txt` có dòng `10.0.0.0/8 is variably subnetted, ... subnets, ... masks`. Có bao nhiêu subnet, bao nhiêu mask, là những mask nào?
4. So `kali-kiemtra.txt` với Bảng B của bạn: câu nào sai (nếu có), sai ở bước nào?
5. Một luật tường lửa cho phép `10.10.1.192/27` vào máy chủ kế toán. PC-KinhDoanh (`10.10.1.140`) có lọt qua không? Nếu ai đó gõ nhầm luật thành `/26`, luật mở cho dải địa chỉ nào?

## 🏆 Thử thách thêm (không chấm điểm)

1. Thử gán `10.10.1.128 255.255.255.192` cho một cổng còn trống. IOS báo gì? Vì sao?
2. Trên Kali, viết một dòng `python3` in ra mask dạng chấm của mọi prefix từ `/8` đến `/30`. So với bảng bạn thuộc.

## 📤 Nộp bài

Trong `bai-lam/c2-b1/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer (PC-Moi đã sửa) |
| `R-run.txt`, `R-route.txt` | `show running-config`, `show ip route` của router |
| `ping.txt` | Ping từ PC-IT tới 3 đích |
| `bad-mask.txt` | Lệnh mask sai và phản hồi của IOS |
| `ping-loi.txt` | Ping hai chiều PC-IT ↔ PC-Moi, trước và sau khi sửa |
| `kali-kiemtra.txt` | Output kiểm lại bằng `python3` |
| `cau-hoi.md` | Phần 1 (Bảng A, B), Phần 2 (Bảng C), Phần 3 (5 câu) |

## ✅ Tiêu chí chấm

> Bảng này có ý đáp án để AI chấm. Làm xong hẵng đọc.

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Bảng A đúng cả 7 ý: 11001000; 182; 93; /27; 255.255.248.0; không hợp lệ (bit 1 không liền); 255.255.255.252 | `cau-hoi.md` | 10 |
| 2 | Bảng B đúng cả 4 dòng: `.96/.127/.97–.126/30`; `.128/.255/.129–.254/126`; `.8/.15/.9–.14/6`; `10.10.64.0/10.10.79.255/10.10.64.1–10.10.79.254/4094` | `cau-hoi.md` | 15 |
| 3 | Bảng C: `10.10.1.0/25` (.1–.126, bc .127), `10.10.1.128/26` (.129–.190, bc .191), `10.10.1.192/27` (.193–.222, bc .223), mask dạng chấm đúng | `cau-hoi.md` | 10 |
| 4 | Ba cổng đúng IP với mask 255.255.255.128 / .192 / .224, có `description`, không còn `shutdown`; bảng định tuyến có 3 dòng `C` với /25, /26, /27 | `R-run.txt`, `R-route.txt` | 15 |
| 5 | PC-IT ping được gateway, PC-KeToan, PC-KinhDoanh (cho phép mất gói đầu) | `ping.txt` | 10 |
| 6 | Có ping thất bại hai chiều khi PC-Moi là `.180`; sau khi sửa (host trong `.194–.222`, không trùng) ping thành công | `ping-loi.txt` | 10 |
| 7 | Có output `python3` thật cho 4 địa chỉ | `kali-kiemtra.txt` | 5 |
| 8 | Câu 1: `.180/27` thuộc mạng `10.10.1.160/27`, không phải mạng IT; router thấy `.180` khớp `10.10.1.128/26` (G0/1) nên gửi trả lời ra phòng Kinh doanh, gói lạc | `cau-hoi.md` | 10 |
| 9 | Có `bad-mask.txt`; câu 2: 160 = 10100000, các bit 1 không liền nên không phải mask; câu 3: 6 subnet, 4 mask /25, /26, /27, /32 | `bad-mask.txt`, `cau-hoi.md` | 10 |
| 10 | Câu 4 trung thực, khớp `kali-kiemtra.txt`; câu 5: không lọt (`.140` thuộc `.128/26`); `/26` mở `10.10.1.192` → `.255`, gấp đôi | `cau-hoi.md` | 5 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Ghi rõ bạn mất bao lâu cho Bảng B: nếu quá 2 phút một dòng, hãy luyện thêm trước khi sang bài FLSM.
