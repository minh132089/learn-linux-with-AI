# Lab c2-b5 · Sao Mai bật IPv6

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** + vài lệnh trên **Kali** · Nộp bài vào `bai-lam/c2-b5/`

> **Tình huống:** Nhà mạng vừa cấp cho Sao Mai khối IPv6 `2001:db8:acad::/48`. Giám đốc muốn thử IPv6 ở hai phòng trước khi triển khai cả công ty: máy nhân viên phải **tự lấy địa chỉ** (không ai đi đặt tay từng máy), máy chủ web có địa chỉ cố định. Hôm sau, một bạn thực tập "dọn bớt lệnh thừa" trên router và cả phòng mất IPv6...

## Sơ đồ

```text
   PC-A ─┐                                                ┌─ PC-C
         ├─ SW-Phong1 ── G0/0 [R-SaoMai] G0/1 ── SW-Phong2 ─┤
   PC-B ─┘                                                └─ Web-SaoMai
```

| Thiết bị | Cổng | IPv6 global | Link-local | Gateway IPv6 |
|---|---|---|---|---|
| R-SaoMai (2911) | G0/0 | 2001:db8:acad:1::1/64 | fe80::1 | |
| R-SaoMai | G0/1 | 2001:db8:acad:2::1/64 | fe80::1 | |
| PC-A, PC-B | | tự lấy (SLAAC) | tự tạo | tự nhận |
| PC-C | | tự lấy (SLAAC) | tự tạo | tự nhận |
| Web-SaoMai (Server) | | 2001:db8:acad:2::100/64 (tĩnh) | tự tạo | fe80::1 |

Lab này chỉ dùng IPv6, không cần đặt IPv4. Switch `2960-24TT` không cần cấu hình.

## Chuẩn bị

Tạo file Packet Tracer mới, lưu `bai-lam/c2-b5/mang.pkt`.

## Nhiệm vụ

### Nhiệm vụ 1: Viết gọn, mở rộng, phân loại

Tạo `bai-lam/c2-b5/rut-gon.md`. Làm bằng tay, ghi kết quả từng ý.

**Viết gọn:**

- a. `2001:0db8:acad:0010:0000:0000:0000:0001`
- b. `fe80:0000:0000:0000:02e0:f7ff:fea1:2b3c`
- c. `2001:0db8:0000:0001:0000:0000:0000:0000`
- d. `2001:0db8:0000:0000:abcd:0000:0000:0001`

**Mở rộng đủ 8 nhóm, mỗi nhóm 4 chữ số:**

- e. `2001:db8:acad::5`
- f. `fe80::1`
- g. `::1`

**h.** Địa chỉ nào viết **sai**, vì sao? (1) `2001:db8::5::1` (2) `2001:db8:acad::1` (3) `2001:db8:acad:10000::1`

**i.** Mỗi địa chỉ sau thuộc loại gì? `2001:db8:acad:1::10`, `fe80::1`, `fd00:5a0::7`, `ff02::2`, `::1`

<details><summary>💡 Gợi ý</summary>Ý d có hai chuỗi số 0 dài bằng nhau. Xem lại quy tắc RFC 5952 trong bài học: <code>::</code> thay chuỗi nào?</details>

### Nhiệm vụ 2: Cấu hình router

Dựng sơ đồ, đổi tên thiết bị. Trên R-SaoMai: hostname, bật định tuyến IPv6, cấu hình hai cổng theo bảng (cả global lẫn link-local), mỗi cổng có `description`, bật cổng. Lưu cấu hình. Copy vào các file:

- `show running-config` → `R-run.txt`
- `show ipv6 interface brief` → `R-ipv6-br.txt`
- `show ipv6 route` → `R-ipv6-route.txt`

<details><summary>💡 Gợi ý</summary>Thứ tự lệnh và cú pháp nằm ở mục 7 của bài học. Có một lệnh ở chế độ global config, không nằm trong interface.</details>

### Nhiệm vụ 3: Máy nhân viên tự lấy địa chỉ

1. Trên PC-A, PC-B, PC-C: Desktop → IP Configuration → mục IPv6 chọn **Automatic** (bản cũ: *Auto Config*).
2. Trên PC-A chạy `ipconfig /all`. Copy vào `pc-a-ipconfig.txt`.

<details><summary>💡 Gợi ý</summary>PC vẫn trống địa chỉ <code>2001:...</code>: kiểm tra router đã có lệnh bật định tuyến IPv6 chưa, rồi bấm Static rồi Automatic lại để PC xin lại.</details>

### Nhiệm vụ 4: Máy chủ địa chỉ tĩnh và ping IPv6

1. Web-SaoMai: IP Configuration → IPv6 **Static**: địa chỉ, prefix và gateway theo bảng.
2. Từ PC-A: ping Web-SaoMai (`2001:db8:acad:2::100`), ping địa chỉ global của PC-C (xem bằng `ipconfig` trên PC-C), ping `2001:db8:acad:1::1`. Copy vào `ping6.txt`.

### Nhiệm vụ 5: Bạn thực tập "dọn lệnh thừa"

1. Trên R-SaoMai gõ `no ipv6 unicast-routing`.
2. Trên PC-C: chọn IPv6 **Static** rồi chọn lại **Automatic**. Ghi lại thông báo hoặc địa chỉ PC-C nhận được.
3. Từ PC-A ping lại Web-SaoMai.
4. Copy kết quả bước 2 (chép tay thông báo nếu cần) và bước 3 vào `loi-routing.txt`.
5. **Sửa lại**: bật lại lệnh trên router, cho PC-C lấy lại địa chỉ, ping lại Web-SaoMai từ PC-A. Thêm vào cuối `loi-routing.txt`, kèm dòng `--- sau khi sửa ---`.

