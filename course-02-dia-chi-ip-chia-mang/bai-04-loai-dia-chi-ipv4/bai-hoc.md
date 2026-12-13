# Bài 4 · Các loại địa chỉ IPv4

> **Course 2: Địa chỉ IP & chia mạng** · Mã bài: `c2-b4` · ⏱ ~1,5 giờ · Độ khó: ★★☆☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Phân biệt địa chỉ **unicast**, **broadcast** (giới hạn và có hướng) và **multicast**.
- Thuộc ba dải **private** RFC 1918 và nhận ra địa chỉ **public**.
- Nhận ra các địa chỉ đặc biệt: loopback `127/8`, APIPA `169.254/16`, `0.0.0.0`, CGNAT `100.64/10`, dải tài liệu.
- Đọc địa chỉ trong log, header email như một người làm bảo mật: lộ thông tin gì, có phải giả mạo không, máy có đang lỗi DHCP không.
- Tạo và nhận diện địa chỉ APIPA trong Packet Tracer, xem loopback và địa chỉ private trên Kali.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Analyst SOC nhìn địa chỉ là đoán được câu chuyện. Gói từ Internet đi vào mà mang **IP nguồn private** (`10.x`, `192.168.x`) thì chắc chắn là **giả mạo** (spoofing): địa chỉ private không bao giờ đi được trên Internet. Header email lộ `Received: from [192.168.1.23]` cho kẻ xấu biết dải mạng nội bộ của công ty. Một loạt máy báo IP `169.254.x.x` nghĩa là **DHCP hỏng** hoặc bị tấn công cạn kiệt (DHCP starvation, Course 3). Router nhà bạn có IP WAN `100.64.x.x` nghĩa là bạn nằm sau NAT của nhà mạng.

- CCNA mục 1.7 (địa chỉ IPv4 private). NAT, công cụ để địa chỉ private ra được Internet, học ở Course 5.

## 📘 Lý thuyết

### 1. Ba kiểu gửi

| Kiểu | Gửi tới | Ví dụ |
|---|---|---|
| **Unicast** | Một máy | `10.10.1.10` |
| **Broadcast** | Mọi máy trong một mạng | `255.255.255.255`, `10.10.1.127` (của `10.10.1.0/25`) |
| **Multicast** | Một nhóm máy đã đăng ký | `224.0.0.5` (mọi router OSPF) |

**Broadcast giới hạn** `255.255.255.255`: mọi máy trong **mạng của mình**, router không bao giờ chuyển đi. DHCP dùng nó khi máy chưa có IP.

**Broadcast có hướng** (directed broadcast): địa chỉ broadcast của **một mạng cụ thể**, ví dụ `10.10.1.127` của `10.10.1.0/25`. Ngày xưa router chuyển loại này đi được, và kẻ xấu lợi dụng: gửi một ping tới broadcast của mạng nạn nhân với IP nguồn giả, cả mạng đồng loạt trả lời dồn về một máy (tấn công **Smurf**). Từ IOS 12.0, router mặc định `no ip directed-broadcast`.

**Multicast** `224.0.0.0/4` (`224.0.0.0` → `239.255.255.255`). Vài địa chỉ hay gặp: `224.0.0.1` (mọi máy), `224.0.0.5` và `224.0.0.6` (OSPF, Course 4), `224.0.0.251` (mDNS). Dải `239.0.0.0/8` dùng nội bộ tổ chức.

### 2. Lớp địa chỉ (classful): kiến thức lịch sử

Trước CIDR, địa chỉ chia lớp theo octet đầu. Ngày nay không dùng để chia mạng nữa, nhưng đề thi và tài liệu cũ vẫn nhắc:

| Lớp | Octet đầu | Mask mặc định |
|---|---|---|
| A | 1 – 126 | /8 |
| B | 128 – 191 | /16 |
| C | 192 – 223 | /24 |
| D | 224 – 239 | multicast |
| E | 240 – 255 | dự trữ |

