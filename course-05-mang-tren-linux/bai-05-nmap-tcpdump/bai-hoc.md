# Bài 5 · Nmap và tcpdump trên localhost

> **Course 5: Mạng trên Linux cho pentest** · Mã bài: `c5-b5` · ⏱ ~2,5 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Hiểu các trạng thái cổng `open`, `closed`, `filtered` và các kiểu quét cơ bản của nmap.
- Quét cổng, nhận diện dịch vụ và phiên bản bằng `nmap -sV`, lưu kết quả bằng `-oN`.
- Bắt gói tin bằng `tcpdump`, lọc theo cổng, lưu ra file `.pcap` và đọc lại.
- Thấy tận mắt vì sao giao thức **không mã hoá** (HTTP, FTP, Telnet) làm lộ thông tin nhạy cảm.

## 🛡️ Vì sao quan trọng với cybersecurity

**Nmap** là công cụ đầu tiên trong gần như mọi cuộc pentest: nó cho biết máy nào sống, cổng nào mở, dịch vụ gì, phiên bản nào. Phiên bản cũ là manh mối để tra lỗ hổng đã công bố. **tcpdump** cho bạn thấy dữ liệu thật đi trên dây: blue team dùng để điều tra sự cố và phát hiện kết nối lạ, pentester dùng để bắt mật khẩu, token gửi qua giao thức không mã hoá.

> ⚖️ **Chỉ quét những gì bạn sở hữu hoặc có văn bản cho phép.** Quét hệ thống của người khác có thể bị coi là hành vi tấn công, vi phạm chính sách nhà mạng, thậm chí vi phạm pháp luật. Chỗ luyện tập hợp pháp: `127.0.0.1` (như lab này), máy ảo của chính bạn (ví dụ Metasploitable trong mạng host-only), HackTheBox/TryHackMe, và `scanme.nmap.org` (Nmap cho phép quét nhẹ nhàng).

## 📘 Lý thuyết

### 1. Trạng thái cổng

| Trạng thái | Ý nghĩa |
|---|---|
| `open` | Có dịch vụ đang lắng nghe và trả lời |
| `closed` | Máy trả lời nhưng không có dịch vụ ở cổng đó |
| `filtered` | Không nhận được trả lời, thường do tường lửa chặn |

### 2. Các kiểu quét cơ bản

```bash
nmap 127.0.0.1                    # quét 1000 cổng phổ biến nhất
nmap -p 22,80,443 127.0.0.1       # chỉ các cổng chỉ định
nmap -p 8000-8100 127.0.0.1       # một dải cổng
nmap -p- 127.0.0.1                # toàn bộ 65535 cổng (lâu)
nmap -sT 127.0.0.1                # TCP connect: bắt tay đầy đủ, không cần root
sudo nmap -sS 127.0.0.1           # SYN scan: "nửa bắt tay", nhanh hơn, cần root
nmap -sn 192.168.56.0/24          # chỉ tìm máy đang sống, không quét cổng
```

| Tuỳ chọn | Ý nghĩa |
|---|---|
| `-sV` | Dò **dịch vụ và phiên bản** (đọc banner, gửi probe) |
| `-sC` | Chạy các script mặc định (thu thêm thông tin) |
| `-O` | Đoán hệ điều hành (cần root) |
| `-A` | Gộp `-sV -sC -O` và traceroute |
| `-T0`…`-T5` | Tốc độ: `-T4` nhanh, `-T1` chậm và kín đáo |
| `-n` | Không phân giải DNS |

### 3. Đọc kết quả `-sV`

```text
$ nmap -sV -p 22,80,3306 192.168.56.101
Nmap scan report for 192.168.56.101
Host is up (0.00041s latency).

PORT     STATE  SERVICE VERSION
22/tcp   open   ssh     OpenSSH 8.9p1 Ubuntu 3ubuntu0.10 (Ubuntu Linux; protocol 2.0)
80/tcp   open   http    Apache httpd 2.4.52 ((Ubuntu))
3306/tcp closed mysql
```

Cột `VERSION` là thứ quý nhất: `OpenSSH 8.9p1`, `Apache httpd 2.4.52`. Từ đó bạn tra lỗ hổng (`searchsploit`, CVE). Cần nhớ rằng phiên bản được **đoán từ banner**, và banner có thể bị sửa hoặc giả mạo.

### 4. Lưu kết quả

```bash
nmap -sV -p 1-1000 127.0.0.1 -oN scan.txt   # dạng đọc được (normal)
nmap ... -oX scan.xml                       # XML, cho công cụ khác đọc
nmap ... -oA ketqua                         # cả 3 định dạng một lúc
```

Luôn lưu kết quả quét: báo cáo pentest cần bằng chứng, và bạn sẽ không phải quét lại.

### 5. tcpdump: bắt gói tin

```bash
ip -br a                                       # xem tên interface trước
sudo tcpdump -i lo -n                          # bắt mọi gói trên loopback
sudo tcpdump -i eth0 -n -c 20                  # chỉ 20 gói rồi dừng
sudo tcpdump -i lo -n -A 'tcp port 8080'       # in nội dung dạng chữ (ASCII)
sudo tcpdump -i eth0 -n 'host 10.0.0.5 and port 80'
```

