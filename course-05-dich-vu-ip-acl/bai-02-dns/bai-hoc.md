# Bài 2 · DNS và các dịch vụ trong mạng

> **Course 5: Dịch vụ IP & ACL** · Mã bài: `c5-b2` · ⏱ ~2 giờ · Độ khó: ★★☆☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Giải thích DNS phân giải tên thành IP thế nào: resolver, máy chủ đệ quy, máy chủ có thẩm quyền, bộ nhớ đệm, TTL.
- Phân biệt các bản ghi **A, AAAA, CNAME, MX, NS, PTR**.
- Dựng DNS nội bộ trong Packet Tracer, tra bằng `nslookup` trên PC; tra DNS thật bằng `dig` trên Kali.
- Dùng `/etc/hosts` để ghi đè phân giải tên trên Linux, và biết vì sao kẻ xấu thích file này.
- Sao lưu cấu hình router lên máy chủ **TFTP**; phân biệt TFTP với FTP.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Gần như mọi kết nối bắt đầu bằng một câu hỏi DNS, nên DNS vừa là **nhật ký quý** cho người phòng thủ (máy nào hỏi tên miền độc hại nào, lúc nào), vừa là **đường tấn công**: DNS truyền dạng chữ thường (UDP 53, không mã hoá), ai đứng giữa đều đọc và **giả mạo** được câu trả lời (DNS spoofing), đưa nạn nhân tới trang đăng nhập giả. Mã độc còn giấu dữ liệu trong chính câu hỏi DNS (**DNS tunneling**) vì cổng 53 hiếm khi bị chặn. Biết bản ghi nào trả lời gì là kỹ năng nền của trinh sát (OSINT) và điều tra sự cố.

- CCNA mục 4.3 (vai trò của DNS) và 4.9 (chức năng của TFTP/FTP).

## 📘 Lý thuyết

### 1. DNS là danh bạ của mạng

Người nhớ tên (`web.saomai.local`), máy cần IP (`10.10.50.10`). **DNS** (Domain Name System) là hệ thống phân cấp:

```text
                         . (root)
               ┌──────────┼──────────┐
             com         org        local (nội bộ, không có trên Internet)
              │                       │
          example                  saomai
              │                       │
             www                 web, www, dns
```

Khi PC hỏi `www.example.com`:

1. PC (resolver) hỏi **máy chủ DNS của mình** (lấy từ DHCP ở c5-b1).
2. Máy chủ đó, nếu chưa nhớ sẵn, đi hỏi **đệ quy**: root → máy chủ của `.com` → máy chủ **có thẩm quyền** (authoritative) của `example.com`.
3. Câu trả lời được **nhớ đệm** (cache) trong thời gian **TTL** ghi kèm bản ghi.

DNS dùng **UDP 53** cho câu hỏi thường, **TCP 53** khi câu trả lời lớn hoặc khi đồng bộ cả vùng giữa hai máy chủ (zone transfer).

### 2. Các loại bản ghi

| Bản ghi | Nghĩa | Ví dụ |
|---|---|---|
| **A** | Tên → IPv4 | `web.saomai.local → 10.10.50.10` |
| **AAAA** | Tên → IPv6 | `web.saomai.local → 2001:db8:acad:50::10` |
| **CNAME** | Tên bí danh → tên thật | `www.saomai.local → web.saomai.local` |
| **MX** | Máy chủ nhận thư của tên miền | `saomai.local → mail.saomai.local` (ưu tiên 10) |
| **NS** | Máy chủ có thẩm quyền của tên miền | `saomai.local → dns.saomai.local` |
| **PTR** | IP → tên (tra ngược) | `10.50.10.10.in-addr.arpa → web.saomai.local` |
| **SOA** | Thông tin quản lý vùng (máy chủ chính, số phiên bản) | |

CNAME tiện khi đổi máy chủ: chỉ sửa **một** bản ghi A, mọi bí danh đi theo.

