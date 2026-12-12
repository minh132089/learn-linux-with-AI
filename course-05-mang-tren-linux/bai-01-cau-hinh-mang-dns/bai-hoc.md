# Bài 1 · Cấu hình mạng và DNS

> **Course 5: Mạng trên Linux cho pentest** · Mã bài: `c5-b1` · ⏱ ~1,5 giờ · Độ khó: ★★☆☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Đọc được output của `ip a` và biết máy mình có những interface nào, IP là gì.
- Tìm được default gateway bằng `ip route` và các máy cùng mạng bằng `ip neigh`.
- Hiểu máy Linux phân giải tên miền thế nào: `/etc/hosts` trước, DNS sau.
- Dùng `dig`, `host`, `getent` để tra cứu tên miền và kiểm tra kết nối bằng `ping`.

## 🛡️ Vì sao quan trọng với cybersecurity

Pentest nào cũng bắt đầu bằng câu hỏi: **mình đang đứng ở đâu trong mạng?** IP của bạn, dải mạng, gateway và các máy hàng xóm quyết định bạn quét được gì và tấn công được gì. Khi vào được một máy, kẻ tấn công cũng chạy `ip a` và `ip route` để tìm đường sang mạng nội bộ khác (*pivoting*).

DNS là mỏ vàng trinh sát: tên miền phụ, máy chủ mail, bản ghi TXT có thể lộ hạ tầng của mục tiêu. File `/etc/hosts` cũng hay gặp. Khi chơi HackTheBox hay TryHackMe, bạn sẽ thường xuyên thêm dòng kiểu `10.10.11.5 box.htb` vào đó. Ngược lại, malware có thể sửa `/etc/hosts` để chuyển hướng tên miền ngân hàng về máy của nó.

## 📘 Lý thuyết

### 1. Interface và địa chỉ IP

Mỗi "cổng mạng" của máy là một **interface**:

| Interface | Ý nghĩa |
|---|---|
| `lo` | Loopback, mạng ảo nội bộ của chính máy. Luôn là `127.0.0.1` |
| `eth0` | Card mạng có dây (máy ảo Kali thường dùng cái này) |
| `wlan0` | Card Wi-Fi |
| `tun0` | Đường hầm VPN (ví dụ khi kết nối VPN của HackTheBox) |

```bash
ip a              # viết tắt của: ip addr show
ip -br a          # gọn: mỗi interface một dòng
ip -4 a show eth0 # chỉ IPv4 của eth0
```

Output mẫu (máy ảo VirtualBox chế độ NAT):

```text
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN
    inet 127.0.0.1/8 scope host lo
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP
    link/ether 08:00:27:5a:3c:11 brd ff:ff:ff:ff:ff:ff
    inet 10.0.2.15/24 brd 10.0.2.255 scope global dynamic noprefixroute eth0
```

- `inet 10.0.2.15/24`: IPv4 là `10.0.2.15`. `/24` là **CIDR**, nghĩa là 24 bit đầu là phần mạng, tức dải `10.0.2.0` đến `10.0.2.255` (256 địa chỉ).
- `link/ether 08:00:27:...`: địa chỉ MAC của card mạng.
- `state UP`: interface đang hoạt động.

### 2. Bảng định tuyến và gateway

Gói tin gửi ra ngoài dải mạng của bạn sẽ đi qua **default gateway** (thường là router).

```bash
ip route          # viết tắt: ip r
```

```text
default via 10.0.2.2 dev eth0 proto dhcp metric 100
10.0.2.0/24 dev eth0 proto kernel scope link src 10.0.2.15
```

- Dòng `default via 10.0.2.2 dev eth0`: gateway là `10.0.2.2`, đi ra bằng interface `eth0`.
- Dòng thứ hai: các máy trong `10.0.2.0/24` được gửi thẳng, không qua gateway.

### 3. Hàng xóm trong mạng (ARP)

```bash
ip neigh          # bảng ARP: IP ↔ MAC của các máy đã nói chuyện gần đây
```

```text
10.0.2.2 dev eth0 lladdr 52:54:00:12:35:02 REACHABLE
```

Bảng này cho biết những máy nào đang sống quanh bạn. Tấn công **ARP spoofing** chính là làm giả bảng này để chen vào giữa đường truyền.

### 4. Phân giải tên miền: `/etc/hosts` rồi mới tới DNS

Khi bạn gõ `ping target.lab`, máy làm theo thứ tự ghi trong `/etc/nsswitch.conf` (dòng `hosts: files dns`):

1. **files**: tra `/etc/hosts` trước.
2. **dns**: không có thì hỏi máy chủ DNS ghi trong `/etc/resolv.conf`.

```bash
cat /etc/hosts
```

```text
127.0.0.1       localhost
127.0.1.1       kali
```

```bash
cat /etc/resolv.conf
```

```text
nameserver 10.0.2.3
```

Thêm một tên miền "tự chế" (cần sudo vì `/etc/hosts` thuộc root):

```bash
echo "127.0.0.1 target.lab" | sudo tee -a /etc/hosts
getent hosts target.lab      # tra theo đúng thứ tự hệ thống dùng
```

