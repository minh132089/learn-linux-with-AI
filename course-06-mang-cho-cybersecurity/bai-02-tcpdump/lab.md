# Lab c6-b2 · Hộp đen của máy SOC

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trên **Kali** (máy ảo của bạn) · Nộp bài vào `bai-lam/c6-b2/`

> **Tình huống:** Anh Khoa muốn có một **bản ghi chuẩn** (baseline) lưu lượng "bình thường" của máy thực tập: ping ra ngoài, hỏi DNS, mở web thử nghiệm. Sau này có sự cố, SOC sẽ so bản ghi lúc đó với bản chuẩn để thấy cái gì lạ. Bạn phải bắt, lưu, đếm và giải thích được từng loại gói trong bản ghi.

> ⚖️ Chỉ bắt gói trên Kali của bạn. Bản ghi có thể chứa dữ liệu nhạy cảm: không chia sẻ ra ngoài.

## Sơ đồ

```text
Kali (máy ảo của bạn)
├── eth0  (IP NAT của bạn) ── gateway NAT ──► 1.1.1.1 (ping), máy chủ DNS trong resolv.conf
└── lo    127.0.0.1:8080  web thử nghiệm (python3 http.server)
          ▲
          └── tcpdump -i any: nghe cả hai card cùng lúc
```

| Lưu lượng | Lệnh tạo | Card | Giao thức, cổng |
|---|---|---|---|
| Ping | `ping -c 4 1.1.1.1` | eth0 | ICMP |
| Hỏi DNS | `dig example.com` | eth0 (hoặc lo nếu DNS cục bộ) | UDP 53 |
| Web thử nghiệm | `curl http://127.0.0.1:8080/` | lo | TCP 8080 |

## Chuẩn bị

```bash
mkdir -p ~/lab-mang/c6-b2 && cd ~/lab-mang/c6-b2
python3 -m http.server 8080 --bind 127.0.0.1 > web.log 2>&1 &
curl -s -o /dev/null -w "%{http_code}\n" http://127.0.0.1:8080/    # phải in 200
```

## Nhiệm vụ

### Nhiệm vụ 1: Card nào bắt được

Liệt kê các card tcpdump bắt được, lưu `card.txt`.

### Nhiệm vụ 2: Bắt bản ghi chuẩn

Terminal 1: bắt trên **mọi card**, không đổi tên, chỉ giữ ICMP, cổng 53 và TCP 8080, ghi vào `bai.pcap`.

Terminal 2: tạo lưu lượng:

```bash
ping -c 4 1.1.1.1; dig example.com > /dev/null; curl -s http://127.0.0.1:8080/ > /dev/null
```

Quay lại terminal 1, bấm `Ctrl+C`. Copy ba dòng thống kê (`... packets captured` ...) vào `bat-goi.txt`, và ghi thêm dòng lệnh tcpdump bạn đã dùng ở đầu file.

<details><summary>💡 Gợi ý 1</summary>Card là <code>any</code>. Bộ lọc nối ba điều kiện bằng <code>or</code>, nhớ nháy đơn.</details>
<details><summary>💡 Gợi ý 2</summary><code>sudo tcpdump -i any -n -w bai.pcap '... or ... or ...'</code>. Báo <code>Permission denied</code> thì thêm <code>-Z $USER</code>.</details>

### Nhiệm vụ 3: Đọc lại bản ghi

```bash
tcpdump -r bai.pcap -n > doc-tat-ca.txt
```

Mở file, tìm cho được: ICMP echo request/reply, câu hỏi DNS `A? example.com.` và câu trả lời, các gói TCP tới 8080.

### Nhiệm vụ 4: Đếm bằng bộ lọc

Tự viết bộ lọc khi **đọc** `bai.pcap` để đếm số gói của từng loại dưới đây. Ghi vào `dem.txt` theo mẫu `<bộ lọc> => <số gói>`, mỗi loại một dòng:

1. Mọi gói ICMP.
2. Mọi gói DNS.
3. Mọi gói TCP cổng 8080.
4. Gói SYN mở kết nối (có SYN, không có ACK).
5. Gói đi **từ** client **tới** cổng 8080 (chỉ một chiều).

<details><summary>💡 Gợi ý 1</summary>Mẫu cho dòng 1: <code>echo "icmp => $(tcpdump -r bai.pcap -n 'icmp' 2&gt;/dev/null | wc -l)" &gt;&gt; dem.txt</code>. Các dòng sau chỉ đổi bộ lọc.</details>
<details><summary>💡 Gợi ý 2</summary>Dòng 4 dùng <code>tcp[tcpflags]</code> (mục 6 bài học). Dòng 5: cổng <b>đích</b> là 8080, có từ khoá <code>dst</code>.</details>

### Nhiệm vụ 5: Bắt tay ba bước trong bản ghi

Lấy **3 gói TCP đầu tiên** của cổng 8080 từ `bai.pcap`, lưu `bat-tay.txt`. Đánh dấu bên cạnh mỗi dòng (sửa file bằng tay) `<- buoc 1`, `<- buoc 2`, `<- buoc 3`.

<details><summary>💡 Gợi ý</summary>Thêm <code>-c 3</code> khi đọc file, hoặc nối <code>| head -n 3</code>.</details>

### Nhiệm vụ 6: Thấy nội dung chữ rõ

Đọc lại các gói TCP 8080 **có nội dung**, in dạng ASCII, chỉ giữ dòng chứa `GET`, `Host`, `User-Agent`, `Server`. Lưu `noi-dung.txt`.