### 3. DNS trong Packet Tracer

**Server › Services › DNS**: bật **On**, nhập *Name*, chọn *Type*, nhập *Address* (với A) hoặc tên thật (với CNAME), bấm **Add**. Danh sách *Type* có A Record, AAAA Record, CNAME, NS Record, SOA (tuỳ phiên bản có thể thêm loại khác).

Trên PC (DNS server đã nhận qua DHCP):

```text
C:\>nslookup web.saomai.local

Server: [10.10.50.11]
Address: 10.10.50.11

Non-authoritative answer:
Name:   web.saomai.local
Address: 10.10.50.10
```

Hỏi `www.saomai.local` (CNAME) cũng ra `10.10.50.10`; cách Packet Tracer hiện tên bí danh có thể hơi khác máy thật.

Rồi mở **Web Browser** gõ `http://www.saomai.local`. Ping bằng tên: `ping web.saomai.local`.

Router cũng hỏi DNS được (để `ping` và `traceroute` bằng tên):

```text
R-HQ(config)# ip domain-lookup
R-HQ(config)# ip name-server 10.10.50.11
```

Nhớ c1-b3: ta đã `no ip domain-lookup` để gõ sai lệnh không bị treo. Bật lại thì đổi lấy cái treo đó.

### 4. dig và nslookup trên Kali

`dig` là công cụ chuẩn của người làm mạng và bảo mật trên Linux:

```bash
dig example.com                 # đầy đủ: QUESTION, ANSWER (có TTL), SERVER đã trả lời
dig +short example.com          # chỉ lấy IP
dig example.com AAAA +short     # bản ghi IPv6
dig www.github.com              # thấy dòng CNAME rồi tới A
dig MX google.com +short        # máy chủ thư
dig NS example.com +short       # máy chủ có thẩm quyền
dig -x 8.8.8.8 +short           # tra ngược (PTR): dns.google.
dig @1.1.1.1 example.com        # hỏi một máy chủ DNS cụ thể
nslookup example.com            # công cụ cũ, có cả trên Windows
```

Đọc phần `ANSWER SECTION`:

```text
;; ANSWER SECTION:
www.github.com.         3600    IN      CNAME   github.com.
github.com.             60      IN      A       140.82.112.4
```

Cột thứ hai là **TTL** (giây). IP trả về có thể khác trên máy bạn: đó là bình thường với các trang lớn.

### 5. `/etc/hosts`: hỏi trước cả DNS

Linux (và Windows: `C:\Windows\System32\drivers\etc\hosts`) đọc file hosts **trước** khi hỏi DNS:

```bash
getent hosts saomai.lab                          # chưa có gì
echo "127.0.0.1 saomai.lab" | sudo tee -a /etc/hosts
getent hosts saomai.lab                          # 127.0.0.1  saomai.lab
```

Dùng đúng: thử trang web trước khi có DNS thật. Dùng xấu: mã độc sửa file hosts để chuyển tên ngân hàng về IP giả, hoặc chặn trang cập nhật diệt virus. Khi điều tra một máy, **luôn xem file hosts**. (`dig` hỏi thẳng máy chủ DNS nên **không** đọc file hosts; `getent`, `ping` thì có.)

### 6. Rủi ro của DNS và cách giảm

| Rủi ro | Ý chính | Giảm thiểu |
|---|---|---|
| Đọc trộm | Câu hỏi DNS là chữ thường, lộ trang bạn vào | DNS over HTTPS/TLS (DoH, DoT) |
| DNS spoofing / cache poisoning | Trả lời giả nhanh hơn trả lời thật | DNSSEC (chữ ký số), chặn DHCP giả (c5-b1) |
| DNS tunneling | Dữ liệu giấu trong tên miền con dài, lạ: `aGVsbG8.x9z.evil.example` | Giám sát log DNS: tên quá dài, quá nhiều câu hỏi tới một miền lạ |
| Zone transfer mở | Ai cũng tải được toàn bộ bản ghi nội bộ | Chỉ cho máy chủ phụ được phép |