(127 dành cho loopback.)

### 3. Private và public

**Private** (RFC 1918) là ba dải mà ai cũng dùng được trong mạng nội bộ, **không định tuyến trên Internet**:

| Dải | Prefix | Viết dạng khoảng |
|---|---|---|
| `10.0.0.0/8` | /8 | `10.0.0.0` → `10.255.255.255` |
| `172.16.0.0/12` | /12 | `172.16.0.0` → `172.31.255.255` |
| `192.168.0.0/16` | /16 | `192.168.0.0` → `192.168.255.255` |

Hai bẫy hay gặp: `172.32.1.1` là **public** (dải private chỉ tới `172.31`), `192.169.1.1` là **public**.

**Public**: các địa chỉ còn lại (trừ dải đặc biệt bên dưới), duy nhất trên toàn Internet. IANA cấp cho các tổ chức khu vực (APNIC cho châu Á – Thái Bình Dương), rồi tới nhà mạng. Máy dùng IP private muốn ra Internet phải đi qua **NAT** (Course 5).

### 4. Các địa chỉ đặc biệt

| Dải | Tên | Ý nghĩa |
|---|---|---|
| `127.0.0.0/8` | Loopback | Chính máy mình. Cả dải, không chỉ `127.0.0.1` |
| `169.254.0.0/16` | APIPA / link-local | Máy tự gán khi **không xin được DHCP** |
| `0.0.0.0` | "chưa có địa chỉ" / mọi địa chỉ | Máy chưa có IP gửi DHCP Discover từ `0.0.0.0`; `0.0.0.0/0` là tuyến mặc định |
| `100.64.0.0/10` | CGNAT (RFC 6598) | Nhà mạng dùng giữa router nhà bạn và NAT của họ. `100.64` → `100.127` |
| `192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24` | Dải tài liệu (RFC 5737) | Chỉ dùng trong sách, ví dụ. Giáo trình dùng để giả lập "Internet" |
| `240.0.0.0/4` | Dự trữ | Không dùng |

### 5. APIPA: dấu hiệu DHCP hỏng

Máy để chế độ **DHCP** (tự xin IP) mà không ai trả lời, Windows và Packet Tracer tự đặt một địa chỉ `169.254.x.y/16` (Automatic Private IP Addressing). Hai máy cùng APIPA trên một switch vẫn ping được nhau, nhưng **không có gateway**, không ra khỏi mạng.

Trong Packet Tracer, PC chọn DHCP mà không có máy chủ DHCP sẽ báo `DHCP failed. APIPA is being used.` và nhận `169.254.x.y`, mask `255.255.0.0`.

Với người trực helpdesk hoặc SOC: thấy `169.254` là kiểm tra ngay máy chủ DHCP, dây, VLAN. Nhiều máy cùng lúc rơi về APIPA có thể là dấu hiệu tấn công làm cạn DHCP (Course 3, bài bảo mật lớp 2).

### 6. Đọc địa chỉ như người làm bảo mật

**Header email lộ địa chỉ nội bộ:**

```text
Received: from [10.10.20.15] (unknown [203.0.113.25])
        by mail.saomai.example with ESMTPSA
```

`10.10.20.15` là IP private của máy người gửi bên trong công ty, `203.0.113.25` là IP public của công ty. Kẻ xấu biết thêm dải mạng nội bộ để chuẩn bị tấn công.

**Log tường lửa có địa chỉ "không thể có":**

```text
DROP IN=wan SRC=192.168.1.50 DST=203.0.113.10 PROTO=TCP DPT=22
DROP IN=wan SRC=127.0.0.1    DST=203.0.113.10 PROTO=UDP DPT=53
```

Gói đi vào từ phía Internet (`IN=wan`) mà nguồn là private hay loopback: đó là **bogon**, chắc chắn bị giả mạo. Router biên nên chặn mọi gói từ Internet có nguồn thuộc dải private, loopback, `0.0.0.0/8`, `169.254/16`, multicast (viết bằng ACL ở Course 5).

