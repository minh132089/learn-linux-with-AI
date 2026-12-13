# Lab c5-b2 · Gọi máy chủ bằng tên

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** + vài lệnh trên **Kali** · Nộp bài vào `bai-lam/c5-b2/`

> **Tình huống:** *Sao Mai* đưa trang web nội bộ lên máy chủ mới **Web-SaoMai**. Không ai nhớ nổi `10.10.50.10`, nên sếp muốn mọi người gõ `www.saomai.local`. Bạn dựng DNS trên **DNS-SaoMai** (máy chủ này đã cấp DHCP cho chi nhánh ở c5-b1). Thêm việc: sau vụ "không ai có bản sao cấu hình router" tháng trước, phải sao lưu cấu hình R-HQ về máy chủ. Cuối buổi, bạn dùng Kali xem DNS thật ngoài Internet trả lời những gì.

## Sơ đồ

Mạng của lab c5-b1, thêm một máy chủ vào VLAN 50:

```text
 R-HQ G0/1 ══ trunk ══ SW-HQ ─┬─ Fa0/1  PC-KT1  (VLAN 10, DHCP)
                              ├─ Fa0/2  PC-KD1  (VLAN 20, DHCP)
                              ├─ Fa0/3  PC-IT1  (VLAN 30, DHCP)
                              ├─ Fa0/10 Web-SaoMai 10.10.50.10   ← mới
                              └─ Fa0/11 DNS-SaoMai 10.10.50.11
 R-CN1 ── PC-CN1 (DHCP qua relay)
```

| Thiết bị | Cổng switch | IPv4 | Mask | Gateway | DNS |
|---|---|---|---|---|---|
| Web-SaoMai (Server) | SW-HQ Fa0/10 (VLAN 50) | 10.10.50.10 | 255.255.255.0 | 10.10.50.1 | 10.10.50.11 |

## Yêu cầu DNS (trên DNS-SaoMai)

| Tên | Loại | Giá trị |
|---|---|---|
| `web.saomai.local` | A | 10.10.50.10 |
| `dns.saomai.local` | A | 10.10.50.11 |
| `www.saomai.local` | CNAME | `web.saomai.local` |

## Chuẩn bị

Mở `bai-lam/c5-b1/mang.pkt`, **Save As** thành `bai-lam/c5-b2/mang.pkt`. Kiểm tra PC-KD1 và PC-CN1 vẫn có IP từ DHCP.

## Nhiệm vụ

### Nhiệm vụ 1: Máy chủ web

Thêm Web-SaoMai, cắm Fa0/10 của SW-HQ, cho cổng đó vào VLAN 50, đặt IP theo bảng. Mở **Services › HTTP**, sửa `index.html` sao cho trang hiện dòng chữ `Web-SaoMai noi bo` (để sau này phân biệt với web ngoài Internet).

<details><summary>💡 Gợi ý</summary>Trong Services › HTTP có danh sách file, bấm <b>edit</b> ở dòng <code>index.html</code>, sửa nội dung rồi <b>Save</b>.</details>

### Nhiệm vụ 2: Bản ghi DNS

Trên DNS-SaoMai, bật DNS và thêm ba bản ghi theo bảng yêu cầu. Chụp màn hình danh sách bản ghi, lưu `dns-records.png`.

<details><summary>💡 Gợi ý</summary>Với CNAME, ô giá trị điền <b>tên</b> thật (<code>web.saomai.local</code>), không điền IP.</details>

### Nhiệm vụ 3: Dùng tên

1. Trên PC-KD1: `nslookup web.saomai.local`, `nslookup www.saomai.local`, `ping www.saomai.local`.
2. Trên PC-CN1 (chi nhánh): `nslookup www.saomai.local`.
3. Copy cả bốn vào `nslookup.txt`.
4. Trên PC-KD1 mở **Web Browser**, vào `http://www.saomai.local`. Chụp màn hình thấy thanh địa chỉ và dòng `Web-SaoMai noi bo`, lưu `web.png`.

### Nhiệm vụ 4: "Mất mạng" hay mất DNS?

1. Trên DNS-SaoMai, tắt dịch vụ DNS (**Off**).
2. Trên PC-KD1: `ping 10.10.50.10`, `ping web.saomai.local`, `nslookup web.saomai.local`.
3. Bật lại DNS, chạy lại `ping web.saomai.local`.

Copy cả hai lượt vào `dns-tat.txt`, có dòng ghi chú `--- DNS tat ---` và `--- DNS bat lai ---`.

### Nhiệm vụ 5: Sao lưu cấu hình bằng TFTP

Trên R-HQ, sao lưu running-config lên TFTP của DNS-SaoMai (`10.10.50.11`), giữ tên file mặc định. Copy toàn bộ hội thoại của lệnh vào `tftp.txt`. Trên DNS-SaoMai mở **Services › TFTP**, chụp danh sách file thấy file vừa gửi, lưu `tftp.png`.

<details><summary>💡 Gợi ý</summary>Lệnh <code>copy</code> có nguồn là running-config, đích là <code>tftp:</code>. IOS sẽ hỏi địa chỉ máy chủ và tên file.</details>

### Nhiệm vụ 6: DNS thật trên Kali

Kali cần Internet cho phần này.