| Tuỳ chọn | Ý nghĩa |
|---|---|
| `-i IFACE` | Interface cần bắt (`lo`, `eth0`, `any`) |
| `-n` | Không đổi IP/cổng thành tên |
| `-c N` | Bắt N gói rồi dừng |
| `-A` / `-X` | In nội dung dạng ASCII / hex + ASCII |
| `-w file.pcap` | Ghi gói tin ra file (để phân tích sau, mở được bằng Wireshark) |
| `-r file.pcap` | Đọc lại file đã ghi (không cần sudo) |
| `-Z USER` | Sau khi mở interface thì chạy dưới quyền USER |

Bộ lọc (BPF) hay dùng: `port 80`, `host 1.2.3.4`, `src`/`dst`, `tcp`/`udp`/`icmp`, kết hợp bằng `and`, `or`, `not`.

Output mẫu với `-A`:

```text
10:15:01.123456 IP 127.0.0.1.51514 > 127.0.0.1.8080: Flags [P.], seq 1:79, ack 1, length 78
GET / HTTP/1.1
Host: 127.0.0.1:8080
User-Agent: curl/8.11.1
```

Ghi ra file rồi đọc lại:

```bash
sudo tcpdump -i lo -n -Z "$USER" -w ~/cap.pcap 'tcp port 8080'   # Ctrl+C để dừng
tcpdump -r ~/cap.pcap -n -A | less
```

> 💡 Trên Kali, tcpdump bỏ quyền root ngay sau khi mở interface. Nếu không có `-Z "$USER"`, nó có thể **không ghi được** file vào thư mục home của bạn (`Permission denied`).

### 6. Vì sao HTTPS quan trọng

Với HTTP, mọi thứ (header, cookie, mật khẩu, API key) đi trên dây dưới dạng chữ thường. Ai bắt được gói tin trên cùng đường truyền (Wi-Fi quán cà phê, router bị chiếm, máy trong cùng VLAN) là đọc được hết. Lab hôm nay sẽ cho bạn thấy điều đó.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `nmap -p` | Quét cổng chỉ định | `nmap -p 1-1000 127.0.0.1` |
| `nmap -sT` / `-sS` | Connect scan / SYN scan | `sudo nmap -sS host` |
| `nmap -sV` | Dò dịch vụ, phiên bản | `nmap -sV -p 22 host` |
| `nmap -oN` | Lưu kết quả | `nmap ... -oN scan.txt` |
| `tcpdump -i` | Bắt gói trên interface | `sudo tcpdump -i lo -n` |
| `tcpdump -A` | Xem nội dung gói | `sudo tcpdump -i lo -A port 80` |
| `tcpdump -w` / `-r` | Ghi / đọc file pcap | `tcpdump -r cap.pcap -A` |

## ⚠️ Lỗi hay gặp

- **Quét nhầm IP ngoài phạm vi được phép**: luôn kiểm tra lại mục tiêu trước khi Enter. Đây là lỗi nghiêm trọng nhất.
- **`-sS` báo cần quyền root**: dùng `sudo`, hoặc dùng `-sT`.
- **`tcpdump: lo: You don't have permission`**: bắt gói cần `sudo`.
- **File pcap trống hoặc không tạo được**: thêm `-Z "$USER"`, và nhớ có traffic đi qua trong lúc đang bắt.
- **Bắt sai interface**: traffic tới `127.0.0.1` đi qua `lo`, không qua `eth0`.
- **Quên dừng tcpdump**: bấm `Ctrl+C`, hoặc dùng `-c N` để tự dừng.

## ✅ Tự kiểm tra nhanh

1. Cổng `filtered` khác `closed` thế nào?
   <details><summary>Đáp án</summary><code>closed</code>: máy trả lời là không có dịch vụ. <code>filtered</code>: không có trả lời, thường do tường lửa chặn.</details>
2. Vì sao `-sT` không cần root còn `-sS` thì cần?
   <details><summary>Đáp án</summary><code>-sT</code> dùng hàm kết nối bình thường của hệ điều hành. <code>-sS</code> phải tự tạo gói SYN thô (raw packet), việc này cần quyền root.</details>
3. Nmap báo `OpenSSH 7.2p2`. Có chắc chắn máy chạy đúng phiên bản đó không?
   <details><summary>Đáp án</summary>Không chắc. Phiên bản được đoán từ banner, mà banner có thể bị sửa hoặc giả. Cần kiểm chứng thêm.</details>
4. Bạn muốn bắt traffic tới web server `127.0.0.1:8080`. Dùng interface nào?
   <details><summary>Đáp án</summary><code>lo</code> (loopback): <code>sudo tcpdump -i lo -n 'tcp port 8080'</code>.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 2 – Lab 1 (nmap -sS -sV); Lesson 9 – IDS/IPS, ví dụ rule Snort
- LabEx: *Kali Reconnaissance with Nmap and DNS*, *Observing Network Traffic with tcpdump in Kali*
- `man nmap`, `man tcpdump`, `man pcap-filter`
- Sách miễn phí *Nmap Network Scanning*: <https://nmap.org/book/>

---

➡️ **Tiếp theo:** làm [KALI-LAB/c5-b5/lab.md](../../KALI-LAB/c5-b5/lab.md) (trên Kali: `cd ~/learn-linux/c5-b5`)
