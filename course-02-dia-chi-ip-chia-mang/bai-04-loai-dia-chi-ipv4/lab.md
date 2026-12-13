# Lab c2-b4 · Thám tử địa chỉ

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** + vài lệnh trên **Kali** · Nộp bài vào `bai-lam/c2-b4/`

> **Tình huống:** Bạn được mượn sang hỗ trợ nhóm an ninh của Sao Mai một buổi sáng. Hộp thư có ba việc: (1) một danh sách địa chỉ trích từ log cần phân loại; (2) một email lạ và vài dòng log tường lửa cần đọc; (3) phòng họp mới báo "cắm dây rồi mà máy không vào mạng, IP toàn 169 gì đó". Bạn xử lý cả ba và viết lại kết luận.

## Sơ đồ

Phần Packet Tracer chỉ là phòng họp:

```text
   PC-Hop1 ─┐
            ├── SW-PhongHop (2960) ── G0/0 [R-SaoMai]
   PC-Hop2 ─┘                         10.10.40.1/24
```

| Thiết bị | Cổng | IPv4 | Mask | Default gateway |
|---|---|---|---|---|
| R-SaoMai (2911) | G0/0 | 10.10.40.1 | 255.255.255.0 | |
| PC-Hop1 | | DHCP (nhiệm vụ 2), sau đó 10.10.40.11 | 255.255.255.0 | 10.10.40.1 |
| PC-Hop2 | | DHCP (nhiệm vụ 2), sau đó 10.10.40.12 | 255.255.255.0 | 10.10.40.1 |

Phòng họp **chưa có** máy chủ DHCP. Đó chính là sự cố.

## Chuẩn bị

Tạo file Packet Tracer mới, lưu `bai-lam/c2-b4/mang.pkt`. Mở sẵn Kali.

## Nhiệm vụ

### Nhiệm vụ 1: Phân loại địa chỉ

Tạo `bai-lam/c2-b4/phan-loai.md`, kẻ bảng: **#** | **Địa chỉ** | **Loại** | **Đi được trên Internet?** (có/không) | **Ghi chú ngắn**.

Loại chọn trong: private, public, loopback, APIPA, multicast, broadcast giới hạn, broadcast có hướng, CGNAT, tài liệu, đặc biệt.

```text
 1. 10.10.20.15          9. 224.0.0.5
 2. 172.20.5.9          10. 239.1.1.1
 3. 172.32.1.1          11. 255.255.255.255
 4. 192.168.100.200     12. 10.10.1.127   (trong mạng 10.10.1.0/25)
 5. 192.169.1.1         13. 100.72.3.4
 6. 8.8.8.8             14. 100.128.0.1
 7. 127.0.0.53          15. 203.0.113.50
 8. 169.254.33.7        16. 0.0.0.0
```

<details><summary>💡 Gợi ý</summary>Có ít nhất ba "bẫy" trông giống private hoặc CGNAT nhưng nằm ngoài dải một chút. Viết ranh giới từng dải ra giấy rồi so từng số.</details>

### Nhiệm vụ 2: Phòng họp không vào được mạng

1. Dựng sơ đồ, đổi tên thiết bị. Cấu hình G0/0 của R-SaoMai theo bảng, bật cổng.
2. Trên PC-Hop1 và PC-Hop2: Desktop → IP Configuration → chọn **DHCP**. Chờ vài giây, đọc thông báo.
3. Trên cả hai PC chạy `ipconfig`. Copy cả hai vào `apipa.txt`.
4. Từ PC-Hop1: ping địa chỉ APIPA của PC-Hop2, rồi ping `10.10.40.1`. Copy vào `ping-apipa.txt`.

<details><summary>💡 Gợi ý</summary>Thông báo trong cửa sổ IP Configuration nói rõ chuyện gì xảy ra. Ghi lại nguyên văn vào <code>cau-hoi.md</code>.</details>

### Nhiệm vụ 3: Sửa tạm cho phòng họp

Chưa có máy chủ DHCP (Course 5 mới dựng), nên tạm đặt **IP tĩnh** cho hai PC theo bảng. Từ PC-Hop1 ping `10.10.40.1` và PC-Hop2. Thêm vào cuối `ping-apipa.txt`, kèm dòng `--- sau khi đặt IP tĩnh ---`.

### Nhiệm vụ 4: Loopback và private trên Kali

```bash
{ ip -br a; echo; ip route; echo; ping -c 2 127.0.0.1; echo; ping -c 2 127.8.8.8; } > kali.txt 2>&1
```

Chép `kali.txt` sang `bai-lam/c2-b4/`.

### Nhiệm vụ 5: Đọc email và log

Email gửi tới phòng Kế toán có header:

```text
Received: from [192.168.10.77] (unknown [198.51.100.40])
        by mail.saomai.example (Postfix) with ESMTPSA id 4F1A2
        for <ketoan@saomai.example>; Mon, 14 Dec 2026 09:12:03 +0700
```

Log tường lửa ở cổng Internet của Sao Mai (dạng rút gọn, `IN=wan` là gói đi vào từ phía Internet):

