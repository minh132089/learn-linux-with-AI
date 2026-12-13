# Bài 3 · NAT và PAT

> **Course 5: Dịch vụ IP & ACL** · Mã bài: `c5-b3` · ⏱ ~2,5 giờ · Độ khó: ★★★★☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Giải thích vì sao địa chỉ private (RFC 1918) không đi được trên Internet và NAT giải quyết thế nào.
- Phân biệt bốn tên địa chỉ: **inside local, inside global, outside local, outside global**.
- Cấu hình **static NAT** để công bố một máy chủ, và **PAT** (NAT overload) cho cả công ty dùng chung một IP công cộng.
- Đọc `show ip nat translations`, dùng `clear ip nat translation *` và `debug ip nat` để xử lý sự cố.
- Hiểu vì sao **NAT không phải tường lửa**.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

NAT có mặt ở mọi văn phòng và mọi nhà: router Wi-Fi của bạn đang làm PAT. Với người làm bảo mật, NAT có hai mặt. Nó **giấu** cấu trúc mạng bên trong (log của trang web chỉ thấy một IP công cộng), nên khi điều tra bạn cần bảng NAT hoặc log NAT để biết **máy nội bộ nào** đứng sau một kết nối. Ngược lại, **static NAT mở toang** một máy chủ ra Internet: mọi cổng của nó, không chỉ cổng web. Nhiều sự cố bắt đầu bằng một dòng static NAT "tạm thời" rồi quên xoá. Trên cloud, NAT gateway của AWS VPC làm đúng việc PAT này cho subnet private.

- CCNA mục 4.1 (cấu hình và kiểm tra inside source NAT: static và pool, PAT).

## 📘 Lý thuyết

### 1. Vì sao cần NAT

IPv4 chỉ có khoảng 4,3 tỉ địa chỉ, đã hết từ lâu. Bên trong công ty dùng địa chỉ **private** (`10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`, đã học ở c2-b4), dùng lại thoải mái ở mọi nơi. Router trên Internet **bỏ** gói có đích private. Ở Course 4, ta "ăn gian" bằng cách cho R-ISP biết đường về `10.0.0.0/8`; từ bài này, R-ISP **không còn** tuyến đó, giống Internet thật.

**NAT** (Network Address Translation) trên router biên **đổi địa chỉ nguồn** private thành địa chỉ công cộng khi gói đi ra, và đổi ngược lại khi gói trả lời đi vào.

### 2. Bốn tên địa chỉ

Đứng ở góc nhìn của router NAT:

| Tên | Nghĩa | Ví dụ ở Sao Mai |
|---|---|---|
| **Inside local** | Địa chỉ thật của máy bên trong | `10.10.20.11` (PC-KD1) |
| **Inside global** | Địa chỉ đại diện cho máy bên trong khi ra ngoài | `198.51.100.2` |
| **Outside global** | Địa chỉ thật của máy bên ngoài | `203.0.113.10` (Web-Internet) |
| **Outside local** | Địa chỉ của máy ngoài như bên trong nhìn thấy | thường giống outside global |

Mẹo nhớ: *inside/outside* = máy đó ở đâu; *local/global* = địa chỉ đó được nhìn từ phía nào.

### 3. Đánh dấu inside và outside

```text
R-HQ(config)# interface g0/1.20
R-HQ(config-subif)# ip nat inside
R-HQ(config)# interface g0/2
R-HQ(config-if)# ip nat outside
```

Mọi cổng có máy cần ra Internet đi **vào** là `inside` (kể cả G0/0 nối chi nhánh: gói của chi nhánh đi vào R-HQ qua đó). Cổng ra ISP là `outside`. Quên đánh dấu một cổng là lỗi số một của NAT.

### 4. Static NAT: một đổi một, cố định

```text
R-HQ(config)# ip nat inside source static 10.10.50.10 198.51.100.5
```

- Web-SaoMai (`10.10.50.10`) luôn mang mặt nạ `198.51.100.5`, **cả hai chiều**: người ngoài gõ `http://198.51.100.5` sẽ tới được nó.
- Dùng cho máy chủ cần được truy cập từ Internet.
- `198.51.100.5` nằm trong khối `/29` ISP cấp cho Sao Mai; R-HQ tự trả lời ARP cho địa chỉ này trên cổng outside.

### 5. PAT: nhiều đổi một, phân biệt bằng cổng

PAT (Port Address Translation, còn gọi NAT overload) cho **hàng trăm máy** dùng chung **một** IP công cộng. Router ghi nhớ **cổng nguồn** để biết trả lời thuộc về ai:

```text
R-HQ(config)# access-list 1 permit 10.10.0.0 0.0.255.255
R-HQ(config)# access-list 1 permit 172.16.1.0 0.0.0.255
R-HQ(config)# ip nat inside source list 1 interface g0/2 overload
```

- `access-list 1` chọn **ai được NAT** (ACL ở đây dùng để *chọn*, không để chặn; bài c5-b4 học kỹ ACL). Wildcard như ở OSPF (c4-b3).
- `interface g0/2` = dùng chính IP của cổng ra ISP làm inside global.
- `overload` = bật PAT. Thiếu chữ này, router chỉ cho **một** máy dùng IP đó tại một thời điểm.

Có thể dùng một **pool** nhiều IP công cộng thay cho IP cổng:

```text
R-HQ(config)# ip nat pool CONG-CONG 198.51.100.3 198.51.100.4 netmask 255.255.255.248
R-HQ(config)# ip nat inside source list 1 pool CONG-CONG overload
```

