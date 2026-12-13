# Lab c6-b6 · Dựng tường lửa cho máy chủ thử nghiệm

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trên **Kali** (máy ảo của bạn), cần `sudo` · Nộp bài vào `bai-lam/c6-b6/`

> **Tình huống:** Máy chủ thử nghiệm của *Sao Mai* chạy hai web: cổng **8081** là trang chính thức, cổng **8080** là bản cũ có lỗ hổng, chưa gỡ được vì phòng Kinh doanh còn cần dữ liệu. Anh Khoa yêu cầu: "Dựng tường lửa trên chính máy đó: mặc định chặn hết, chỉ mở những gì cần, chặn hẳn 8080. Làm xong phải chứng minh bằng curl và nmap, rồi trả máy về như cũ." Bạn làm trên Kali, đóng vai máy chủ đó.

> ⚠️ **Trước khi bắt đầu:** chụp **snapshot** máy ảo Kali. Lab chỉ thêm luật vào table riêng `inet saomai` và có bước hoàn tác ở nhiệm vụ 7. Đừng làm lab này khi đang điều khiển Kali qua SSH từ máy khác.

## Sơ đồ

```text
Kali = "máy chủ thử nghiệm"
├── lo 127.0.0.1
│    ├── 8080/tcp  web cũ, có lỗ hổng   → phải CHẶN
│    └── 8081/tcp  web chính thức       → cho phép
├── eth0 ── gateway NAT ── Internet (máy chủ vẫn phải tự duyệt web, hỏi DNS được)
└── nftables: table inet saomai, chain input (policy drop)
```

| Yêu cầu | Luật cần có (bạn tự viết) |
|---|---|
| 1 | Table `inet saomai`, chain `input` gắn hook `input`, priority 0, `policy drop` |
| 2 | Cho qua gói thuộc kết nối có sẵn; bỏ gói sai trạng thái |
| 3 | Chặn kiểu `drop`, **có bộ đếm**, TCP cổng 8080 đi vào qua `lo` |
| 4 | Cho qua mọi thứ khác trên `lo` |
| 5 | Cho qua SSH (TCP 22) |
| 6 | Cho ping IPv4 (ICMP echo-request) và các loại ICMPv6 cần cho IPv6 (như mục 6 bài học) |

## Chuẩn bị

```bash
mkdir -p ~/lab-mang/c6-b6 && cd ~/lab-mang/c6-b6
command -v nft || sudo apt install -y nftables
python3 -m http.server 8080 --bind 127.0.0.1 > web8080.log 2>&1 &
python3 -m http.server 8081 --bind 127.0.0.1 > web8081.log 2>&1 &
```

## Nhiệm vụ

### Nhiệm vụ 1: Sao lưu và chụp trạng thái ban đầu

```bash
sudo nft list ruleset > ~/nft-backup.nft
{ echo "So dong ban sao luu: $(wc -l < ~/nft-backup.nft)"; cat ~/nft-backup.nft; } > backup-info.txt
```

Lưu vào `truoc.txt`: mã HTTP khi curl cổng 8080 và 8081, SYN scan hai cổng đó, và dòng đầu khi curl `https://example.com`.

<details><summary>💡 Gợi ý</summary>Mã HTTP: <code>curl -s -m 5 -o /dev/null -w "%{http_code}\n" http://127.0.0.1:8080/</code>. HTTPS: <code>curl -sI -m 5 https://example.com | head -1</code>.</details>

### Nhiệm vụ 2: Viết và nạp ruleset

Viết `saomai.nft` đáp ứng đủ 6 yêu cầu trong bảng, **đúng thứ tự**. Kiểm tra cú pháp bằng `nft -c` trước, rồi nạp. Lưu `sudo nft list ruleset` vào `ruleset.txt`.

<details><summary>💡 Gợi ý 1</summary>Khung file giống mục 3 và mục 6 bài học. Yêu cầu 3 viết dạng <code>iif "lo" tcp dport 8080 counter drop</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Thứ tự quyết định: nếu luật cho qua mọi thứ trên <code>lo</code> đứng <b>trước</b> luật chặn 8080 thì 8080 không bao giờ bị chặn.</details>

### Nhiệm vụ 3: Chứng minh từ phía người dùng

