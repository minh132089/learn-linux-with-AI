# Bài 5 · Địa chỉ IPv4 và default gateway

> **Course 1: Nền tảng mạng & Packet Tracer** · Mã bài: `c1-b5` · ⏱ ~2,5 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Đọc một địa chỉ IPv4 kèm subnet mask (dạng `255.255.255.0` và dạng `/24`), tách được **phần mạng** và **phần host**.
- Tính **địa chỉ mạng**, **địa chỉ broadcast**, dải host dùng được cho mạng `/8`, `/16`, `/24`.
- Biết hai máy có **cùng mạng** hay không, và khi nào máy cần **default gateway**.
- Cấu hình địa chỉ cho cổng router (`ip address`, `no shutdown`) và nối hai LAN bằng router.
- Xem cấu hình IP trên Windows và Kali (`ipconfig`, `ip -br a`, `ip route`).

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Mọi công cụ bảo mật đều nói bằng địa chỉ IP: luật tường lửa, cảnh báo IDS, phạm vi quét của nmap (`192.168.10.0/24`), log truy cập. Pentester vào được một máy thì việc đầu tiên là xem `ip a` và `ip route` để biết **mình đang ở mạng nào, gateway ở đâu, đi tiếp được tới đâu**. Người phòng thủ nhìn một địa chỉ phải biết ngay nó thuộc mạng nội bộ nào.

- CCNA mục 1.6 (cấu hình và kiểm tra địa chỉ IPv4) và 1.10 (kiểm tra tham số IP trên máy khách). Course 2 sẽ đi sâu chia mạng con.

## 📘 Lý thuyết

### 1. Địa chỉ IPv4

IPv4 dài **32 bit**, viết thành 4 số thập phân (mỗi số một **octet** 8 bit, từ 0 đến 255) cách nhau bởi dấu chấm: `192.168.10.11`.

Mỗi địa chỉ gồm hai phần:

- **Phần mạng**: giống nhau với mọi máy trong cùng một mạng (như tên đường).
- **Phần host**: riêng từng máy (như số nhà).

### 2. Subnet mask cho biết đâu là phần mạng

| Mask | Viết gọn (prefix) | Phần mạng | Phần host | Số host dùng được |
|---|---|---|---|---|
| `255.0.0.0` | `/8` | 1 octet đầu | 3 octet | 16 777 214 |
| `255.255.0.0` | `/16` | 2 octet đầu | 2 octet | 65 534 |
| `255.255.255.0` | `/24` | 3 octet đầu | 1 octet | 254 |

`/24` nghĩa là **24 bit đầu** là phần mạng. Octet nào mask là `255` thì thuộc phần mạng, octet nào là `0` thì thuộc phần host. (Mask lẻ như `255.255.255.192` học ở Course 2.)

### 3. Địa chỉ mạng, broadcast và host

Với mạng `/24` (và `/16`, `/8` làm tương tự trên các octet host):

| | Cách tính | Ví dụ `192.168.10.11/24` |
|---|---|---|
| **Địa chỉ mạng** | phần host = toàn 0 | `192.168.10.0` |
| **Địa chỉ broadcast** | phần host = toàn 255 | `192.168.10.255` |
| **Host dùng được** | nằm giữa hai địa chỉ trên | `192.168.10.1` → `192.168.10.254` |

Ví dụ `/16`: `172.16.5.77/16` → mạng `172.16.0.0`, broadcast `172.16.255.255`.

Địa chỉ mạng và broadcast **không gán cho máy nào**.

### 4. Cùng mạng hay khác mạng

Hai máy **cùng mạng** khi phần mạng (theo mask) giống nhau:

```text
192.168.10.11/24 và 192.168.10.200/24  → cùng mạng 192.168.10.0  → nói chuyện trực tiếp qua switch
192.168.10.11/24 và 192.168.20.11/24   → khác mạng                 → phải đi qua router
```

Máy tính tự làm phép so sánh này mỗi lần gửi gói:

- **Cùng mạng**: gửi thẳng tới máy đích (tìm MAC của nó bằng ARP, bài c1-b6).
- **Khác mạng**: gửi cho **default gateway**, tức cổng router trong mạng của mình, nhờ router chuyển tiếp.

### 5. Default gateway

**Default gateway** là địa chỉ IP của **cổng router nằm trong cùng mạng** với máy. Không có gateway hoặc đặt sai thì máy chỉ nói chuyện được **trong mạng của mình**.

Quy ước hay dùng: gateway là host đầu tiên (`.1`) hoặc cuối cùng (`.254`) của mạng.

### 6. Router nối hai mạng

Mỗi cổng router nằm trong **một mạng khác nhau** và có một IP trong mạng đó:

```text
192.168.10.0/24                                  192.168.20.0/24
PC1 .11 ─┐                                      ┌─ PC3 .11
PC2 .12 ─┴─ SW1 ── G0/0 .1 [ R1 ] G0/1 .1 ── SW2 ─┴─ PC4 .12
            gateway của bên trái     gateway của bên phải
```

Cấu hình cổng router:

```text
R1(config)# interface g0/0
R1(config-if)# description LAN-Tang1
R1(config-if)# ip address 192.168.10.1 255.255.255.0
R1(config-if)# no shutdown
R1(config-if)# exit
```

- Cổng router **mặc định tắt** (`administratively down`). Quên `no shutdown` là lỗi số một.
- Cổng switch thì mặc định bật.

### 7. Kiểm tra trên router

```text
R1# show ip interface brief
Interface              IP-Address      OK? Method Status                Protocol
GigabitEthernet0/0     192.168.10.1    YES manual up                    up
GigabitEthernet0/1     192.168.20.1    YES manual up                    up
GigabitEthernet0/2     unassigned      YES unset  administratively down down
```

| Status / Protocol | Nghĩa |
|---|---|
| `up / up` | Tốt |
| `administratively down / down` | Chưa `no shutdown` |
| `down / down` | Đã bật nhưng không có dây, hoặc đầu kia tắt |

```text
R1# show ip route
...
C    192.168.10.0/24 is directly connected, GigabitEthernet0/0
L    192.168.10.1/32 is directly connected, GigabitEthernet0/0
C    192.168.20.0/24 is directly connected, GigabitEthernet0/1
L    192.168.20.1/32 is directly connected, GigabitEthernet0/1
```

`C` là mạng **nối trực tiếp**, `L` là địa chỉ của chính router. Router chỉ chuyển gói tới mạng có trong bảng này (Course 4 học thêm cách thêm mạng ở xa).

### 8. Xem cấu hình IP trên máy thật

**Windows**: `ipconfig` (IPv4 Address, Subnet Mask, Default Gateway).

**Kali**:

```bash
ip -br a           # địa chỉ của từng card, dạng gọn: eth0  UP  10.0.2.15/24
ip route           # dòng "default via 10.0.2.2 dev eth0" là default gateway
```

Kali chạy trong VirtualBox chế độ NAT thường có IP `10.0.2.15/24`, gateway `10.0.2.2`. VMware NAT thường là `192.168.x.y/24`, gateway `192.168.x.2`.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Ở đâu | Tác dụng |
|---|---|---|
| `interface g0/0` | router config | Vào cấu hình cổng |
| `ip address <ip> <mask>` | interface | Gán IP cho cổng |
| `no shutdown` | interface | Bật cổng |
| `description <chữ>` | interface | Ghi chú cổng nối đi đâu |
| `show ip interface brief` | `#` | Cổng, IP, trạng thái |
| `show ip route` | `#` | Bảng định tuyến |
| `ipconfig` | PC (PT), Windows | IP, mask, gateway |
| `ip -br a`, `ip route` | Kali | IP và default gateway |

## ⚠️ Lỗi hay gặp

- **Quên `no shutdown`** trên cổng router: dây đỏ, `administratively down`.
- **Gateway sai** (gõ `.254` thay vì `.1`): ping trong mạng được, ra mạng khác thì không.
- **Gateway nằm khác mạng với PC**: PC không bao giờ tới được gateway đó.
- **Gán địa chỉ mạng hoặc broadcast cho máy** (`.0`, `.255` với `/24`): IOS báo `Bad mask` hoặc PC không ping được.
- **Hai cổng router cùng một mạng**: IOS báo `% 192.168.10.0 overlaps with GigabitEthernet0/0`. Mỗi cổng phải một mạng riêng.

## ✅ Tự kiểm tra nhanh

1. `10.20.30.40/8`: địa chỉ mạng và broadcast là gì?
2. `172.16.200.9/16` và `172.16.3.4/16` có cùng mạng không?
3. PC `192.168.20.11/24` đặt gateway `192.168.10.1`. Có vấn đề gì?
4. `show ip interface brief` báo `down / down` dù đã `no shutdown`. Bạn kiểm tra gì?

<details><summary>Đáp án</summary>

1. Mạng `10.0.0.0`, broadcast `10.255.255.255`.
2. Có: với `/16`, phần mạng là `172.16` ở cả hai.
3. Gateway không cùng mạng với PC, PC không tới được nó. Ra mạng khác sẽ thất bại.
4. Dây có cắm chưa, cắm đúng cổng chưa, thiết bị đầu kia (switch) có bật không.

</details>

## 🔗 Tham khảo thêm

- LabEx: *Network+ › Configure Static and Dynamic IP Addresses*; *Test IP Subnet Connectivity*.
- CCNA 200-301: mục 1.6, 1.10.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