### 7. TFTP và FTP

| | TFTP | FTP |
|---|---|---|
| Giao thức | UDP 69 | TCP 21 (điều khiển) + 20 hoặc cổng động (dữ liệu) |
| Đăng nhập | Không có | Có user/mật khẩu (nhưng gửi dạng chữ thường) |
| Dùng cho | Sao lưu/nạp cấu hình, IOS cho thiết bị mạng | Chuyển file nói chung |

Sao lưu cấu hình router lên máy chủ TFTP (Server-PT bật TFTP sẵn):

```text
R-HQ# copy running-config tftp:
Address or name of remote host []? 10.10.50.11
Destination filename [R-HQ-confg]?
Writing running-config...!!
[OK - 1683 bytes]
```

TFTP không xác thực, không mã hoá: file cấu hình (có mật khẩu kiểu 7, community SNMP...) đi trên mạng như bưu thiếp. Chỉ dùng trong mạng quản trị, hoặc dùng SCP/SFTP.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Ở đâu | Tác dụng |
|---|---|---|
| `nslookup <tên>` | PC (PT), Windows, Kali | Hỏi DNS |
| `dig <tên> [loại] [+short]` | Kali | Hỏi DNS, xem TTL, loại bản ghi |
| `dig -x <ip>` | Kali | Tra ngược PTR |
| `getent hosts <tên>` | Kali | Phân giải theo thứ tự hệ thống (có file hosts) |
| `ip name-server <ip>` + `ip domain-lookup` | router config | Router dùng DNS |
| `copy running-config tftp:` | router `#` | Sao lưu cấu hình lên TFTP |
| Services › DNS / TFTP | Server-PT | Bật dịch vụ, thêm bản ghi, xem file |

## ⚠️ Lỗi hay gặp

- **PC không có DNS server**: ping bằng IP được, bằng tên thì không. Xem `ipconfig /all`.
- **CNAME trỏ tới IP** thay vì trỏ tới tên: sai, CNAME luôn trỏ tới một **tên** đã có bản ghi A.
- **Gõ thiếu hoặc thừa chữ** trong tên bản ghi (`web.saomai.loca`): DNS trả "không tồn tại" đúng như yêu cầu.
- **Kết luận "mạng hỏng" khi chỉ DNS hỏng**: luôn thử ping bằng IP trước, rồi bằng tên.
- **Quên hoàn tác file hosts trên Kali**: tên đó sẽ trỏ sai mãi. Luôn gỡ dòng đã thêm sau khi thử.

## ✅ Tự kiểm tra nhanh

1. Bản ghi nào trả lời "máy chủ thư của tên miền là ai"? Bản ghi nào cho tra ngược IP → tên?
2. Vì sao CNAME tiện khi chuyển web sang máy chủ mới?
3. Mở web bằng tên không được, bằng IP thì được. Lỗi nằm ở đâu?
4. DNS dùng giao thức tầng 4 và cổng nào?
5. TFTP khác FTP ở hai điểm nào liên quan bảo mật?

<details><summary>Đáp án</summary>

1. MX; PTR.
2. Chỉ sửa một bản ghi A của tên thật, mọi bí danh CNAME tự theo.
3. Phân giải tên: DNS server sai/không chạy, thiếu bản ghi, hoặc PC chưa có DNS server.
4. UDP 53 (TCP 53 cho trả lời lớn và zone transfer).
5. TFTP không đăng nhập và chạy UDP 69; FTP có đăng nhập nhưng mật khẩu gửi dạng chữ thường. Cả hai đều không mã hoá.

</details>

## 🔗 Tham khảo thêm

- LabEx: *Network+ › Configure Local Hostname Resolution*; *Query DNS with dig and nslookup*; *Configure an Authoritative DNS Server*.
- CCNA 200-301: mục 4.3, 4.9.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