### Nhiệm vụ 6: IPv6 trên Kali

```bash
{ ip -6 a; echo; ip -6 route; echo; ping -c 2 ::1; } > kali-ipv6.txt 2>&1
```

Chép `kali-ipv6.txt` sang `bai-lam/c2-b5/`.

### Nhiệm vụ 7: Trả lời câu hỏi

Tạo `bai-lam/c2-b5/cau-hoi.md`:

1. Từ `pc-a-ipconfig.txt`: địa chỉ global của PC-A là gì? Tách thành **prefix /64** và **Interface ID**.
2. Lấy MAC (*Physical Address*) của PC-A trong cùng file. **Tự tính EUI-64**, ghi đủ các bước (tách, chèn FFFE, đảo bit thứ 7). Kết quả có khớp Interface ID ở câu 1 không?
3. Default gateway IPv6 của PC-A là gì? PC biết nó từ đâu? Vì sao là địa chỉ link-local chứ không phải `2001:db8:acad:1::1`?
4. G0/0 và G0/1 cùng dùng `fe80::1`. Vì sao router không báo trùng?
5. Nhiệm vụ 5: khi thiếu `ipv6 unicast-routing`, chuyện gì xảy ra với PC-C và với ping? Giải thích bằng Router Advertisement.
6. Từ `kali-ipv6.txt`: Kali có những địa chỉ IPv6 nào, mỗi cái loại gì? Vì sao có thể không có địa chỉ global?
7. Công ty chỉ viết luật tường lửa cho IPv4 trong khi mọi máy đều bật IPv6. Rủi ro là gì? Nêu một kiểu tấn công lợi dụng RA.

## 🏆 Thử thách thêm (không chấm điểm)

1. Thêm cổng G0/2 với `ipv6 address 2001:db8:acad:3::/64 eui-64`. `show ipv6 interface brief` cho địa chỉ gì? Tự tính lại từ MAC của G0/2 (`show interfaces g0/2`).
2. Biến lab thành **dual-stack**: thêm IPv4 cho mọi thiết bị, ping cả hai loại.

## 📤 Nộp bài

Trong `bai-lam/c2-b5/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer (đã sửa lại sau nhiệm vụ 5) |
| `rut-gon.md` | Bài viết gọn, mở rộng, phân loại |
| `R-run.txt`, `R-ipv6-br.txt`, `R-ipv6-route.txt` | Cấu hình và trạng thái IPv6 của router |
| `pc-a-ipconfig.txt` | `ipconfig /all` của PC-A |
| `ping6.txt` | Ping IPv6 từ PC-A |
| `loi-routing.txt` | Khi tắt `ipv6 unicast-routing` và sau khi sửa |
| `kali-ipv6.txt` | IPv6 trên Kali |
| `cau-hoi.md` | Trả lời 7 câu |

## ✅ Tiêu chí chấm

> Bảng này có ý đáp án để AI chấm. Làm xong hẵng đọc.

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | a `2001:db8:acad:10::1`; b `fe80::2e0:f7ff:fea1:2b3c`; c `2001:db8:0:1::`; d `2001:db8::abcd:0:0:1`; e, f, g mở rộng đủ 8 nhóm 4 chữ số; h: (1) sai vì hai `::`, (3) sai vì nhóm quá 4 chữ số | `rut-gon.md` | 15 |
| 2 | Ý i: global unicast (dải tài liệu), link-local, unique local, multicast (mọi router), loopback | `rut-gon.md` | 5 |
| 3 | Có `ipv6 unicast-routing`; hai cổng có đúng địa chỉ global và `fe80::1 link-local`; cả hai `[up/up]` | `R-run.txt`, `R-ipv6-br.txt` | 15 |
| 4 | Bảng định tuyến IPv6 có `C` cho `2001:DB8:ACAD:1::/64` và `:2::/64`, `L` cho `::1/128` của mỗi mạng | `R-ipv6-route.txt` | 5 |
| 5 | PC-A có địa chỉ `2001:DB8:ACAD:1:...` tự lấy và gateway `FE80::1` | `pc-a-ipconfig.txt` | 10 |
| 6 | PC-A ping IPv6 được Web-SaoMai, PC-C và `2001:db8:acad:1::1` | `ping6.txt` | 10 |
| 7 | Khi tắt lệnh: PC-C không lấy được địa chỉ global hoặc ping thất bại; sau khi bật lại: ping thành công | `loi-routing.txt` | 10 |
| 8 | Output Kali thật có `::1` và địa chỉ `fe80::`, ping `::1` có trả lời | `kali-ipv6.txt` | 5 |
| 9 | Câu 1–2: tách đúng prefix/Interface ID; EUI-64 đủ bước, đảo đúng bit thứ 7, khớp `pc-a-ipconfig.txt` | `cau-hoi.md` | 10 |
| 10 | Câu 3–5: gateway `fe80::1` học từ RA, link-local là địa chỉ router dùng trên chính đoạn mạng đó; link-local chỉ có nghĩa trong một link nên trùng giữa các cổng được; thiếu lệnh thì router không gửi RA (PC không SLAAC) và không chuyển gói IPv6 | `cau-hoi.md` | 10 |
| 11 | Câu 6–7: nêu đúng loại địa chỉ của Kali, mạng ảo không phát RA; IPv6 thành đường đi không được lọc, RA giả biến máy kẻ xấu thành gateway (kẻ đứng giữa) | `cau-hoi.md` | 5 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Xong bài này là xong 5 bài của Course 2: tiếp theo là [bài kiểm tra tổng hợp](../kiem-tra-tong-hop/bai-hoc.md).