```bash
{ dig example.com; dig +short example.com AAAA; dig www.github.com; \
  dig MX google.com +short; dig NS example.com +short; dig -x 8.8.8.8 +short; } > kali-dig.txt 2>&1
```

### Nhiệm vụ 7: File hosts (nhớ hoàn tác)

Chạy **từng dòng**, theo đúng thứ tự (dòng `cp` đầu là bản sao lưu, dòng `cp` cuối là hoàn tác):

```bash
sudo cp /etc/hosts /etc/hosts.bak
{ echo "--- truoc ---"; getent hosts saomai.lab; } > kali-hosts.txt
echo "127.0.0.1 saomai.lab" | sudo tee -a /etc/hosts
{ echo "--- sau khi them ---"; getent hosts saomai.lab; ping -c 1 saomai.lab; echo "dig:"; dig +short saomai.lab; } >> kali-hosts.txt 2>&1
sudo cp /etc/hosts.bak /etc/hosts
{ echo "--- da hoan tac ---"; getent hosts saomai.lab; tail -n 3 /etc/hosts; } >> kali-hosts.txt
```

Chép `kali-dig.txt`, `kali-hosts.txt` sang `bai-lam/c5-b2/`.

### Nhiệm vụ 8: Trả lời câu hỏi

Tạo `bai-lam/c5-b2/cau-hoi.md`:

1. Từ `kali-dig.txt`: bản ghi A của `example.com` có TTL bao nhiêu? Máy chủ nào đã trả lời (dòng `SERVER`)?
2. `www.github.com` có loại bản ghi gì, trỏ tới đâu? Tra ngược `8.8.8.8` ra tên gì?
3. Từ `kali-hosts.txt`: vì sao `getent` và `ping` thấy `127.0.0.1` còn `dig` thì không?
4. Nhiệm vụ 4: một người dùng gọi "mất mạng rồi". Bạn làm hai phép thử nào để biết trong 1 phút đó là lỗi DNS hay lỗi mạng?
5. Vì sao file cấu hình vừa gửi lên TFTP phải được bảo vệ? TFTP có điểm yếu gì?
6. Đọc log DNS của công ty, bạn thấy một máy hỏi hàng trăm tên kiểu `a8f3k2...q9.x7.example.net`, mỗi tên khác nhau. Bạn nghi gì?

## 🏆 Thử thách thêm (không chấm điểm)

1. Trên R-HQ: `ip domain-lookup`, `ip name-server 10.10.50.11`, rồi `ping web.saomai.local`. Xong nhớ cân nhắc `no ip domain-lookup` lại.
2. Thêm bản ghi AAAA hoặc NS trên DNS-SaoMai nếu danh sách *Type* có.
3. Trên Kali: `dig +trace example.com` để thấy đường hỏi từ root xuống.

## 📤 Nộp bài

Trong `bai-lam/c5-b2/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer |
| `dns-records.png` | Ba bản ghi trên DNS-SaoMai |
| `nslookup.txt`, `web.png` | Tra tên và mở web bằng tên |
| `dns-tat.txt` | Khi tắt và bật lại DNS |
| `tftp.txt`, `tftp.png` | Sao lưu cấu hình R-HQ |
| `kali-dig.txt`, `kali-hosts.txt` | Output trên Kali |
| `cau-hoi.md` | Trả lời 6 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Trình duyệt PC-KD1 mở `http://www.saomai.local` thấy `Web-SaoMai noi bo` | `web.png` | 15 |
| 2 | Đủ hai bản ghi A đúng IP và CNAME `www.saomai.local` → `web.saomai.local`; DNS On | `dns-records.png` | 15 |
| 3 | `nslookup` `web` và `www` trên PC-KD1 đều ra 10.10.50.10; ping bằng tên thành công; PC-CN1 tra được `www` | `nslookup.txt` | 15 |
| 4 | Khi DNS tắt: ping IP thành công, ping tên và nslookup thất bại; bật lại thì ping tên thành công | `dns-tat.txt` | 10 |
| 5 | Lệnh copy lên TFTP thành công (`[OK - ... bytes]`), file `R-HQ-confg` có trong danh sách TFTP | `tftp.txt`, `tftp.png` | 10 |
| 6 | Output `dig` thật: có ANSWER của example.com kèm TTL, dòng CNAME của `www.github.com`, PTR của 8.8.8.8 | `kali-dig.txt` | 10 |
| 7 | Trước: không có kết quả; sau: `getent` ra 127.0.0.1, `dig` không ra; sau hoàn tác: không còn dòng `saomai.lab` | `kali-hosts.txt` | 10 |
| 8 | Câu 1–2 khớp `kali-dig.txt` (CNAME tới github.com, PTR `dns.google`); câu 3: dig hỏi thẳng máy chủ DNS, bỏ qua file hosts; câu 4: ping IP rồi ping tên (hoặc nslookup); câu 5: file chứa mật khẩu kiểu 7, community, sơ đồ địa chỉ, TFTP không xác thực, không mã hoá; câu 6: DNS tunneling (dữ liệu giấu trong tên miền con) | `cau-hoi.md`, `kali-dig.txt` | 15 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Kiểm tra lại lần nữa file `/etc/hosts` trên Kali đã sạch dòng `saomai.lab`.