### Nhiệm vụ 7: Bắt hụt rồi sửa

Một đồng nghiệp bắt web thử nghiệm như sau, chờ mãi không thấy gì:

```bash
sudo tcpdump -i eth0 -n -c 5 'tcp port 8080'     # terminal 1, để chạy
curl -s http://127.0.0.1:8080/ > /dev/null       # terminal 2, chạy 3 lần
```

Làm lại đúng như vậy, chờ 10 giây rồi `Ctrl+C`, copy toàn bộ output terminal 1 vào `loi.txt`. Sửa lệnh cho đúng, bắt lại (vẫn `-c 5`), nối output lần đúng vào cuối `loi.txt`.

### Nhiệm vụ 8: Dọn dẹp và trả lời câu hỏi

```bash
pkill -f "http.server 8080"; rm -f web.log
```

Tạo `bai-lam/c6-b2/cau-hoi.md`:

1. Vì sao nhiệm vụ 2 phải dùng `-i any`? Nếu chỉ bắt trên `eth0` thì mất loại gói nào?
2. Trong `doc-tat-ca.txt`, mỗi dòng có thêm `eth0`/`lo` và `In`/`Out`. Hai thông tin đó cho bạn biết gì?
3. Số gói ICMP trong `dem.txt` là bao nhiêu? Giải thích con số đó từ lệnh `ping -c 4`.
4. Câu hỏi DNS đi tới IP nào, cổng nào? IP đó khớp với `nameserver` trong `/etc/resolv.conf` không?
5. Trong `bat-tay.txt`, ghi cờ của từng bước và giải thích `ack` ở bước 2 liên quan thế nào tới `seq` ở bước 1.
6. Nhiệm vụ 7 bắt hụt vì sao? Ngoài đời, lỗi "bắt sai chỗ" này có thể làm SOC kết luận sai thế nào?
7. Dựa vào `noi-dung.txt`: một kẻ nghe lén trên đường đi thấy được gì? Nếu web dùng HTTPS thì sao?

## 🏆 Thử thách thêm (không chấm điểm)

1. Bắt 20 gói ARP trên `eth0` với `-e` và xem MAC của gateway NAT. So với `ip neigh`.
2. Thử `-tttt` và `-vv` khi đọc `bai.pcap`: TTL của gói ICMP reply là bao nhiêu? Đoán xem 1.1.1.1 cách bạn mấy chặng (c1-b6).

## 📤 Nộp bài

Trong `bai-lam/c6-b2/`:

| File | Nội dung |
|---|---|
| `bai.pcap` | Bản ghi chuẩn (nếu chép được file nhị phân) |
| `card.txt` | Danh sách card |
| `bat-goi.txt` | Lệnh bắt và thống kê `packets captured` |
| `doc-tat-ca.txt` | Toàn bộ `bai.pcap` dạng chữ |
| `dem.txt` | 5 bộ lọc và số gói |
| `bat-tay.txt` | 3 gói bắt tay, có đánh dấu bước |
| `noi-dung.txt` | Dòng HTTP chữ rõ |
| `loi.txt` | Lần bắt hụt và lần bắt đúng |
| `cau-hoi.md` | Trả lời 7 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Danh sách card có `lo`, `any` và card ra mạng (eth0 hoặc tên tương đương) | `card.txt` | 5 |
| 2 | Lệnh bắt có `-i any`, `-n`, `-w bai.pcap` và bộ lọc ICMP / cổng 53 / TCP 8080 trong nháy đơn; số gói bắt được lớn hơn 0 | `bat-goi.txt` | 10 |
| 3 | Bản ghi có ICMP echo request và reply, câu hỏi `A? example.com.` và trả lời, gói TCP tới/từ cổng 8080 | `doc-tat-ca.txt` | 15 |
| 4 | Đủ 5 bộ lọc đúng cú pháp (dòng 4 dùng `tcp[tcpflags]`, dòng 5 dùng `dst port 8080`); các số đếm khớp với `doc-tat-ca.txt` | `dem.txt` | 20 |
| 5 | Ba dòng đầu là `[S]` (client → 8080), `[S.]` (8080 → client), `[.]` (client → 8080), đánh dấu đúng bước | `bat-tay.txt` | 10 |
| 6 | Thấy `GET / HTTP/1.1`, `Host: 127.0.0.1:8080` và dòng `Server: SimpleHTTP` | `noi-dung.txt` | 10 |
| 7 | Lần đầu 0 gói trên `eth0`; lần sửa dùng `-i lo` (hoặc `any`) và bắt được 5 gói cổng 8080 | `loi.txt` | 10 |
| 8 | Câu 1–4: `any` vì web ở `lo` còn ping/DNS ở `eth0`; tên card + chiều cho biết gói đi đường nào, vào hay ra; ICMP = 4 request + 4 reply (nếu mạng chặn ping thì giải thích số thực tế); IP DNS khớp `resolv.conf`, cổng 53 | `cau-hoi.md` | 10 |
| 9 | Câu 5–7: SYN, SYN-ACK, ACK và ack bước 2 = seq bước 1 + 1; bắt hụt vì gói 127.0.0.1 chỉ đi trên `lo`, có thể kết luận nhầm "không có lưu lượng"; HTTP lộ toàn bộ header/nội dung, HTTPS chỉ lộ IP, cổng, kích thước | `cau-hoi.md` | 10 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Giữ `bai.pcap`: bài c6-b3 sẽ mở lại nó trong Wireshark để khởi động.
