# Lab c1-b5 · Nối hai tầng bằng router

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** + vài lệnh trên **Kali** · Nộp bài vào `bai-lam/c1-b5/`

> **Tình huống:** Ở lab c1-b4, hai tầng chung một mạng, broadcast của tầng này tràn sang tầng kia, và khách ở tầng 2 thấy được mọi máy tầng 1. *Sao Mai* quyết định tách mỗi tầng thành **một mạng riêng**, nối qua router R-SaoMai. Máy chủ web chuyển xuống tầng 2. Sau khi bạn cấu hình xong, chị Hoa ở tầng 1 lại báo "không vào được web nội bộ"...

## Sơ đồ

```text
   Tầng 1: 192.168.10.0/24                      Tầng 2: 192.168.20.0/24
 PC-Lan .11 ─┐                                 ┌─ PC-Nam .11
 PC-Hoa .12 ─┴─ SW-Tang1 ── G0/0 [R-SaoMai] G0/1 ── SW-Tang2 ─┼─ PC-Mai .12
                          .1               .1               └─ Web-SaoMai .100
```

| Thiết bị | Cổng | IPv4 | Mask | Default gateway |
|---|---|---|---|---|
| R-SaoMai (2911) | G0/0 | 192.168.10.1 | 255.255.255.0 | |
| R-SaoMai | G0/1 | 192.168.20.1 | 255.255.255.0 | |
| PC-Lan | | 192.168.10.11 | 255.255.255.0 | 192.168.10.1 |
| PC-Hoa | | 192.168.10.12 | 255.255.255.0 | 192.168.10.1 |
| PC-Nam | | 192.168.20.11 | 255.255.255.0 | 192.168.20.1 |
| PC-Mai | | 192.168.20.12 | 255.255.255.0 | 192.168.20.1 |
| Web-SaoMai (Server) | | 192.168.20.100 | 255.255.255.0 | 192.168.20.1 |

Switch: `2960-24TT`, PC và server cắm cổng Fa0/x, router cắm cổng Gi0/1 của mỗi switch.

## Chuẩn bị

Tạo file mới, lưu `bai-lam/c1-b5/mang.pkt`. (Muốn thì làm thêm cấu hình nền của lab c1-b3 cho router: không chấm ở bài này, nhưng là thói quen tốt.)

## Nhiệm vụ

### Nhiệm vụ 1: Dựng mạng

Dựng đúng sơ đồ và đổi tên thiết bị. Chụp sơ đồ (sau khi làm xong nhiệm vụ 2, khi dây đã xanh), lưu `so-do.png`.

### Nhiệm vụ 2: Cấu hình router

Trên R-SaoMai: đặt hostname, cấu hình **hai cổng** theo bảng, mỗi cổng có `description` nói rõ nối tới tầng nào. Lưu cấu hình. Copy output `show ip interface brief` vào `R-ip-int-br.txt` và `show ip route` vào `R-route.txt`.

<details><summary>💡 Gợi ý 1</summary>Ba lệnh cho mỗi cổng: <code>description</code>, <code>ip address ... ...</code>, và một lệnh để bật cổng.</details>
<details><summary>💡 Gợi ý 2</summary>Dây giữa router và switch vẫn đỏ: xem cột Status của <code>show ip interface brief</code>. <code>administratively down</code> là chưa bật cổng.</details>

### Nhiệm vụ 3: Cấu hình máy và kiểm tra

Đặt IP, mask, gateway cho 4 PC và server. Từ **PC-Lan** ping lần lượt: PC-Hoa, `192.168.10.1`, `192.168.20.1`, PC-Nam, Web-SaoMai. Tất cả phải có `Reply`. Copy toàn bộ vào `ping.txt`.

<details><summary>💡 Gợi ý</summary>Ping sang tầng 2 mất gói đầu (<code>Request timed out</code>) là bình thường: router đang hỏi MAC. Ping lại lần nữa.</details>

### Nhiệm vụ 4: Sự cố của chị Hoa

Đặt **cố ý** default gateway của PC-Hoa thành `192.168.10.254`. Từ PC-Hoa ping PC-Lan, rồi ping Web-SaoMai. Copy cả hai kết quả vào `ping-loi.txt`. Sau đó **sửa lại** gateway đúng và ping Web-SaoMai thành công, thêm kết quả này vào cuối `ping-loi.txt`.