(Không có `overload` thì là **dynamic NAT**: mỗi máy mượn một IP trong pool, hết IP là máy sau chờ.)

### 6. Kiểm tra

```text
R-HQ# show ip nat translations
Pro  Inside global      Inside local       Outside local      Outside global
icmp 198.51.100.2:1     10.10.20.11:1      203.0.113.10:1     203.0.113.10:1
tcp 198.51.100.2:1025   10.10.20.11:1025   203.0.113.10:80    203.0.113.10:80
tcp 198.51.100.2:1026   172.16.1.11:1025   203.0.113.10:80    203.0.113.10:80
---  198.51.100.5       10.10.50.10        ---                ---
```

- Dòng có `---` là static NAT: luôn nằm sẵn.
- Hai máy cùng dùng cổng nguồn `1025`: router đổi một cổng thành `1026` để phân biệt. Đó là phép thuật của PAT.
- Bảng chỉ có dòng động khi **đang có** lưu lượng; dòng hết hạn sau một thời gian.

| Lệnh | Tác dụng |
|---|---|
| `show ip nat statistics` | Số dòng, cổng inside/outside, số lần trúng |
| `clear ip nat translation *` | Xoá các dòng động (static vẫn còn) |
| `debug ip nat` / `undebug all` | Xem từng lần đổi địa chỉ; nhớ tắt ngay sau khi xem |

### 7. NAT không phải tường lửa

- PAT tình cờ chặn kết nối **mở từ ngoài vào** (router không biết gửi cho ai), nhưng đó chỉ là tác dụng phụ, không có luật nào.
- **Static NAT mở mọi cổng** của máy chủ: web, FTP, ping... Kẻ quét cổng (Course 6) thấy hết.
- NAT không kiểm tra nội dung, không chặn mã độc, không chặn máy bên trong gọi ra ngoài.
- Muốn chỉ mở cổng 80 của Web-SaoMai: cần **ACL** (c5-b5) hoặc tường lửa thật.

### 8. NAT và IPv6

IPv6 có đủ địa chỉ để mọi máy có địa chỉ công cộng, nên **không cần NAT**. Bảo mật IPv6 dựa vào tường lửa thật sự, không dựa vào "lớp che" của NAT. Thêm một lý do để coi NAT không phải biện pháp bảo mật.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Chế độ | Tác dụng |
|---|---|---|
| `ip nat inside` / `ip nat outside` | interface | Đánh dấu phía trong / ngoài |
| `ip nat inside source static <local> <global>` | config | Static NAT |
| `access-list 1 permit <mạng> <wildcard>` | config | Chọn máy được NAT |
| `ip nat inside source list 1 interface <cổng> overload` | config | PAT dùng IP cổng ra |
| `ip nat pool <tên> <đầu> <cuối> netmask <mask>` | config | Pool IP công cộng |
| `show ip nat translations` | `#` | Bảng dịch địa chỉ |
| `show ip nat statistics` | `#` | Thống kê NAT |
| `clear ip nat translation *` | `#` | Xoá dòng động |
| `debug ip nat` / `undebug all` | `#` | Theo dõi trực tiếp / tắt |

## ⚠️ Lỗi hay gặp

- **Quên `ip nat inside`** trên một cổng (một VLAN, hoặc cổng nối chi nhánh): đúng nhóm đó không ra được Internet.
- **Đảo inside/outside**: không gì được dịch.
- **ACL chọn thiếu mạng**: chi nhánh không ra được, trụ sở thì được.
- **Quên `overload`**: máy đầu tiên ra được, máy thứ hai thì không.
- **Thử từ chính router**: gói do router tự gửi lấy nguồn là IP cổng ra (R-HQ dùng luôn `198.51.100.2`, R-CN1 dùng `10.255.255.2` không nằm trong ACL 1), không đi đúng đường NAT như gói của PC. Router ping được hay không cũng không nói lên PC có ra được không. Kiểm tra từ PC.
- **Static NAT trùng IP của cổng outside**: dùng IP khác trong dải ISP cấp.

## ✅ Tự kiểm tra nhanh

1. PC `10.10.10.11` duyệt web `203.0.113.10` qua PAT trên `198.51.100.2`. Đâu là inside local, inside global, outside global?
2. Vì sao cổng G0/0 (nối R-CN1) của R-HQ cũng phải là `ip nat inside`?
3. Bỏ chữ `overload` thì chuyện gì xảy ra với 30 nhân viên?
4. Có static NAT cho Web-SaoMai. Người ngoài có FTP vào được nó không, nếu máy chủ bật FTP?
5. Bảng `show ip nat translations` trống trơn dù đã cấu hình. Có chắc là sai không?

<details><summary>Đáp án</summary>

1. Inside local `10.10.10.11`, inside global `198.51.100.2`, outside global `203.0.113.10`.
2. Gói của chi nhánh đi vào R-HQ qua G0/0; chỉ gói đi vào cổng `inside` rồi ra cổng `outside` mới được dịch.
3. Chỉ một máy tại một thời điểm dùng được IP công cộng; các máy khác không ra được.
4. Có: static NAT chuyển mọi cổng, không chỉ web.
5. Không: dòng động chỉ có khi đang có lưu lượng. Tạo lưu lượng từ PC rồi xem lại.

</details>

## 🔗 Tham khảo thêm

- LabEx: *AWS VPC › NAT Gateway cho subnet private* (khái niệm): cùng ý tưởng PAT, trên cloud.
- CCNA 200-301: mục 4.1.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
