# Lab c4-b1 · Bản đồ của router

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** + vài lệnh trên **Kali** · Nộp bài vào `bai-lam/c4-b1/`

> **Tình huống:** *Sao Mai* mở **chi nhánh 1**. Anh Tuấn (IT cũ) đã nghỉ, chỉ để lại một bản in bảng định tuyến của router chi nhánh và lời nhắn "nối hai router là chạy". Bạn nối thử R-HQ với R-CN1 thì PC chi nhánh **không vào được mạng trụ sở**. Trước khi sửa (bài c4-b2), bạn cần hiểu router đang "biết" gì và gói tin bị bỏ ở đâu.

## Phần A · Bảng định tuyến anh Tuấn để lại

```text
R-CU# show ip route
Gateway of last resort is 10.255.255.1 to network 0.0.0.0

     10.0.0.0/8 is variably subnetted, 7 subnets, 5 masks
S       10.10.0.0/16 [1/0] via 10.255.255.1
S       10.10.4.0/22 [1/0] via 10.255.255.10
O       10.10.5.0/24 [110/2] via 10.255.255.10, 00:12:41, GigabitEthernet0/2
C       10.255.255.0/30 is directly connected, GigabitEthernet0/0
L       10.255.255.2/32 is directly connected, GigabitEthernet0/0
C       10.255.255.8/30 is directly connected, GigabitEthernet0/2
L       10.255.255.9/32 is directly connected, GigabitEthernet0/2
     172.16.0.0/16 is variably subnetted, 4 subnets, 2 masks
C       172.16.1.0/24 is directly connected, GigabitEthernet0/1
L       172.16.1.1/32 is directly connected, GigabitEthernet0/1
O       172.16.2.0/24 [110/2] via 10.255.255.10, 00:12:41, GigabitEthernet0/2
O       172.16.3.0/24 [110/3] via 10.255.255.10, 00:12:41, GigabitEthernet0/2
                      [110/3] via 10.255.255.1, 00:12:41, GigabitEthernet0/0
S*   0.0.0.0/0 [1/0] via 10.255.255.1
```

## Phần B · Sơ đồ dựng trong Packet Tracer

```text
   R-HQ                                   R-CN1
 Lo1 10.10.1.1/24                                         172.16.1.0/24
 (LAN tru so gia lap)  G0/0 .1 ── 10.255.255.0/30 ── .2 G0/0   G0/1 .1 ── SW-CN1 ── PC-CN1 .10
```

| Thiết bị | Mẫu | Cổng | IPv4 | Mask | Gateway |
|---|---|---|---|---|---|
| R-HQ | 2911 | G0/0 | 10.255.255.1 | 255.255.255.252 | |
| R-HQ | | Loopback1 | 10.10.1.1 | 255.255.255.0 | |
| R-CN1 | 2911 | G0/0 | 10.255.255.2 | 255.255.255.252 | |
| R-CN1 | | G0/1 | 172.16.1.1 | 255.255.255.0 | |
| SW-CN1 | 2960-24TT | Gi0/1 nối R-CN1, Fa0/1 nối PC | | | |
| PC-CN1 | PC | | 172.16.1.10 | 255.255.255.0 | 172.16.1.1 |

> **Loopback1** là cổng ảo, luôn `up`, dùng để giả LAN trụ sở vì 2911 chỉ có 3 cổng Gigabit (các bài sau cần hết). Tạo bằng `interface loopback 1` rồi đặt IP như cổng thật.

## Chuẩn bị

Tạo file mới, lưu `bai-lam/c4-b1/mang.pkt`. Nối hai router bằng dây *Copper Cross-Over* (hoặc *Automatic*), router với switch bằng *Copper Straight-Through*. Nên làm cấu hình nền của c1-b3 (hostname, `enable secret`, `no ip domain-lookup`) cho cả hai router.

## Nhiệm vụ

### Nhiệm vụ 1: Đọc bảng định tuyến của anh Tuấn

Tạo `bai-lam/c4-b1/doc-bang.md`. Với mỗi IP đích, ghi **dòng được chọn** (prefix + mã) và **gửi đi đâu** (next-hop và cổng, hoặc "nối trực tiếp", hoặc "router tự nhận"):

| | IP đích | Dòng được chọn | Gửi đi đâu |
|---|---|---|---|
| a | 10.10.5.200 | | |
| b | 10.10.7.1 | | |
| c | 10.10.8.1 | | |
| d | 172.16.1.50 | | |
| e | 172.16.3.9 | | |
| f | 172.16.4.4 | | |
| g | 10.255.255.9 | | |
| h | 192.168.1.1 | | |

