# Lab c6-b4 · Kiểm kê cổng như kẻ tấn công

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trên **Kali** (máy ảo của bạn) · Nộp bài vào `bai-lam/c6-b4/`

> **Tình huống:** Sao Mai sắp đưa một máy chủ thử nghiệm lên mạng. Trước đó, anh Khoa muốn bạn **nhìn nó bằng con mắt kẻ tấn công**: quét từ bên ngoài, so với những gì máy tự khai, xem nmap có bị lừa không. Bạn dựng ba dịch vụ trên Kali để mô phỏng máy chủ đó, quét chúng, rồi luyện thêm trên `scanme.nmap.org`.

> ⚖️ **Chỉ quét**: `127.0.0.1`, IP của chính Kali, dải mạng NAT của máy ảo (nếu Kali ở chế độ NAT), và `scanme.nmap.org` (nhẹ, không `-A`, không `-T5`). Không quét mạng nhà, mạng công ty, hay bất kỳ IP nào khác.

## Sơ đồ

```text
Kali (máy ảo của bạn)                               Internet
├── lo 127.0.0.1                                      │
│    ├── 2222/tcp  "SSH" giả (script Python)          ▼
│    ├── 8080/tcp  web thử nghiệm               scanme.nmap.org
│    └── 5005/udp  dịch vụ UDP im lặng          (chỉ --top-ports 20 -sV)
└── eth0 ── gateway NAT ── Internet
```

| Dịch vụ | Mở bằng | Địa chỉ:cổng | Giao thức |
|---|---|---|---|
| "SSH" giả | `python3 fake-ssh.py` | 127.0.0.1:2222 | TCP |
| Web thử nghiệm | `python3 -m http.server` | 127.0.0.1:8080 | TCP |
| UDP im lặng | `python3 -c ...` | 127.0.0.1:5005 | UDP |

## Chuẩn bị

```bash
mkdir -p ~/lab-mang/c6-b4 && cd ~/lab-mang/c6-b4
cat > fake-ssh.py <<'EOF'
import socket
s = socket.socket()
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(("127.0.0.1", 2222))
s.listen()
while True:
    conn, addr = s.accept()
    conn.sendall(b"SSH-2.0-OpenSSH_8.9p1 Ubuntu-3ubuntu0.10\r\n")
    conn.close()
EOF
python3 fake-ssh.py &
python3 -m http.server 8080 --bind 127.0.0.1 > web.log 2>&1 &
python3 -c "import socket, time; u = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); u.bind(('127.0.0.1', 5005)); time.sleep(7200)" &
```

## Nhiệm vụ

### Nhiệm vụ 1: Máy tự khai gì

Liệt kê cổng TCP và UDP đang chờ, kèm tiến trình, chỉ giữ dòng có `127.0.0.1`. Lưu `ss-dich-vu.txt`.

### Nhiệm vụ 2: SYN scan mọi cổng TCP

Quét **SYN** cả 65535 cổng TCP của `127.0.0.1`, lưu kết quả bằng tuỳ chọn của nmap (không dùng `>`) vào `quet-sS.txt`.

<details><summary>💡 Gợi ý</summary>Ba thứ: kiểu quét <code>-sS</code> (cần <code>sudo</code>), chọn mọi cổng <code>-p-</code>, lưu dạng chữ <code>-oN</code>.</details>

### Nhiệm vụ 3: Nmap có bị lừa không

Dò dịch vụ và phiên bản của **hai cổng TCP** vừa tìm thấy, lưu `quet-sV.txt`.

### Nhiệm vụ 4: Quét UDP

Quét UDP hai cổng `5005` và `5006` của `127.0.0.1`, có ghi **lý do** của từng trạng thái. Lưu `quet-sU.txt`.

<details><summary>💡 Gợi ý</summary><code>-sU</code> cần <code>sudo</code>; tuỳ chọn ghi lý do là <code>--reason</code>.</details>

### Nhiệm vụ 5: Ai đang sống trong mạng ảo

Xem `ip route` để biết Kali đang ở dải nào.

- Kali ở mạng **NAT** của VirtualBox/VMware (ví dụ `10.0.2.0/24`, hoặc `192.168.x.0/24` có gateway `.2`): chạy `-sn` cả dải đó.
- Kali ở chế độ **Bridged** (cùng dải với Windows và mạng nhà): **chỉ** chạy `-sn` với IP của chính Kali.

Lưu `quet-sn.txt`, dòng đầu file ghi tay `Che do mang: NAT` hoặc `Che do mang: Bridged`.

### Nhiệm vụ 6: SYN scan và connect scan trên dây

Terminal 1 (bắt và đồng thời ghi file):

```bash
sudo tcpdump -i lo -n -l 'tcp port 8080' | tee syn.txt
```

Terminal 2: chạy **SYN scan** chỉ cổng 8080 của `127.0.0.1`. Chờ xong, `Ctrl+C` ở terminal 1. Làm lại y như vậy với `tee connect.txt` và **connect scan** cổng 8080.

<details><summary>💡 Gợi ý</summary>Hai lệnh quét chỉ khác một chữ cái sau <code>-s</code>. Connect scan không cần <code>sudo</code>.</details>

### Nhiệm vụ 7: Quét nhẹ máy được phép

```bash
nmap -sV --top-ports 20 scanme.nmap.org -oN scanme.txt -oX scanme.xml
```

Mất 1–2 phút. Không thêm `-A`, `-T4`, `-T5`, `-p-`.