### 7. Xem trên Kali

```bash
ip -br a
# lo     UNKNOWN  127.0.0.1/8 ::1/128
# eth0   UP       10.0.2.15/24 fe80::a00:27ff:fe12:3456/64

ping -c 2 127.0.0.1
ping -c 2 127.8.8.8      # cả dải 127/8 đều là loopback, vẫn có trả lời
ip route
# default via 10.0.2.2 dev eth0 ...
```

Kali trong VirtualBox NAT dùng `10.0.2.15`: một địa chỉ **private**. Trên Kali bạn có thể thấy dòng `nameserver 127.0.0.53` trong `/etc/resolv.conf` nếu máy dùng systemd-resolved: một dịch vụ DNS chạy trên loopback.

## 🧾 Bảng lệnh tóm tắt

| Lệnh / dải | Ở đâu | Tác dụng |
|---|---|---|
| `10/8`, `172.16/12`, `192.168/16` | nhớ | Private RFC 1918 |
| `127/8`, `169.254/16`, `100.64/10` | nhớ | Loopback, APIPA, CGNAT |
| `224/4` | nhớ | Multicast |
| `ipconfig` | PC (PT), Windows | Thấy `169.254.x.y` khi DHCP hỏng |
| `ip -br a`, `ip route` | Kali | Địa chỉ loopback, private, gateway |
| `ping -c 2 127.0.0.1` | Kali | Kiểm tra TCP/IP của chính máy |

## ⚠️ Lỗi hay gặp

- **Nhớ dải private là `172.16.x.x` thôi**: thật ra là `172.16` → `172.31`.
- **Tưởng loopback chỉ có `127.0.0.1`**: cả `127.0.0.0/8`.
- **Thấy `169.254` liền đặt IP tĩnh cho xong**: phải tìm vì sao DHCP không trả lời, có thể còn nhiều máy khác bị theo.
- **Coi `100.64.x.x` là public**: đó là CGNAT, không truy cập từ Internet vào được.
- **Dùng IP public "lấy đại" trong lab** (`1.1.1.0/24`, `8.8.8.0/24`): sẽ đụng địa chỉ thật. Lab dùng dải tài liệu `203.0.113.0/24`, `198.51.100.0/24`.

## ✅ Tự kiểm tra nhanh

1. `172.20.5.9` và `172.40.5.9`: cái nào private?
2. PC báo IP `169.254.88.10`, mask `255.255.0.0`. Chuyện gì đã xảy ra?
3. Broadcast có hướng của `192.168.7.64/27` là gì? Vì sao router mặc định không chuyển nó?
4. Log thấy gói từ Internet vào với nguồn `10.0.0.5`. Bạn kết luận gì?
5. Router nhà bạn có IP WAN `100.88.1.20`. Bạn mở port cho bạn bè truy cập từ ngoài được không?

<details><summary>Đáp án</summary>

1. `172.20.5.9` (trong `172.16` → `172.31`). `172.40.5.9` là public.
2. PC để DHCP nhưng không nhận được trả lời từ máy chủ DHCP, tự gán APIPA. Chỉ nói chuyện được với máy APIPA khác trong cùng mạng.
3. `192.168.7.95`. Vì tấn công Smurf: kẻ xấu dùng nó khuếch đại lưu lượng về nạn nhân.
4. Nguồn private không thể đến từ Internet: gói bị giả mạo (bogon), nên chặn ở router biên.
5. Thường không: `100.64/10` là CGNAT, bạn nằm sau NAT của nhà mạng. Phải xin IP public từ nhà mạng.

</details>

## 🔗 Tham khảo thêm

- LabEx: *Network+ › Explore IP Address Types and Reachability*.
- CCNA 200-301: mục 1.7. RFC 1918 (private), RFC 6598 (CGNAT), RFC 5737 (dải tài liệu), RFC 3927 (APIPA).

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