### Nhiệm vụ 5: Mạng thật của Kali

Trên Kali:

```bash
{ ip -br a; echo; ip route; } > kali-ip.txt
```

Chép `kali-ip.txt` sang `bai-lam/c1-b5/`.

### Nhiệm vụ 6: Trả lời câu hỏi

Tạo `bai-lam/c1-b5/cau-hoi.md`:

1. Nhiệm vụ 4: vì sao PC-Hoa vẫn ping được PC-Lan nhưng không tới được Web-SaoMai?
2. Điền bảng (không dùng công cụ tính online):

   | Địa chỉ | Địa chỉ mạng | Broadcast | Host đầu – host cuối |
   |---|---|---|---|
   | 192.168.20.100/24 | | | |
   | 172.16.5.77/16 | | | |
   | 10.200.3.9/8 | | | |

3. Mỗi cặp sau cùng mạng hay khác mạng? Giải thích ngắn.
   - `192.168.10.11/24` và `192.168.11.11/24`
   - `172.16.1.5/16` và `172.16.200.5/16`
   - `10.1.1.1/8` và `11.1.1.1/8`
4. Từ `kali-ip.txt`: IP, prefix, **địa chỉ mạng** và **default gateway** của Kali là gì?
5. Trong `R-route.txt`, dòng `C` và dòng `L` khác nhau thế nào? Vì sao dòng `L` có `/32`?

## 🏆 Thử thách thêm (không chấm điểm)

1. Tắt cổng G0/1 của router (`shutdown`). `show ip route` thay đổi thế nào? Bật lại.
2. Thử gán `192.168.10.5 255.255.255.0` cho cổng G0/2. IOS báo gì, vì sao?

## 📤 Nộp bài

Trong `bai-lam/c1-b5/`:

| File | Nội dung |
|---|---|
| `mang.pkt`, `so-do.png` | File Packet Tracer và ảnh sơ đồ (dây xanh) |
| `R-ip-int-br.txt` | `show ip interface brief` của router |
| `R-route.txt` | `show ip route` của router |
| `ping.txt` | 5 lần ping từ PC-Lan |
| `ping-loi.txt` | Ping của PC-Hoa khi gateway sai và sau khi sửa |
| `kali-ip.txt` | `ip -br a` và `ip route` trên Kali |
| `cau-hoi.md` | Trả lời 5 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Sơ đồ đúng, đủ thiết bị đúng tên, mọi dây xanh | `so-do.png` | 5 |
| 2 | G0/0 và G0/1 đúng IP theo bảng, cả hai `up / up` | `R-ip-int-br.txt` | 15 |
| 3 | Bảng định tuyến có `C` cho 192.168.10.0/24 và 192.168.20.0/24, `L` cho .1 của mỗi mạng | `R-route.txt` | 10 |
| 4 | Ping từ PC-Lan tới đủ 5 đích đều có `Reply` (cho phép mất gói đầu) | `ping.txt` | 15 |
| 5 | Có ping lỗi (PC-Hoa không tới Web-SaoMai khi gateway sai, vẫn tới PC-Lan) và ping thành công sau khi sửa | `ping-loi.txt` | 10 |
| 6 | Câu 1: PC-Lan cùng mạng nên gửi thẳng; Web-SaoMai khác mạng nên gửi cho gateway, mà `.254` không tồn tại | `cau-hoi.md` | 10 |
| 7 | Câu 2: đúng cả 3 dòng (mạng, broadcast, dải host) | `cau-hoi.md` | 15 |
| 8 | Câu 3: khác / cùng / khác, giải thích theo phần mạng | `cau-hoi.md` | 10 |
| 9 | Câu 4 khớp `kali-ip.txt` (địa chỉ mạng tính đúng); câu 5: `C` là cả mạng nối trực tiếp, `L` là riêng địa chỉ của router nên `/32` | `cau-hoi.md`, `kali-ip.txt` | 10 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Câu tính địa chỉ mạng/broadcast là nền của cả Course 2: sai câu nào thì ghi rõ.