```text
Dec 14 09:20:11 DROP IN=wan SRC=10.10.8.50   DST=203.0.113.10 PROTO=TCP DPT=3389
Dec 14 09:20:12 DROP IN=wan SRC=198.51.100.7 DST=203.0.113.10 PROTO=TCP DPT=22
Dec 14 09:20:15 DROP IN=wan SRC=127.0.0.1    DST=203.0.113.10 PROTO=UDP DPT=161
Dec 14 09:20:19 DROP IN=wan SRC=169.254.9.9  DST=203.0.113.10 PROTO=TCP DPT=445
```

Trả lời ở câu 1 và câu 2 dưới đây.

### Nhiệm vụ 6: Trả lời câu hỏi

Tạo `bai-lam/c2-b4/cau-hoi.md`:

1. Trong header email: địa chỉ nào là IP nội bộ của máy người gửi, địa chỉ nào là IP public? Header này làm lộ thông tin gì, kẻ xấu dùng nó thế nào?
2. Trong log: dòng nào có IP nguồn **không thể** đến từ Internet? Vì sao? Dòng nào là một máy Internet bình thường (dù có thể đang dò cổng)? Đề xuất một biện pháp ở router biên.
3. Sáng thứ hai, 15 máy tầng 3 cùng báo IP `169.254.x.x`. Bạn kiểm tra những gì trước? Nêu hai nguyên nhân có thể, trong đó có một nguyên nhân là tấn công.
4. Từ `kali.txt`: Kali đang dùng địa chỉ private nào, thuộc dải RFC 1918 nào? Vì sao `127.8.8.8` cũng trả lời?
5. Nhiệm vụ 2: thông báo của Packet Tracer nói gì? Vì sao hai PC APIPA ping được nhau nhưng không ping được `10.10.40.1`?

## 🏆 Thử thách thêm (không chấm điểm)

1. Trên R-SaoMai: `show ip interface g0/0`. Tìm dòng nói về *directed broadcast*. Nó đang bật hay tắt, vì sao mặc định như vậy?
2. Trên Kali: `cat /etc/resolv.conf`. Có dòng `nameserver 127.0.0.53` không? Đó là gì?
3. Trên Windows thật: `ipconfig`, rồi đăng nhập trang quản trị router nhà bạn xem IP WAN. Có phải `100.64` → `100.127` không?

## 📤 Nộp bài

Trong `bai-lam/c2-b4/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer (PC đã đặt IP tĩnh) |
| `phan-loai.md` | Bảng phân loại 16 địa chỉ |
| `apipa.txt` | `ipconfig` của hai PC khi để DHCP |
| `ping-apipa.txt` | Ping khi APIPA và sau khi đặt IP tĩnh |
| `kali.txt` | `ip -br a`, `ip route`, ping loopback trên Kali |
| `cau-hoi.md` | Trả lời 5 câu |

## ✅ Tiêu chí chấm

> Bảng này có ý đáp án để AI chấm. Làm xong hẵng đọc.

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Cột Loại đúng ít nhất 15/16 và đúng cả ba bẫy: 1, 2, 4 private; 3 `172.32` public; 5 `192.169` public; 6 public; 7 loopback; 8 APIPA; 9, 10 multicast; 11 broadcast giới hạn; 12 broadcast có hướng; 13 CGNAT; 14 `100.128` public; 15 tài liệu; 16 đặc biệt | `phan-loai.md` | 20 |
| 2 | Cột Internet: chỉ 3, 5, 6, 14 là "có" | `phan-loai.md` | 10 |
| 3 | Cả hai PC có IP `169.254.x.y`, mask `255.255.0.0` | `apipa.txt` | 10 |
| 4 | APIPA: PC-Hop1 ping được PC-Hop2, không ping được `10.10.40.1`; sau khi đặt tĩnh ping được cả hai | `ping-apipa.txt` | 15 |
| 5 | Output Kali thật: `lo` có `127.0.0.1/8`, card mạng có IP; hai lệnh ping loopback có trả lời | `kali.txt` | 10 |
| 6 | Câu 1: `192.168.10.77` là IP nội bộ, `198.51.100.40` là IP public; lộ dải mạng nội bộ, giúp kẻ xấu trinh sát | `cau-hoi.md` | 10 |
| 7 | Câu 2: dòng 1, 3, 4 có nguồn private/loopback/APIPA là giả mạo (bogon); dòng 2 là IP public bình thường dò SSH; đề xuất chặn nguồn bogon ở biên (ACL) | `cau-hoi.md` | 15 |
| 8 | Câu 3: kiểm máy chủ DHCP, dây/cổng uplink, cấu hình mạng; nguyên nhân: DHCP hỏng/mất kết nối, hoặc bị tấn công làm cạn DHCP (starvation) | `cau-hoi.md` | 5 |
| 9 | Câu 4 khớp `kali.txt` và đúng dải RFC 1918, cả `127/8` là loopback; câu 5: nêu thông báo DHCP thất bại, APIPA chung mạng `169.254/16` nhưng không có gateway, `10.10.40.1` khác mạng | `cau-hoi.md` | 5 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Ghi lại bẫy nào bạn mắc ở nhiệm vụ 1: các dải này sẽ quay lại khi viết ACL chặn bogon ở Course 5.
