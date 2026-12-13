# Bài 3 · Phân tích gói với Wireshark

> **Course 6: Mạng cho cybersecurity trên Kali** · Mã bài: `c6-b3` · ⏱ ~2,5 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Đi lại trong giao diện **ba khung** của Wireshark, mở file pcap hoặc bắt trực tiếp trên một card.
- Viết **display filter** theo trường giao thức (`ip.addr`, `tcp.port`, `http.request`, `dns`, cờ TCP, `frame contains`) và phân biệt với capture filter BPF.
- Dùng **Follow TCP Stream** để đọc lại cả cuộc hội thoại giữa client và server.
- Dùng **Statistics** (Protocol Hierarchy, Conversations) để có bức tranh tổng thể của một bản ghi.
- Dùng `tshark` trên dòng lệnh để lọc và rút trường ra file chữ.
- Chứng minh bằng gói thật vì sao giao thức **chữ rõ** (cleartext) nguy hiểm, và TLS che được gì, không che được gì.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Wireshark là công cụ phân tích gói phổ biến nhất thế giới. Người SOC dùng nó để điều tra cảnh báo, người pentest dùng nó để tìm mật khẩu đi chữ rõ, người quản trị dùng nó để chứng minh "lỗi do ứng dụng chứ không phải do mạng". Một bài học đắt giá mà ai cũng nên tự thấy một lần: chỉ cần đứng được trên đường đi, ai cũng đọc được mật khẩu gửi qua HTTP, FTP, Telnet. Đó là lý do mọi chuẩn bảo mật đều yêu cầu mã hoá đường truyền.

- CCNA mục 5.1: khái niệm bảo mật (mối đe doạ, lỗ hổng, cách giảm thiểu). Bạn đã thấy Telnet lộ chữ trong Simulation ở c3-b1; bài này thấy điều đó trên gói thật.

## 📘 Lý thuyết

### 1. Wireshark và tshark

- **Wireshark**: giao diện đồ hoạ, mở trên Kali bằng menu hoặc gõ `wireshark &`.
- **tshark**: bản dòng lệnh, cùng bộ giải mã (dissector), hợp để chạy trên máy chủ và để xuất kết quả ra file chữ.
- **Mở file** (`File › Open`, hoặc `wireshark bai.pcap &`) không cần quyền gì đặc biệt. **Bắt trực tiếp** thì user phải được phép bắt gói. Nếu Wireshark không liệt kê card `lo`, `eth0`: bắt bằng `tcpdump -w` (bài c6-b2) rồi mở file, cách này luôn chạy.

### 2. Giao diện ba khung

```text
┌─ Thanh display filter ─────────────────────────────────────────┐
├─ 1. Packet List: mỗi dòng một gói (No., Time, Source,          │
│     Destination, Protocol, Length, Info)                       │
├─ 2. Packet Details: các lớp header xếp chồng, bấm ▸ để mở     │
│     Frame › Ethernet II › Internet Protocol › TCP › HTTP        │
├─ 3. Packet Bytes: gói dạng hex và ASCII                        │
└─ Thanh trạng thái: Packets: 120 · Displayed: 8 ────────────────┘
```

Bấm một trường ở khung 2, thanh trạng thái hiện **tên trường** (ví dụ `http.request.method`): đó chính là tên bạn dùng trong display filter. Chuột phải vào trường › **Apply as Filter** để Wireshark tự viết bộ lọc.

### 3. Display filter

Cú pháp: `tên_trường toán_tử giá_trị`, nối bằng `&&` (và), `||` (hoặc), `!` (không). Thanh lọc **xanh** là đúng cú pháp, **đỏ** là sai.

| Display filter | Hiện gì |
|---|---|
| `ip.addr == 127.0.0.1` | Gói có IP nguồn **hoặc** đích là 127.0.0.1 |
| `ip.src == 10.0.2.15` | Chỉ theo nguồn |
| `tcp.port == 8080` | TCP cổng 8080, hai chiều |
| `dns` | Mọi gói DNS |
| `http.request` | Mọi yêu cầu HTTP |
| `http.request.method == "POST"` | Chỉ POST (chuỗi phải trong nháy kép) |
| `tcp.flags.syn == 1 && tcp.flags.ack == 0` | Gói SYN mở kết nối |
| `tcp.flags.reset == 1` | Gói RST |
| `frame contains "pass"` | Gói có chuỗi `pass` ở bất kỳ đâu |
| `http.authorization` | Yêu cầu HTTP có gửi thông tin đăng nhập |
| `tls.handshake.type == 1` | Gói TLS Client Hello |
| `!(arp || dns)` | Ẩn ARP và DNS cho đỡ rối |

