# Bài 4 · Tường lửa với iptables

> **Course 6: Bash scripting & hardening** · Mã bài: `c6-b4` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Hiểu netfilter, các bảng (table), chuỗi (chain), chính sách mặc định (policy) và quy tắc (rule).
- Thêm, chèn, kiểm tra, liệt kê và xoá rule bằng `iptables`.
- Hiểu vì sao **thứ tự rule** quyết định kết quả.
- Phân biệt `DROP` và `REJECT`, và biết nmap nhìn thấy mỗi loại ra sao.
- Lưu bộ rule ra file và biết cách làm cho rule tồn tại sau khi khởi động lại.

## 🛡️ Vì sao quan trọng với cybersecurity

Mỗi cổng mở là một cánh cửa cho kẻ tấn công. Tường lửa thu nhỏ **bề mặt tấn công**: dịch vụ chỉ dành cho nội bộ thì chỉ IP nội bộ được vào. Với blue team, tường lửa là lớp phòng thủ đầu tiên và cũng là công cụ khoanh vùng khi có sự cố (chặn IP đang tấn công). Với pentester, hiểu tường lửa giúp đọc đúng kết quả quét: nmap báo `filtered` nghĩa là có tường lửa DROP gói tin, còn `closed` nghĩa là máy trả lời "không có dịch vụ".

## 📘 Lý thuyết

### 1. Netfilter, iptables và nftables

- **Netfilter** là phần trong kernel Linux lọc gói tin.
- **iptables** là công cụ quen thuộc để viết rule cho netfilter. Trên Kali hiện nay, lệnh `iptables` thực chất là **iptables-nft**: cú pháp cũ, nhưng rule được lưu bằng nftables bên dưới.
- **nftables** (`nft`) là công cụ thế hệ mới. `sudo nft list ruleset` cho thấy cả các rule bạn tạo bằng `iptables`.
- **ufw** là lớp vỏ đơn giản (phổ biến trên Ubuntu). Kali không cài sẵn; bài này học `iptables` vì nó là nền tảng và gặp ở khắp nơi.

### 2. Bảng, chuỗi, policy

Bảng hay dùng nhất là **`filter`** (mặc định). Trong đó có 3 chuỗi:

| Chuỗi | Gói tin nào đi qua |
|---|---|
| `INPUT` | Gói tin **đi vào** máy này |
| `OUTPUT` | Gói tin **do máy này gửi** ra |
| `FORWARD` | Gói tin **đi xuyên qua** máy (khi máy làm router) |

Mỗi chuỗi là một danh sách rule, được xét **từ trên xuống**. Rule đầu tiên khớp sẽ quyết định số phận gói tin; nếu không rule nào khớp, **policy** của chuỗi được áp dụng (thường là `ACCEPT`).

Các hành động (target) chính:

| Target | Kết quả | nmap thấy |
|---|---|---|
| `ACCEPT` | Cho qua | `open` (nếu có dịch vụ) |
| `DROP` | Lặng lẽ vứt bỏ, không trả lời | `filtered` (kết nối treo tới khi hết giờ) |
| `REJECT` | Vứt bỏ và báo lỗi về | `closed` (từ chối ngay lập tức) |

### 3. Xem rule hiện có

```bash
sudo iptables -L INPUT -n -v --line-numbers   # dạng bảng, có số thứ tự
sudo iptables -S INPUT                        # dạng lệnh, dễ copy
```

Output mẫu của `-L` sau khi có rule:

```text
Chain INPUT (policy ACCEPT 0 packets, 0 bytes)
num   pkts bytes target  prot opt in  out  source      destination
1        0     0 ACCEPT  6    --  *   *    127.0.0.2   0.0.0.0/0    tcp dpt:18640 /* lab-c6b4 */
2        3   180 DROP    6    --  *   *    0.0.0.0/0   0.0.0.0/0    tcp dpt:18640 /* lab-c6b4 */
```

- `-n`: không tra DNS, hiển thị nhanh hơn.
- `-v`: thêm số gói/byte đã khớp, rất hữu ích để biết rule có đang "làm việc" không.

### 4. Thêm, chèn, kiểm tra, xoá rule

```bash
# -A: thêm vào CUỐI chuỗi
sudo iptables -A INPUT -p tcp --dport 8080 -j DROP

# -I: chèn vào ĐẦU chuỗi (hoặc vị trí N: -I INPUT 3)
sudo iptables -I INPUT -s 10.0.0.5 -p tcp --dport 8080 -j ACCEPT

# -C: kiểm tra một rule đã tồn tại chưa (mã thoát 0 = có)
sudo iptables -C INPUT -p tcp --dport 8080 -j DROP && echo "Có rule"

# -D: xoá theo nội dung hoặc theo số thứ tự
sudo iptables -D INPUT -p tcp --dport 8080 -j DROP
sudo iptables -D INPUT 2
```

Các điều kiện (match) thường dùng:

| Match | Ý nghĩa |
|---|---|
| `-p tcp` / `-p udp` / `-p icmp` | Giao thức |
| `--dport 22` / `--sport 53` | Cổng đích / cổng nguồn (cần `-p tcp` hoặc `-p udp`) |
| `-s 10.0.0.0/24` / `-d IP` | IP nguồn / IP đích |
| `-i eth0` / `-o eth0` | Card mạng vào / ra |
| `-m conntrack --ctstate ESTABLISHED,RELATED` | Gói tin thuộc kết nối đã có |
| `-m comment --comment "ghi chú"` | Gắn nhãn cho rule, dễ tìm và dọn sau này |