Thêm hai câu vào cuối file:

1. Gõ thêm `ip route 10.10.5.0 255.255.255.0 10.255.255.1`. Gói tới `10.10.5.200` giờ đi đâu? Vì sao?
2. Bỏ lệnh trên, gõ `ip route 10.10.5.128 255.255.255.128 10.255.255.1`. Gói tới `10.10.5.200` và tới `10.10.5.7` đi đâu?

<details><summary>💡 Gợi ý 1</summary>Với mỗi IP, liệt kê <b>mọi</b> dòng chứa nó (kể cả <code>0.0.0.0/0</code>), rồi chọn prefix dài nhất. <code>/22</code> có block size 4 ở octet thứ ba.</details>
<details><summary>💡 Gợi ý 2</summary>Câu 1: hai dòng cùng <code>10.10.5.0/24</code>, khác nguồn: so AD. Câu 2: <code>/25</code> và <code>/24</code> khác độ dài: AD không được xét.</details>

### Nhiệm vụ 2: Dựng và cấu hình

Dựng đúng sơ đồ phần B. Cấu hình hai router theo bảng (mỗi cổng có `description`, viết không dấu), PC-CN1. Lưu cấu hình. Copy `show ip interface brief` của R-HQ vào `HQ-ip-int-br.txt`, của R-CN1 vào `CN1-ip-int-br.txt`.

<details><summary>💡 Gợi ý</summary>Loopback không cần <code>no shutdown</code>, cổng Gigabit thì cần. Mask <code>/30</code> là <code>255.255.255.252</code>.</details>

### Nhiệm vụ 3: Router biết những gì

`show ip route` trên R-HQ → `HQ-route.txt`, trên R-CN1 → `CN1-route.txt`.

### Nhiệm vụ 4: Thử từ PC chi nhánh

Từ PC-CN1 ping lần lượt bốn địa chỉ, copy cả bốn kết quả vào `ping-pc.txt`:

1. `172.16.1.1` (gateway)
2. `10.255.255.2` (cổng bên kia của R-CN1)
3. `10.255.255.1` (cổng của R-HQ)
4. `10.10.1.1` (LAN trụ sở)

Rồi trên **router**: R-CN1 `ping 10.255.255.1`, R-HQ `ping 172.16.1.10`. Thêm hai kết quả vào cuối `ping-pc.txt`, mỗi phần có một dòng ghi chú phía trên (ví dụ `--- R-CN1 ping 10.255.255.1 ---`).

<details><summary>💡 Gợi ý</summary>Hai lỗi ở lần 3 và 4 trông <b>khác nhau</b>. Đọc kỹ dòng đầu của mỗi kết quả: có <code>Reply from</code> một router không, hay chỉ <code>Request timed out</code>? Nối lại bảng "Tuyến đi và tuyến về" trong bài học.</details>

### Nhiệm vụ 5: Sửa một nửa

Trên R-HQ, gõ đúng một lệnh (lệnh đầu tiên của bài c4-b2):

```text
R-HQ(config)# ip route 172.16.1.0 255.255.255.0 10.255.255.2
```

Chạy lại `show ip route` trên R-HQ và **ping lại lần 3 và 4** từ PC-CN1. Copy tất cả vào `sua-mot-nua.txt`.

### Nhiệm vụ 6: Cổng chết, tuyến mất

Trên R-CN1: `shutdown` cổng G0/1, chạy `show ip route`, copy vào `CN1-route-shut.txt`. Sau đó `no shutdown` để mạng trở lại như cũ.

### Nhiệm vụ 7: Bảng định tuyến của Kali

```bash
{ ip route; echo; ip route get 8.8.8.8; echo; ip route get 127.0.0.1; } > kali-route.txt
```

Chép `kali-route.txt` sang `bai-lam/c4-b1/`.

### Nhiệm vụ 8: Trả lời câu hỏi

Tạo `bai-lam/c4-b1/cau-hoi.md`:

1. Ở nhiệm vụ 4, ping `10.255.255.1` và ping `10.10.1.1` lỗi khác nhau thế nào? Mỗi lỗi do router nào thiếu tuyến, thiếu tuyến **đi** hay tuyến **về**?
2. Sau nhiệm vụ 5, vì sao `10.255.255.1` đã ping được mà `10.10.1.1` vẫn không? Còn thiếu tuyến gì, ở router nào?
3. Trong `HQ-route.txt`, dòng `Gateway of last resort` ghi gì? Một gói tới `8.8.8.8` đi vào R-HQ sẽ ra sao?
4. Từ `kali-route.txt`: default gateway của Kali là gì? Dòng nào tương đương mã `C` của Cisco? `ip route get 127.0.0.1` cho thấy gì giống mã `L`?
5. Kẻ xấu chiếm được R-CN1 và thêm một tuyến `/32` cho máy chủ `10.10.1.50` trỏ tới một máy lạ trong LAN chi nhánh. Vì sao tuyến này thắng tuyến `/24` đúng? Hậu quả là gì?

## 🏆 Thử thách thêm (không chấm điểm)

1. Thêm tuyến còn thiếu ở câu 2 để PC-CN1 ping được `10.10.1.1`. Đó chính là việc của bài c4-b2.
2. Trên Kali, `ip route get` lần lượt `10.0.2.2`, `10.0.2.200`, `1.1.1.1` (thay bằng dải mạng của bạn). Kernel chọn dòng nào mỗi lần?

## 📤 Nộp bài

Trong `bai-lam/c4-b1/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer |
| `doc-bang.md` | Bảng 8 đích và 2 câu của nhiệm vụ 1 |
| `HQ-ip-int-br.txt`, `CN1-ip-int-br.txt` | `show ip interface brief` hai router |
| `HQ-route.txt`, `CN1-route.txt` | `show ip route` hai router (nhiệm vụ 3) |
| `ping-pc.txt` | 4 ping từ PC-CN1 + 2 ping từ router |
| `sua-mot-nua.txt` | Bảng định tuyến R-HQ và 2 ping sau khi thêm tuyến |
| `CN1-route-shut.txt` | Bảng định tuyến R-CN1 khi G0/1 tắt |
| `kali-route.txt` | Output trên Kali |
| `cau-hoi.md` | Trả lời 5 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Đúng 8 dòng: a→O /24 qua .10 G0/2; b→S /22 qua .10; c→S /16 qua .1; d→C nối trực tiếp G0/1; e→O /24 hai đường (.10 và .1); f, h→default qua .1; g→L, router tự nhận | `doc-bang.md` | 15 |
| 2 | Câu 1: static AD 1 thay OSPF, đi qua .1; câu 2: .200 khớp /25 nên qua .1, .7 vẫn theo O /24 qua .10 (longest match xét trước AD) | `doc-bang.md` | 10 |
| 3 | Hai router đúng IP theo bảng, G0/0, G0/1 và Loopback1 đều `up / up` | `*-ip-int-br.txt` | 10 |
| 4 | R-HQ có C/L cho 10.10.1.0/24 và 10.255.255.0/30; R-CN1 có C/L cho 10.255.255.0/30 và 172.16.1.0/24; cả hai `Gateway of last resort is not set` | `HQ-route.txt`, `CN1-route.txt` | 10 |
| 5 | Ping 1, 2 thành công; ping 3 `Request timed out`; ping 4 `Destination host unreachable` từ 172.16.1.1; R-CN1 ping được .1, R-HQ không ping được PC | `ping-pc.txt` | 20 |
| 6 | R-HQ có `S 172.16.1.0/24 [1/0] via 10.255.255.2`; ping 3 giờ thành công, ping 4 vẫn lỗi | `sua-mot-nua.txt` | 10 |
| 7 | Khi G0/1 tắt, không còn dòng C/L của 172.16.1.0/24 | `CN1-route-shut.txt` | 5 |
| 8 | Có output thật trên Kali: `ip route` có dòng `default via`, hai lần `ip route get` | `kali-route.txt` | 5 |
| 9 | Câu 1–2: timed out = R-HQ thiếu tuyến **về** 172.16.1.0/24; unreachable = R-CN1 thiếu tuyến **đi** tới 10.10.1.0/24; sau khi sửa vẫn thiếu tuyến tới 10.10.1.0/24 trên R-CN1 | `cau-hoi.md` | 10 |
| 10 | Câu 3–5: `not set`, gói tới 8.8.8.8 bị bỏ và báo unreachable; câu 4 khớp `kali-route.txt` (`proto kernel` ≈ C, `local` ≈ L); câu 5: /32 dài hơn nên thắng, lưu lượng tới máy chủ bị kéo sang máy lạ (nghe lén, giả mạo) | `cau-hoi.md`, `kali-route.txt` | 5 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Nếu bạn sai câu e hoặc câu 2 của nhiệm vụ 1 (longest match với AD), ghi rõ: bài c4-b2 dùng ngay ý này để làm đường dự phòng.