### 4. Capture filter khác display filter

| | Capture filter | Display filter |
|---|---|---|
| Cú pháp | BPF: `tcp port 8080` | Trường Wireshark: `tcp.port == 8080` |
| Lúc nào | Trước khi bắt, ô ở màn hình chọn card | Sau khi bắt, thanh lọc phía trên |
| Gói bị loại | **Mất hẳn**, không vào file | Chỉ bị ẩn, file vẫn đủ |
| Dùng trong | `tcpdump`, ô Capture filter | Wireshark, `tshark -Y` |

Gõ `port 8080` vào thanh display filter sẽ đỏ: đó là cú pháp BPF.

### 5. Follow TCP Stream

Chuột phải vào một gói TCP › **Follow › TCP Stream** (hoặc `Ctrl+Alt+Shift+T`). Wireshark ghép mọi gói của kết nối đó thành một cuộc hội thoại:

```text
POST /login HTTP/1.1                       ← chữ đỏ: client gửi
Host: 127.0.0.1:8080
User-Agent: curl/8.11.1
Accept: */*
Content-Type: application/x-www-form-urlencoded
Content-Length: 21

user=test&pass=Lab123
HTTP/1.0 501 Unsupported method ('POST')   ← chữ xanh: server trả
```

Thanh lọc tự đổi thành `tcp.stream eq 0`: mỗi kết nối TCP có một số thứ tự `tcp.stream`. Với HTTPS, dùng **Follow › TLS Stream**: không có khoá thì chỉ thấy dữ liệu mã hoá.

### 6. Statistics: nhìn toàn cảnh

| Menu | Cho biết | Dùng khi |
|---|---|---|
| Statistics › Protocol Hierarchy | Mỗi giao thức chiếm bao nhiêu % gói, byte | Tìm giao thức "lạ" trong bản ghi |
| Statistics › Conversations | Cặp máy (tab IPv4) hoặc cặp IP:cổng (tab TCP/UDP) nói chuyện bao nhiêu | Tìm máy nói nhiều bất thường, kết nối ra ngoài lạ |
| Statistics › Endpoints | Từng máy gửi/nhận bao nhiêu | Tìm máy "ồn" nhất |
| File › Export Objects › HTTP | Rút file đã tải qua HTTP | Lấy mẫu mã độc tải về qua HTTP |
| Tools › Credentials | Liệt kê thông tin đăng nhập chữ rõ tìm được | Kiểm tra nhanh rò rỉ mật khẩu |

### 7. tshark: Wireshark trên dòng lệnh

```bash
tshark -r web.pcap                                   # như Packet List
tshark -r web.pcap -Y 'http.request'                 # -Y: display filter
tshark -r web.pcap -Y 'http.request' -T fields -e ip.src -e http.request.method -e http.request.uri
tshark -r web.pcap -q -z io,phs                      # Protocol Hierarchy
tshark -r web.pcap -q -z conv,tcp                    # Conversations TCP
```

`-T fields -e <trường>` in đúng các trường bạn cần, mỗi gói một dòng, cách nhau bằng Tab. Rất hợp để `sort`, `uniq -c`, `wc -l` (bài c6-b5 dùng nhiều).

Ví dụ rút form đăng nhập:

```text
$ tshark -r web.pcap -Y 'urlencoded-form' -T fields -e urlencoded-form.key -e urlencoded-form.value
user,pass	test,Lab123
```

Đọc file thì **không cần `sudo`**. Chạy tshark bằng root sẽ hiện cảnh báo nguy hiểm: bộ giải mã phức tạp, gói độc hại có thể khai thác lỗi của nó.

### 8. Chữ rõ và TLS

**HTTP Basic Auth** chỉ mã base64, không phải mã hoá:

```text
Authorization: Basic YWRtaW46U2FvTWFpQDEyMw==
$ echo 'YWRtaW46U2FvTWFpQDEyMw==' | base64 -d
admin:SaoMai@123
```

Wireshark tự giải và hiện dòng `Credentials: admin:SaoMai@123` (trường `http.authbasic`).