Chạy lại đúng các lệnh của `truoc.txt` (thêm `echo "exit=$?"` sau mỗi lệnh curl), cộng thêm `sudo nft list chain inet saomai input` để xem bộ đếm. Lưu tất cả vào `sau.txt`.

<details><summary>💡 Gợi ý</summary>curl 8080 sẽ chờ đủ 5 giây rồi in <code>000</code>: không ai trả lời, đúng kiểu <code>drop</code>. Mã thoát 28 của curl nghĩa là hết giờ.</details>

### Nhiệm vụ 4: Đổi `drop` thành `reject`

Anh Khoa đổi ý: người trong nội bộ dùng nhầm cổng 8080 phải **biết ngay** là bị chặn, không phải chờ. Tìm handle của luật chặn 8080, **thay** nó bằng luật `reject with tcp reset` (vẫn có `counter`). Lưu vào `reject.txt`: chain có handle sau khi thay, curl 8080 (kèm `exit=$?`), SYN scan cổng 8080.

<details><summary>💡 Gợi ý</summary><code>sudo nft -a list chain inet saomai input</code> để thấy <code># handle N</code>, rồi <code>sudo nft replace rule inet saomai input handle N ...</code> (mục 4 bài học).</details>

### Nhiệm vụ 5: Làm hỏng rồi sửa: bỏ "trạng thái"

1. Xoá luật `ct state established,related accept` (theo handle).
2. Thử `curl -sI -m 5 https://example.com | head -1; echo "exit=$?"` và `dig +time=2 +tries=1 example.com`. Chuyện gì xảy ra?
3. Đưa luật đó trở lại **đầu** chain, thử lại hai lệnh trên.

Lưu cả bốn kết quả (hỏng, rồi sửa) và chain sau khi sửa vào `stateful.txt`.

### Nhiệm vụ 6: Đọc tường lửa đời cũ

Máy chủ cũ của Sao Mai còn ba luật iptables. Đổi chúng sang nft bằng `iptables-translate` (không chạy luật thật), lưu `translate.txt`:

```text
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A INPUT -i lo -p tcp --dport 8080 -j DROP
iptables -A INPUT -p tcp -s 10.10.30.0/24 --dport 22 -j ACCEPT
```

### Nhiệm vụ 7: Hoàn tác (bắt buộc)

```bash
sudo nft delete table inet saomai
sudo nft list ruleset > sau-hoan-tac.txt
{ diff ~/nft-backup.nft sau-hoan-tac.txt && echo "GIONG BAN SAO LUU"; } > hoan-tac.txt
pkill -f "http.server 808"; rm -f web8080.log web8081.log
```

Nếu `hoan-tac.txt` không có dòng `GIONG BAN SAO LUU`: `sudo nft flush ruleset`, rồi nếu `~/nft-backup.nft` không rỗng thì `sudo nft -f ~/nft-backup.nft`, chạy lại khối trên. Vẫn rối thì quay về snapshot.

### Nhiệm vụ 8: Trả lời câu hỏi

Tạo `bai-lam/c6-b6/cau-hoi.md`:

1. Trong `sau.txt`, curl 8080 và nmap 8080 cho kết quả gì? Giải thích bằng gói (hoặc không có gói) đi về.
2. Theo `reject.txt`, kết quả đổi thế nào? Khi nào bạn chọn `drop`, khi nào `reject`?
3. Theo `stateful.txt`, vì sao bỏ một luật mà máy "mất Internet" dù không có luật nào chặn cổng 443 hay 53?
4. Nếu đổi chỗ yêu cầu 3 và 4 (cho qua `lo` trước, chặn 8080 sau), chuyện gì xảy ra? Bộ đếm của luật chặn sẽ là bao nhiêu?
5. Điền bảng so sánh, mỗi ô một cụm từ:

   | | nftables (bài này) | ACL extended Cisco | AWS Security Group | AWS Network ACL |
   |---|---|---|---|---|
   | Có trạng thái? | | | | |
   | Gắn vào đâu? | | | | |
   | Thứ tự xét luật | | | | |
   | Có luật chặn (deny)? | | | | |
   | Cần mở chiều về không? | | | | |