> 💡 `getent hosts` dùng đúng quy trình hệ thống (đọc cả `/etc/hosts`). Còn `dig` và `host` **chỉ hỏi DNS**, không đọc `/etc/hosts`.

### 5. Tra cứu DNS với `dig` và `host`

```bash
dig kali.org            # bản ghi A (IPv4), output đầy đủ
dig kali.org MX         # máy chủ mail
dig kali.org NS         # máy chủ DNS quản lý tên miền
dig +short kali.org     # chỉ in kết quả
dig @1.1.1.1 kali.org   # hỏi một DNS server cụ thể
host kali.org           # gọn hơn dig
```

Phần quan trọng nhất trong output của `dig`:

```text
;; ANSWER SECTION:
kali.org.               300     IN      A       203.0.113.10
```

| Cột | Ý nghĩa |
|---|---|
| `kali.org.` | Tên được hỏi (dấu chấm cuối là gốc DNS) |
| `300` | TTL: số giây được phép lưu cache |
| `IN A` | Loại bản ghi: A = IPv4, AAAA = IPv6, MX = mail, NS = name server, TXT = văn bản |
| `203.0.113.10` | Giá trị. IP ở đây chỉ là ví dụ, IP thật sẽ khác |

### 6. Kiểm tra kết nối với `ping`

```bash
ping -c 4 10.0.2.2     # gửi đúng 4 gói rồi dừng (không có -c thì chạy mãi, Ctrl+C để dừng)
```

```text
4 packets transmitted, 4 received, 0% packet loss, time 3005ms
```

Ping thất bại **chưa chắc** máy kia đã tắt: nhiều tường lửa chặn ICMP. Vì vậy pentester không kết luận chỉ từ ping.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `ip a` | Interface và địa chỉ IP | `ip -br a` |
| `ip route` | Bảng định tuyến, gateway | `ip route show default` |
| `ip neigh` | Bảng ARP | `ip neigh` |
| `cat /etc/hosts` | Tên miền khai báo tay | `getent hosts target.lab` |
| `cat /etc/resolv.conf` | DNS server đang dùng | `grep nameserver /etc/resolv.conf` |
| `dig` | Tra DNS chi tiết | `dig +short kali.org MX` |
| `host` | Tra DNS gọn | `host kali.org` |
| `ping` | Kiểm tra máy có phản hồi ICMP | `ping -c 2 target.lab` |

## ⚠️ Lỗi hay gặp

- **`ifconfig: command not found`**: lệnh cũ của gói `net-tools`. Hãy quen với `ip` vì nó là chuẩn hiện nay.
- **Sửa `/etc/hosts` bằng `sudo echo "..." >> /etc/hosts` vẫn bị `Permission denied`**: phần `>>` do shell của bạn (không có quyền root) thực hiện chứ không phải `sudo`. Dùng `echo "..." | sudo tee -a /etc/hosts`.
- **Dùng `tee` mà quên `-a`**: file `/etc/hosts` bị **ghi đè** mất hết nội dung cũ. Luôn kiểm tra lại bằng `cat /etc/hosts`.
- **`dig target.lab` không ra kết quả dù đã thêm vào `/etc/hosts`**: đúng như thiết kế, vì `dig` chỉ hỏi DNS. Dùng `getent hosts` hoặc `ping`.
- **Máy ảo không có Internet**: kiểm tra chế độ mạng của VM (NAT/Bridged) và `ip route` có dòng `default` chưa.

## ✅ Tự kiểm tra nhanh

1. Trong `inet 192.168.1.20/24`, dải mạng gồm những địa chỉ nào?
   <details><summary>Đáp án</summary>Từ <code>192.168.1.0</code> đến <code>192.168.1.255</code>, tức 256 địa chỉ (<code>/24</code> = 24 bit mạng).</details>
2. Lệnh nào cho biết default gateway?
   <details><summary>Đáp án</summary><code>ip route</code>, xem dòng bắt đầu bằng <code>default via ...</code>.</details>
3. Bạn thêm `10.10.11.5 box.htb` vào `/etc/hosts`. Vì sao `dig box.htb` vẫn không ra IP?
   <details><summary>Đáp án</summary><code>dig</code> chỉ hỏi máy chủ DNS, không đọc <code>/etc/hosts</code>. Dùng <code>getent hosts box.htb</code> để kiểm tra.</details>
4. Ping một máy không có phản hồi. Có kết luận máy đó tắt được không?
   <details><summary>Đáp án</summary>Không. Tường lửa có thể chặn ICMP. Cần thử cách khác như quét cổng TCP (bài 5).</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 5 – VLAN, Subnet & phân đoạn; Từ điển thuật ngữ NETWORKING
- LabEx: *Basic Networking Tools in Kali*, *Check Connectivity to a Training Service*
- `man ip-address`, `man ip-route`, `man dig`, `man hosts`
- `man nsswitch.conf` (thứ tự phân giải tên)

---

➡️ **Tiếp theo:** làm [KALI-LAB/c5-b1/lab.md](../../KALI-LAB/c5-b1/lab.md) (trên Kali: `cd ~/learn-linux/c5-b1`)