### Nhiệm vụ 8: Hỏng rồi sửa

Ghi tất cả vào `loi.txt` (lệnh và output):

1. Chạy SYN scan cổng 8080 **không có `sudo`**: nmap báo gì?
2. Tắt web thử nghiệm (`pkill -f "http.server 8080"`), quét lại cổng 8080 có `--reason`: trạng thái là gì?
3. Mở lại web thử nghiệm (lệnh ở phần Chuẩn bị), quét lại cổng 8080: trạng thái đã trở lại chưa?

### Nhiệm vụ 9: Dọn dẹp và trả lời câu hỏi

```bash
pkill -f fake-ssh.py; pkill -f "http.server 8080"; pkill -f SOCK_DGRAM; rm -f web.log
sudo ss -tulpn | grep 127.0.0.1     # không còn 2222, 8080, 5005
```

Tạo `bai-lam/c6-b4/cau-hoi.md`:

1. So `quet-sS.txt` với `ss-dich-vu.txt`: khớp ở đâu? Vì sao cổng 5005 không có trong `quet-sS.txt`?
2. Theo `quet-sV.txt`, nmap nói cổng 2222 chạy gì? Thật ra nó là gì? Điều này dạy bạn gì về việc tin kết quả `-sV`, và honeypot lợi dụng điều này thế nào?
3. Giải thích `open|filtered` của 5005 và `closed` của 5006 bằng gói nmap nhận được (hoặc không nhận được).
4. So `syn.txt` và `connect.txt`: khác nhau ở gói nào? Kiểu nào web Python "thấy" một kết nối thật?
5. `scanme.nmap.org` mở những cổng nào, phần mềm gì, phiên bản nào? Vì sao không được chạy `-A -T5 -p-` vào máy đó, và vì sao không được quét mạng nhà hàng xóm "để học"?
6. Là SOC, bạn phát hiện ai đó đang quét máy chủ Sao Mai bằng dấu hiệu gì trong pcap? Viết một display filter Wireshark giúp thấy dấu hiệu đó.

## 🏆 Thử thách thêm (không chấm điểm)

1. Chạy `sudo nmap -O 127.0.0.1`: nmap đoán hệ điều hành gì? Độ chính xác bao nhiêu phần trăm?
2. Khi học xong c6-b6, thêm luật `drop` cổng 8080 trên `lo` rồi quét lại: cổng đổi sang `filtered`.

## 📤 Nộp bài

Trong `bai-lam/c6-b4/`:

| File | Nội dung |
|---|---|
| `ss-dich-vu.txt` | Dịch vụ máy tự khai |
| `quet-sS.txt`, `quet-sV.txt`, `quet-sU.txt`, `quet-sn.txt` | Kết quả nmap trên Kali (lưu bằng `-oN`) |
| `syn.txt`, `connect.txt` | Gói của SYN scan và connect scan |
| `scanme.txt`, `scanme.xml` | Kết quả quét `scanme.nmap.org` |
| `loi.txt` | Hỏng rồi sửa |
| `cau-hoi.md` | Trả lời 6 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Có `127.0.0.1:2222` và `127.0.0.1:8080` LISTEN, `127.0.0.1:5005` UNCONN (udp), kèm tiến trình `python3` | `ss-dich-vu.txt` | 10 |
| 2 | Lệnh có `-sS -p-` và `-oN`; 2222, 8080 `open`, các cổng còn lại `closed` (reset); khớp `ss-dich-vu.txt` | `quet-sS.txt` | 10 |
| 3 | 8080 nhận ra `SimpleHTTPServer` / Python; 2222 bị báo là `ssh` (OpenSSH, Ubuntu) dù thật ra là script Python trên Kali | `quet-sV.txt` | 15 |
| 4 | 5005/udp `open\|filtered` (no-response), 5006/udp `closed` (port-unreach) | `quet-sU.txt` | 10 |
| 5 | Có dòng chế độ mạng; mục tiêu đúng luật (dải NAT, hoặc chỉ IP của Kali nếu Bridged); có ít nhất một `Host is up` | `quet-sn.txt` | 5 |
| 6 | `syn.txt`: `[S]` → 8080, `[S.]` trả về, rồi `[R]` (không có `[.]` hoàn tất bắt tay); `connect.txt`: `[S]`, `[S.]`, `[.]`, rồi `[R.]` hoặc `[F.]` | `syn.txt`, `connect.txt` | 15 |
| 7 | Lệnh đúng `-sV --top-ports 20` (không `-A`, `-T5`); 22/tcp và 80/tcp `open` có cột VERSION | `scanme.txt` | 10 |
| 8 | Có thông báo cần quyền root; 8080 `closed` (reset) khi tắt web; `open` lại sau khi mở | `loi.txt` | 10 |
| 9 | Câu 1–6: 5005 là UDP nên quét TCP không thấy; `-sV` tin banner nên bị lừa, honeypot dùng banner giả; UDP im lặng vs ICMP port unreachable; SYN scan không hoàn tất bắt tay nên ứng dụng không thấy, connect scan thì có; nêu đúng cổng/phiên bản scanme và lý do pháp lý, đạo đức; dấu hiệu nhiều SYN tới nhiều cổng từ một IP, filter `tcp.flags.syn == 1 && tcp.flags.ack == 0` | `cau-hoi.md` | 15 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Nếu bạn còn lẫn `filtered` với `closed`, ghi lại: bài c6-b6 sẽ tạo ra cả hai bằng tường lửa.