6. Viết lại yêu cầu "chặn TCP 8080, cho SSH chỉ từ 10.10.30.0/24" thành một ACL extended Cisco tên `MAY-CHU-VAO` (cú pháp c5-b5), áp vào cổng router `G0/1` chiều nào?

## 🏆 Thử thách thêm (không chấm điểm)

1. Thêm `log prefix "SAOMAI-DROP " ` vào luật chặn, gửi vài gói tới 8080, rồi xem `sudo journalctl -k | grep SAOMAI-DROP`.
2. Viết một chain `output` chặn Kali gọi ra cổng 4444 (cổng backdoor hay dùng ở c6-b1). Thử `nc -v -w 2 127.0.0.1 4444`.

## 📤 Nộp bài

Trong `bai-lam/c6-b6/`:

| File | Nội dung |
|---|---|
| `backup-info.txt` | Bản sao lưu ruleset ban đầu |
| `truoc.txt`, `sau.txt` | Trước và sau khi nạp tường lửa |
| `saomai.nft`, `ruleset.txt` | File ruleset bạn viết và ruleset đã nạp |
| `reject.txt` | Sau khi đổi sang `reject` |
| `stateful.txt` | Làm hỏng rồi sửa luật trạng thái |
| `translate.txt` | Ba luật iptables đổi sang nft |
| `hoan-tac.txt` | Kết quả so sánh sau khi hoàn tác |
| `cau-hoi.md` | Trả lời 6 câu hỏi và bảng so sánh |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Có bản sao lưu; trước khi nạp: 8080 và 8081 trả `200`, nmap `open`, HTTPS trả dòng `HTTP/...` | `backup-info.txt`, `truoc.txt` | 5 |
| 2 | `table inet saomai`, hook input, `policy drop`; `ct state established,related accept` đứng đầu, `ct state invalid drop`; luật 8080 trên `lo` có `counter drop` và đứng **trước** `iif "lo" accept`; có `tcp dport 22 accept`, ICMP echo-request, ICMPv6 | `saomai.nft`, `ruleset.txt` | 20 |
| 3 | 8080: `000` và `exit=28`; 8081: `200`; nmap 8080 `filtered`, 8081 `open`; HTTPS vẫn chạy; bộ đếm luật chặn lớn hơn 0 | `sau.txt` | 15 |
| 4 | Luật đã thành `reject with tcp reset` (cùng handle hoặc handle mới); curl 8080 thất bại ngay với `exit=7`; nmap 8080 `closed` | `reject.txt` | 10 |
| 5 | Khi thiếu luật trạng thái: HTTPS và `dig` thất bại (hết giờ, hoặc curl báo không phân giải được tên); sau khi chèn lại vào đầu chain: cả hai chạy, chain có luật trạng thái ở dòng đầu | `stateful.txt` | 15 |
| 6 | Đủ ba dòng `nft '...'` tương ứng ba luật iptables | `translate.txt` | 5 |
| 7 | Có dòng `GIONG BAN SAO LUU` (table `saomai` đã xoá, ruleset trở về như cũ) | `hoan-tac.txt` | 10 |
| 8 | Bảng so sánh đúng: nft có trạng thái / ACL không / SG có / NACL không; gắn vào máy / cổng + chiều / card máy ảo / subnet; trên xuống / trên xuống / xét hết / theo số; có / có / không / có; chỉ ACL và NACL phải mở chiều về | `cau-hoi.md` | 10 |
| 9 | Câu 1–4 và 6: drop không trả lời nên hết giờ và `filtered`, reject trả RST nên từ chối ngay và `closed`; chọn drop ở biên, reject trong nội bộ; thiếu luật trạng thái thì gói trả về bị `policy drop`; đổi chỗ thì 8080 lọt qua, bộ đếm bằng 0; ACL có `deny tcp any any eq 8080`, `permit tcp 10.10.30.0 0.0.0.255 any eq 22`, áp chiều `in` (hoặc chiều phù hợp, giải thích được) | `cau-hoi.md` | 10 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Kiểm tra lần cuối `sudo nft list ruleset` không còn `table inet saomai`. Xong bài này là xong 6 bài của Course 6: tiếp theo là [bài kiểm tra tổng hợp](../kiem-tra-tong-hop/bai-hoc.md).
