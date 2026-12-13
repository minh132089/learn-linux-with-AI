# Lab c6-b3 · Mật khẩu bay qua dây

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trên **Kali** (máy ảo của bạn), dùng Wireshark và `tshark` · Nộp bài vào `bai-lam/c6-b3/`

> **Tình huống:** Phòng Kế toán của *Sao Mai* đang dùng thử một trang nội bộ đăng nhập qua **HTTP**. Chị Lan (trưởng phòng) bảo: "Mạng nội bộ của công ty mình, ai mà xem được". Anh Khoa giao bạn dựng lại tình huống trên Kali, bắt gói và **chứng minh bằng hình ảnh** rằng ai đứng trên đường đi cũng đọc được mật khẩu; rồi so sánh với HTTPS để đề xuất chuyển đổi.

> ⚖️ Mật khẩu trong lab là mật khẩu giả (`Lab123`, `SaoMai@123`). Chỉ bắt lưu lượng của chính Kali.

## Sơ đồ

```text
Kali (máy ảo của bạn)
├── lo    curl ──POST /login, Basic Auth──► 127.0.0.1:8080 (python3 http.server)
│         ▲ bắt ở đây: web.pcap
└── eth0  curl ──HTTPS──► example.com:443
          ▲ bắt ở đây: https.pcap
```

| Lưu lượng | Lệnh tạo | Card | File bắt |
|---|---|---|---|
| Form đăng nhập HTTP | `curl -d "user=test&pass=Lab123" ...` | lo | `web.pcap` |
| HTTP Basic Auth | `curl -u admin:SaoMai@123 ...` | lo | `web.pcap` |
| HTTPS | `curl -s https://example.com` | eth0 | `https.pcap` |

## Chuẩn bị

```bash
mkdir -p ~/lab-mang/c6-b3 && cd ~/lab-mang/c6-b3
cp ~/lab-mang/c6-b2/bai.pcap . 2>/dev/null || echo "Khong co bai.pcap: lam lai nhiem vu 2 cua lab c6-b2"
python3 -m http.server 8080 --bind 127.0.0.1 > web.log 2>&1 &
```

## Nhiệm vụ

### Nhiệm vụ 1: Khởi động với bản ghi cũ

Mở `bai.pcap` (từ lab c6-b2) trong Wireshark, thử vài display filter. Sau đó dùng `tshark` đếm số gói khớp ba display filter dưới đây, ghi vào `khoi-dong.txt` theo mẫu `<filter> => <số gói>`:

1. Mọi gói DNS.
2. Gói SYN mở kết nối (SYN bật, ACK tắt).
3. Gói ICMP echo request (trường `icmp.type` bằng 8).

<details><summary>💡 Gợi ý</summary><code>echo "dns => $(tshark -r bai.pcap -Y 'dns' | wc -l)" &gt;&gt; khoi-dong.txt</code>. Hai số đầu nên khớp với <code>dem.txt</code> của lab c6-b2.</details>

### Nhiệm vụ 2: Bắt cảnh đăng nhập

Bắt trên card **loopback**, chỉ TCP cổng 8080, lưu thành `web.pcap`. Cách 1: Wireshark, chọn `Loopback: lo`, ô capture filter gõ `tcp port 8080`, bấm Start; xong thì *File › Save As* chọn định dạng pcap. Cách 2 (khi Wireshark không thấy card `lo`): `tcpdump` như bài c6-b2.

Trong lúc đang bắt, chạy ở terminal khác:

```bash
curl -s -d "user=test&pass=Lab123" http://127.0.0.1:8080/login > /dev/null
curl -s -u admin:SaoMai@123 http://127.0.0.1:8080/ > /dev/null
```

Dừng bắt. Kiểm tra bằng: `tshark -r web.pcap -Y 'http.request' > http-request.txt`.

> Server thử nghiệm không xử lý POST nên trả `501`. Không sao: mật khẩu đã bay qua dây **trước** khi server trả lời.

### Nhiệm vụ 3: Lọc đúng gói

Trong Wireshark (mở `web.pcap`), viết display filter chỉ hiện yêu cầu HTTP **POST**. Chụp màn hình thấy thanh lọc xanh và danh sách gói, lưu `loc.png`.

### Nhiệm vụ 4: Follow TCP Stream

Chuột phải gói POST › **Follow › TCP Stream**. Chụp cửa sổ thấy nguyên văn `user=test&pass=Lab123` và câu trả lời của server, lưu `follow-post.png`.

### Nhiệm vụ 5: Rút mật khẩu bằng tshark

Dùng `tshark -T fields` để in ra:

1. Tên và giá trị các ô của form POST → `form.txt`.
2. Thông tin đăng nhập Basic đã được Wireshark giải base64 → `basic.txt`. Thêm vào cuối file dòng tự giải chuỗi base64 bằng lệnh `base64 -d`.

<details><summary>💡 Gợi ý 1</summary>Form: lọc <code>urlencoded-form</code>, lấy trường <code>urlencoded-form.key</code> và <code>urlencoded-form.value</code> (mục 7 bài học).</details>
<details><summary>💡 Gợi ý 2</summary>Basic: lọc <code>http.authorization</code>, lấy trường <code>http.authbasic</code>. Chuỗi base64 gốc nằm trong trường <code>http.authorization</code>.</details>

### Nhiệm vụ 6: Toàn cảnh bản ghi

Lưu vào `thong-ke.txt`: Protocol Hierarchy và Conversations TCP của `web.pcap`, xuất bằng `tshark -q -z`.

### Nhiệm vụ 7: So sánh với HTTPS