### 5. Thứ tự rule: lỗi kinh điển

Muốn "chỉ cho 10.0.0.5 vào cổng 8080, chặn tất cả còn lại":

```bash
# SAI: DROP đứng trước nên chặn luôn cả 10.0.0.5
sudo iptables -A INPUT -p tcp --dport 8080 -j DROP
sudo iptables -A INPUT -s 10.0.0.5 -p tcp --dport 8080 -j ACCEPT   # không bao giờ được xét tới

# ĐÚNG: ACCEPT cụ thể đứng trên, DROP chung đứng dưới
sudo iptables -I INPUT -s 10.0.0.5 -p tcp --dport 8080 -j ACCEPT
```

Nguyên tắc: **rule cụ thể ở trên, rule chung ở dưới**.

### 6. Một bộ rule máy chủ điển hình

```bash
sudo iptables -A INPUT -i lo -j ACCEPT                                        # cho phép loopback
sudo iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT   # trả lời cho kết nối đã có
sudo iptables -A INPUT -p tcp --dport 22 -s 10.0.0.0/24 -j ACCEPT             # SSH chỉ từ mạng nội bộ
sudo iptables -A INPUT -p tcp --dport 443 -j ACCEPT                           # web công khai
sudo iptables -P INPUT DROP                                                   # còn lại: chặn hết
```

> ⚠️ **Đừng bao giờ** chạy `iptables -P INPUT DROP` trên máy chủ từ xa khi chưa có rule cho phép SSH: bạn sẽ tự khoá mình ở ngoài. Trên Kali ở nhà thì an toàn, nhưng hãy tập thói quen tốt từ bây giờ.

### 7. Lưu và khôi phục rule

Rule tạo bằng lệnh chỉ nằm trong bộ nhớ, **mất khi khởi động lại**.

```bash
sudo iptables-save > rules.v4           # xuất toàn bộ rule ra file
sudo iptables-restore < rules.v4        # nạp lại từ file
sudo apt install iptables-persistent    # tự nạp /etc/iptables/rules.v4 khi khởi động
```

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `iptables -L -n -v --line-numbers` | Liệt kê rule có số thứ tự | `sudo iptables -L INPUT -n --line-numbers` |
| `iptables -S` | Liệt kê dạng lệnh | `sudo iptables -S INPUT` |
| `iptables -A` | Thêm rule vào cuối | `-A INPUT -p tcp --dport 80 -j DROP` |
| `iptables -I` | Chèn rule lên đầu | `-I INPUT -s 10.0.0.5 -j ACCEPT` |
| `iptables -C` | Kiểm tra rule tồn tại | `-C INPUT -p tcp --dport 80 -j DROP` |
| `iptables -D` | Xoá rule | `-D INPUT 2` |
| `iptables -P` | Đặt policy | `-P INPUT DROP` |
| `iptables-save` / `-restore` | Lưu / nạp rule | `sudo iptables-save > rules.v4` |
| `nft list ruleset` | Xem rule ở tầng nftables | `sudo nft list ruleset` |

## ⚠️ Lỗi hay gặp

- **`Permission denied (you must be root)`**: iptables cần `sudo`.
- **Thêm rule ACCEPT bằng `-A` nhưng không có tác dụng**: đã có rule DROP ở phía trên. Dùng `-I` để chèn lên trên, hoặc xem thứ tự bằng `--line-numbers`.
- **`--dport` báo lỗi `unknown option`**: thiếu `-p tcp` hoặc `-p udp` phía trước.
- **Rule biến mất sau khi khởi động lại**: chưa lưu bằng `iptables-save` / `iptables-persistent`.
- **Xoá nhầm rule theo số thứ tự**: số thứ tự thay đổi sau mỗi lần thêm/xoá. Luôn liệt kê lại với `--line-numbers` ngay trước khi `-D`.

## ✅ Tự kiểm tra nhanh

1. Gói tin đi **vào** máy được xét ở chuỗi nào?
   <details><summary>Đáp án</summary><code>INPUT</code>.</details>
2. `DROP` khác `REJECT` thế nào khi nhìn từ phía người quét?
   <details><summary>Đáp án</summary><code>DROP</code> không trả lời, kết nối treo tới khi hết giờ, nmap báo <code>filtered</code>. <code>REJECT</code> trả lời từ chối ngay, nmap thường báo <code>closed</code>.</details>
3. Vì sao rule ACCEPT cho một IP cụ thể phải đứng trên rule DROP chung?
   <details><summary>Đáp án</summary>Rule được xét từ trên xuống và rule khớp đầu tiên quyết định. Nếu DROP đứng trên, gói tin bị chặn trước khi tới rule ACCEPT.</details>
4. Làm sao để rule còn sau khi khởi động lại?
   <details><summary>Đáp án</summary>Lưu bằng <code>iptables-save</code> rồi nạp lại khi khởi động, ví dụ dùng gói <code>iptables-persistent</code> (file <code>/etc/iptables/rules.v4</code>).</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 9 – ACL, Firewall Rule, Ingress vs Egress; Lesson 10 – Host-Based Firewall
- LabEx: *Kali Firewall Configuration with iptables*, *Restrict Access to a Kali Training Service*
- `man iptables`, `man iptables-extensions`, `man nft`
- Netfilter: <https://www.netfilter.org/documentation/>

---

➡️ **Tiếp theo:** làm [KALI-LAB/c6-b4/lab.md](../../KALI-LAB/c6-b4/lab.md) (trên Kali: `cd ~/learn-linux/c6-b4`)