Với **HTTPS** (TLS), kẻ nghe lén **không** đọc được: đường dẫn URL, header, cookie, mật khẩu, nội dung trang. Nhưng **vẫn thấy**: IP và cổng hai đầu, thời điểm, kích thước gói, chứng chỉ của server, và **tên miền trong SNI** của gói Client Hello (trường `tls.handshake.extensions_server_name`).

| Chữ rõ | Thay bằng | Cổng |
|---|---|---|
| Telnet | SSH | 23 → 22 |
| HTTP | HTTPS | 80 → 443 |
| FTP | SFTP (qua SSH) hoặc FTPS | 21 → 22 / 990 |
| SNMPv1/v2c | SNMPv3 (authPriv) | 161 |
| POP3 / IMAP | POP3S / IMAPS | 110, 143 → 995, 993 |
| DNS | DNS over TLS / HTTPS | 53 → 853 / 443 |

## 🧾 Bảng lệnh tóm tắt

| Lệnh / thao tác | Ở đâu | Tác dụng |
|---|---|---|
| `wireshark <file> &` | Kali | Mở file pcap bằng giao diện đồ hoạ |
| Thanh display filter | Wireshark | Lọc gói khi xem |
| Follow › TCP Stream | Wireshark, chuột phải | Đọc cả cuộc hội thoại |
| Statistics › Protocol Hierarchy / Conversations | Wireshark | Toàn cảnh bản ghi |
| `tshark -r f -Y '<filter>'` | Kali | Lọc trên dòng lệnh |
| `tshark -r f -Y '<filter>' -T fields -e <trường>` | Kali | Rút trường ra chữ |
| `tshark -r f -q -z io,phs` / `-z conv,tcp` | Kali | Thống kê trên dòng lệnh |
| `echo '<chuỗi>' \| base64 -d` | Kali | Giải base64 |

## ⚠️ Lỗi hay gặp

- **Gõ cú pháp BPF vào thanh display filter** (`port 8080`, `host 1.2.3.4`): thanh đỏ. Display filter là `tcp.port == 8080`, `ip.addr == 1.2.3.4`.
- **Lọc `http` mà không thấy gì dù web chạy cổng lạ** (ví dụ 9999): Wireshark nhận HTTP theo cổng quen (80, 8080...). Chuột phải gói › **Decode As...** chọn HTTP cho cổng đó.
- **Chuỗi không có nháy kép**: `http.request.method == POST` có thể báo lỗi hoặc hiểu sai. Viết `"POST"`.
- **Bắt trên `eth0` để xem web ở `127.0.0.1`**: không thấy gì, như bài c6-b2. Chọn `Loopback: lo`.
- **Chạy `sudo wireshark` cho nhanh**: được, nhưng giao diện chạy bằng root rất rủi ro. Ưu tiên bắt bằng tcpdump rồi mở file bằng user thường.
- **Tưởng HTTPS che hết**: SNI, IP, kích thước vẫn lộ; người phân tích vẫn biết bạn vào trang nào, lúc nào.

## ✅ Tự kiểm tra nhanh

1. Viết display filter: chỉ gói SYN mở kết nối tới cổng 8080.
2. Bạn muốn ghi file nhỏ, chỉ chứa DNS. Dùng capture filter hay display filter? Viết bộ lọc.
3. Follow TCP Stream hiện chữ đỏ và chữ xanh. Mỗi màu là ai?
4. `Authorization: Basic dXNlcjoxMjM0` có an toàn không? Giải ra là gì?
5. Kết nối HTTPS tới ngân hàng: kẻ nghe lén trong quán cà phê biết được những gì?

<details><summary>Đáp án</summary>

1. `tcp.flags.syn == 1 && tcp.flags.ack == 0 && tcp.dstport == 8080`.
2. Capture filter, vì muốn gói khác không vào file: `port 53` (BPF).
3. Đỏ là phía client (bên mở kết nối) gửi, xanh là phía server trả về.
4. Không: base64 giải ngược được ngay, ra `user:1234`.
5. IP và tên miền ngân hàng (qua SNI), thời điểm, dung lượng trao đổi. Không biết mật khẩu, số tài khoản hay nội dung trang.

</details>

## 🔗 Tham khảo thêm

- LabEx: *Wireshark for Beginners* (cả khoá); trang luyện *Wireshark Practice*.
- CCNA 200-301: mục 5.1.
- Wireshark: *Help › Manual Pages › wireshark-filter* (danh sách toán tử); trang *Display Filter Reference* trên wireshark.org để tra tên trường.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