1. Bắt trên card ra mạng (`eth0` hoặc tên của bạn), chỉ TCP cổng 443, lưu `https.pcap`, trong lúc chạy `curl -s https://example.com > /dev/null`.
2. `tls-sni.txt`: dùng `tshark` lọc gói TLS Client Hello, in IP đích và tên miền trong SNI.
3. `dem-noi-dung.txt`: hai dòng. Dòng 1: số gói trong `https.pcap` chứa chuỗi `Example Domain`. Dòng 2: số dòng chứa `Example Domain` khi tải thẳng trang bằng `curl -s https://example.com`.
4. Trong Wireshark, Follow **TLS Stream** (hoặc TCP Stream) một kết nối của `https.pcap`, chụp `follow-tls.png`.

<details><summary>💡 Gợi ý</summary>Client Hello: <code>tls.handshake.type == 1</code>; trường SNI: <code>tls.handshake.extensions_server_name</code>. Đếm chuỗi: display filter <code>frame contains "Example Domain"</code> rồi <code>| wc -l</code>; với curl dùng <code>grep -c</code>.</details>

### Nhiệm vụ 8: Lọc sai rồi sửa

Một đồng nghiệp chạy `tshark -r web.pcap -Y 'port 8080'` và nhận lỗi. Chạy lại đúng lệnh đó, lưu cả thông báo lỗi vào `loi-filter.txt` (`2>&1`). Viết lại cho đúng cú pháp display filter, nối kết quả (vài dòng đầu) vào cuối file.

### Nhiệm vụ 9: Dọn dẹp và trả lời câu hỏi

```bash
pkill -f "http.server 8080"; rm -f web.log
```

Tạo `bai-lam/c6-b3/cau-hoi.md`:

1. Trong `follow-post.png`, phần nào là client gửi, phần nào server trả? Dựa vào đâu?
2. Kẻ nghe lén cần đứng ở đâu trong mạng Sao Mai thì bắt được gói như bạn vừa bắt? Kể hai cách hắn có thể "đứng" được ở đó (gợi ý: c1-b4, c1-b6).
3. Basic Auth dùng base64. Vì sao base64 không phải là mã hoá?
4. Theo `tls-sni.txt` và `dem-noi-dung.txt`: với HTTPS, kẻ nghe lén thấy được gì, không thấy được gì?
5. Vì sao `port 8080` chạy được với `tcpdump` mà lỗi với `tshark -Y`?
6. Viết 3 câu đề xuất gửi chị Lan: chuyển trang nội bộ sang gì, vì sao, và kể thêm 2 giao thức chữ rõ khác Sao Mai nên tắt.

## 🏆 Thử thách thêm (không chấm điểm)

1. Mở **Tools › Credentials** trong Wireshark với `web.pcap`: nó tìm thấy gì?
2. Tải một file nhỏ qua web thử nghiệm (`curl -s http://127.0.0.1:8080/web.log`), bắt gói, rồi dùng **File › Export Objects › HTTP** để lấy lại file từ pcap.

## 📤 Nộp bài

Trong `bai-lam/c6-b3/`:

| File | Nội dung |
|---|---|
| `web.pcap`, `https.pcap` | Hai bản ghi (nếu chép được file nhị phân) |
| `khoi-dong.txt` | 3 display filter trên `bai.pcap` và số gói |
| `http-request.txt` | Các yêu cầu HTTP trong `web.pcap` |
| `loc.png`, `follow-post.png`, `follow-tls.png` | Ảnh Wireshark |
| `form.txt`, `basic.txt` | Mật khẩu rút bằng `tshark` |
| `thong-ke.txt` | Protocol Hierarchy và Conversations |
| `tls-sni.txt`, `dem-noi-dung.txt` | So sánh HTTPS |
| `loi-filter.txt` | Lọc sai và lọc đúng |
| `cau-hoi.md` | Trả lời 6 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Ba display filter đúng cú pháp (`dns`, `tcp.flags.syn == 1 && tcp.flags.ack == 0`, `icmp.type == 8`) kèm số gói | `khoi-dong.txt` | 5 |
| 2 | Có `POST /login` và `GET /` trong `web.pcap` | `http-request.txt` | 10 |
| 3 | Thanh lọc xanh với `http.request.method == "POST"` (hoặc tương đương), chỉ hiện gói POST | `loc.png` | 10 |
| 4 | Follow Stream thấy `user=test&pass=Lab123` (phía client) và dòng `501` (phía server) | `follow-post.png` | 15 |
| 5 | `form.txt` có `user,pass` và `test,Lab123`; `basic.txt` có `admin:SaoMai@123` và dòng tự giải `base64 -d` ra cùng kết quả | `form.txt`, `basic.txt` | 15 |
| 6 | Có bảng Protocol Hierarchy (thấy `http`) và Conversations TCP giữa các cổng của 127.0.0.1 | `thong-ke.txt` | 10 |
| 7 | SNI là `example.com`; số gói chứa `Example Domain` trong `https.pcap` là 0, còn curl thấy ít nhất 1; ảnh Follow TLS chỉ thấy dữ liệu không đọc được | `tls-sni.txt`, `dem-noi-dung.txt`, `follow-tls.png` | 15 |
| 8 | Có lỗi của `-Y 'port 8080'` và lệnh sửa dùng `tcp.port == 8080` chạy ra gói | `loi-filter.txt` | 5 |
| 9 | Câu 1–6: đỏ/xanh theo client/server; đứng cùng đường (hub, cổng SPAN, ARP spoofing, MAC flooding); base64 giải ngược không cần khoá; HTTPS lộ IP, SNI, kích thước, không lộ nội dung; `port` là BPF, display filter dùng tên trường; đề xuất HTTPS và tắt Telnet, FTP, SNMPv2c... | `cau-hoi.md` | 15 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Nếu bạn còn lẫn capture filter với display filter, ghi lại: bài kiểm tra cuối course có hỏi.
