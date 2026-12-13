# Lab c6-kt · Một ngày trực SOC

> 📖 Ôn tập: [bai-hoc.md](bai-hoc.md) · Làm trên **Kali** (máy ảo của bạn), cần `sudo` · Nộp bài vào `bai-lam/c6-kt/`

> **Tình huống:** Chiều 13/12, máy **PC-KT-23** của phòng Kế toán (VLAN 10, `10.10.10.0/24`) của *Sao Mai* có dấu hiệu lạ: chạy chậm, nhận IP `10.10.10.150` thay vì dải quen thuộc. Anh Khoa giao bạn ca trực: (1) điều tra một **bản sao** của máy đó (dựng lại trên Kali), (2) phân tích bản ghi SPAN của VLAN 10 (dựng lại bằng `scapy`), (3) chặn ngay bằng tường lửa mà đồng nghiệp đã viết vội (có lỗi), (4) viết báo cáo. Dịch vụ duy nhất được phép trên bản sao là web nội bộ `127.0.0.1:8080`.

## Luật chơi

- Làm sau khi xong cả 6 bài của Course 6. Thời gian gợi ý: **90–120 phút**.
- Lần đầu **không mở lại bài học**, chỉ dùng `man`, `--help`, `nmap -h`, `tshark -G fields | grep <tên>`.
- Đạt từ **80%** là qua course. Mỗi nhiệm vụ được mở **tối đa một** gợi ý; mở gợi ý thì tự hạ điểm "tự tin" khi báo Antigravity.
- **Không mở `soc-lab.py`** trước khi xong nhiệm vụ 4: coi nó như mã độc chưa rõ, bạn chỉ được nhìn thấy hành vi của nó.
- ⚖️ Mọi thứ chạy trên `127.0.0.1` và file pcap. Script `scapy` chỉ ghi file, không gửi gói.

## Sơ đồ

```text
Bản sao PC-KT-23 (Kali của bạn)                 Bản ghi SPAN VLAN 10 (vlan10.pcap)
lo 127.0.0.1                                    R-HQ 10.10.10.1   00:1e:7a:10:10:01
 ├── 8080/tcp  web nội bộ (được phép)           File server 10.10.10.5
 └── ?????/tcp tiến trình lạ (bạn tìm)          PC-KT-23  MAC 00:50:56:aa:10:23
                                                ???  10.10.10.200  08:00:27:c8:c8:c8
```

## Chuẩn bị

```bash
mkdir -p ~/lab-mang/c6-kt && cd ~/lab-mang/c6-kt
python3 -m http.server 8080 --bind 127.0.0.1 > web.log 2>&1 &
cat > soc-lab.py <<'EOF'
import base64, random, socket, threading, time, urllib.request
PORT = random.randint(20000, 40000)
AUTH = base64.b64encode(b"ketoan:KeToan@2026").decode()
def agent():
    s = socket.socket()
    s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    s.bind(("127.0.0.1", PORT)); s.listen()
    while True:
        c, _ = s.accept(); c.settimeout(3)
        try:
            c.sendall(b"SM-Agent 2.0 ready\n"); c.recv(1024)
        except OSError:
            pass
        c.close()
threading.Thread(target=agent, daemon=True).start()
while True:
    try:
        with socket.create_connection(("127.0.0.1", PORT), timeout=3) as c:
            c.recv(100); c.sendall(b"BEACON host=PC-KT-23 user=ketoan\n")
        rq = urllib.request.Request("http://127.0.0.1:8080/bao-cao-quy4.xlsx",
                                    headers={"Authorization": "Basic " + AUTH})
        urllib.request.urlopen(rq, timeout=3)
    except Exception:
        pass
    time.sleep(5)
EOF
nohup python3 soc-lab.py > /dev/null 2>&1 &
```

## Nhiệm vụ

### Nhiệm vụ 1 · Kiểm kê cổng · [c6-b1]

Lưu `ss.txt` (mọi cổng TCP/UDP đang chờ, dạng số, kèm tiến trình). Với cổng lạ, lưu vào `dieu-tra.txt` lệnh và output: PID, lệnh đầy đủ, thư mục chạy, và câu chào khi kết nối tới nó.

### Nhiệm vụ 2 · Bắt hành vi · [c6-b2]

Bắt trên đúng card, không tra tên, chỉ TCP cổng 8080 và cổng lạ, ghi vào `soc.pcap` trong **ít nhất 30 giây**. Ghi lệnh bắt và dòng thống kê vào `bat.txt`. Sau đó:

- `beacon.txt`: 3 dòng nội dung chữ đầu tiên chứa `BEACON` (đọc `soc.pcap` dạng ASCII).
- `dem.txt`: số gói **SYN mở kết nối** tới cổng lạ, kèm bộ lọc đã dùng.

<details><summary>💡 Gợi ý</summary>Đọc lại bằng <code>tcpdump -r soc.pcap -n -A '...' | grep BEACON | head -3</code>. Bộ lọc SYN: <code>tcp[tcpflags] &amp; (tcp-syn|tcp-ack) == tcp-syn</code> kết hợp với <code>dst port</code>.</details>

### Nhiệm vụ 3 · Nó lấy gì · [c6-b2 + c6-b3]

Bằng `tshark`, rút từ `soc.pcap` vào `http.txt`: thời điểm tương đối, đường dẫn URI và thông tin đăng nhập đã giải mã của **mọi** yêu cầu HTTP. Nhìn cột thời gian: các lần gọi cách nhau bao lâu?

### Nhiệm vụ 4 · Quét xác nhận · [c6-b1 + c6-b4]

`quet.txt`: SYN scan mọi cổng TCP của `127.0.0.1` (lưu bằng `-oN`). `quet-sV.txt`: dò dịch vụ cổng lạ và 8080.

### Nhiệm vụ 5 · Bản ghi SPAN của VLAN 10 · [c6-b5]

Tạo file pcap (đọc script trước khi chạy, như lab c6-b5):

```bash
cat > tao-kt.py <<'EOF'
# tao-kt.py: TAO pcap mo phong VLAN 10 Ke toan. KHONG gui goi nao len mang.
from scapy.all import Ether, ARP, IP, UDP, ICMP, BOOTP, DHCP, wrpcap, mac2str
BC, ZERO, ALL = "ff:ff:ff:ff:ff:ff", "0.0.0.0", "255.255.255.255"
GW, GW_MAC = "10.10.10.1", "00:1e:7a:10:10:01"      # gateway, DHCP server that
FS, FS_MAC = "10.10.10.5", "00:50:56:aa:10:05"      # may chu file
KT_MAC = "00:50:56:aa:10:23"                        # PC-KT-23 vua khoi dong
RG, RG_MAC = "10.10.10.200", "08:00:27:c8:c8:c8"    # ???
pkts, t = [], [1797145200.0]                        # 13/12/2026 14:00 gio VN
def them(p, cach=0.5):
    t[0] += cach; p.time = t[0]; pkts.append(p)
def dhcp(src, sip, sport, op, xid, chaddr, yi, opts):
    dport = 67 if sport == 68 else 68
    return (Ether(src=src, dst=BC) / IP(src=sip, dst=ALL) / UDP(sport=sport, dport=dport)
            / BOOTP(op=op, xid=xid, chaddr=mac2str(chaddr), yiaddr=yi, flags=0x8000) / DHCP(options=opts + ["end"]))
them(Ether(src=FS_MAC, dst=BC) / ARP(op=1, hwsrc=FS_MAC, psrc=FS, pdst=GW))
them(Ether(src=GW_MAC, dst=FS_MAC) / ARP(op=2, hwsrc=GW_MAC, psrc=GW, hwdst=FS_MAC, pdst=FS))
for i in range(40):
    gia = "02:de:ad:00:00:%02x" % i
    them(dhcp(gia, ZERO, 68, 1, 0x1000 + i, gia, ZERO, [("message-type", "discover")]), 0.02)
ro = [("server_id", RG), ("subnet_mask", "255.255.255.0"), ("router", RG), ("name_server", RG), ("lease_time", 3600)]
them(dhcp(KT_MAC, ZERO, 68, 1, 0x2026, KT_MAC, ZERO, [("message-type", "discover")]), 5)
them(dhcp(RG_MAC, RG, 67, 2, 0x2026, KT_MAC, "10.10.10.150", [("message-type", "offer")] + ro), 0.01)
them(dhcp(KT_MAC, ZERO, 68, 1, 0x2026, KT_MAC, ZERO,
          [("message-type", "request"), ("requested_addr", "10.10.10.150"), ("server_id", RG)]), 0.2)
them(dhcp(RG_MAC, RG, 67, 2, 0x2026, KT_MAC, "10.10.10.150", [("message-type", "ack")] + ro), 0.01)
for i in range(3):
    them(Ether(src=RG_MAC, dst=BC) / ARP(op=2, hwsrc=RG_MAC, psrc=GW, hwdst=BC, pdst=GW), 1)
them(Ether(src=KT_MAC, dst=BC) / ARP(op=1, hwsrc=KT_MAC, psrc="10.10.10.150", pdst=RG))
them(Ether(src=RG_MAC, dst=KT_MAC) / ARP(op=2, hwsrc=RG_MAC, psrc=RG, hwdst=KT_MAC, pdst="10.10.10.150"))
them(Ether(src=KT_MAC, dst=RG_MAC) / IP(src="10.10.10.150", dst="198.51.100.10") / ICMP())
wrpcap("vlan10.pcap", pkts)
print("Da GHI", len(pkts), "goi vao vlan10.pcap. Khong goi nao duoc gui len mang.")
EOF
python3 tao-kt.py
```

Lưu vào `vlan10.txt` các lệnh `tshark` và kết quả trả lời được: file có bao nhiêu gói; bao nhiêu DHCP Discover và bao nhiêu MAC client khác nhau trong đó; ai gửi Offer và ACK, mời IP nào, router và DNS là gì; `10.10.10.1` được những MAC nào khai trong ARP; gói ICMP của PC-KT-23 đi tới MAC nào.

### Nhiệm vụ 6 · Sửa tường lửa của đồng nghiệp · [c6-b6]

Yêu cầu: máy vẫn duyệt web và hỏi DNS ra ngoài được; web `127.0.0.1:8080` vẫn dùng được; **chặn (`drop`) cổng lạ** trên `lo`; cho SSH (22) và ping. Đồng nghiệp viết vội ruleset dưới đây, nó có **đúng 3 lỗi** (`<CONG_LA>` chỉ là chỗ điền số cổng, không tính là lỗi):

```text
table inet soc {
    chain input {
        type filter hook input priority 0; policy drop;
        iif "lo" drop
        iif "lo" tcp dport <CONG_LA> drop
        tcp dport 2222 accept
        icmp type echo-request accept
    }
}
```

1. `loi-ruleset.md`: liệt kê 3 lỗi, mỗi lỗi gây ra triệu chứng gì, sửa thế nào.
2. Sao lưu ruleset hiện tại vào `~/nft-backup.nft`. Viết bản đã sửa vào `soc.nft`, kiểm tra cú pháp, nạp. Lưu `sudo nft list ruleset` vào `ruleset.txt`.

### Nhiệm vụ 7 · Chứng minh đã chặn · [c6-b4 + c6-b6]

Lưu vào `chan.txt`: mã HTTP của web 8080; `nc -v -w 3` tới cổng lạ; SYN scan cổng lạ và 8080; `curl -sI -m 5 https://example.com | head -1`; và 15 giây `tcpdump -i lo -n 'tcp port <cổng lạ>'` cho thấy beacon gửi SYN mà không ai trả lời.

### Nhiệm vụ 8 · Xử lý và hoàn tác · [c6-b1 + c6-b6]

Tắt tiến trình lạ, tắt web 8080, xoá `table inet soc`, so ruleset với bản sao lưu. Lưu vào `hoan-tac.txt`: `ss` không còn cổng lạ và kết quả `diff` (có dòng `GIONG BAN SAO LUU` như lab c6-b6).

### Nhiệm vụ 9 · Báo cáo ca trực · [c6-b3 + c6-b5]

`bao-cao-soc.md` gồm: **Tóm tắt** (3 câu), **Dòng thời gian** (sự kiện chính trong `vlan10.pcap` và trên bản sao), **Bằng chứng** (IP, MAC, cổng, PID, tên file), **Đánh giá** (thông tin gì đã lộ, kẻ tấn công đứng ở đâu), **Đã làm**, **Đề xuất**: ít nhất 4 việc, trong đó có lệnh Cisco cụ thể cho switch VLAN 10 (c3-b6) và việc phải làm với tài khoản `ketoan`.

## 📤 Nộp bài

Trong `bai-lam/c6-kt/`:

| File | Nội dung |
|---|---|
| `ss.txt`, `dieu-tra.txt` | Kiểm kê và điều tra cổng lạ |
| `bat.txt`, `beacon.txt`, `dem.txt`, `http.txt`, `quet.txt`, `quet-sV.txt` | Bắt và phân tích `soc.pcap`; kết quả nmap |
| `vlan10.txt` | Phân tích `vlan10.pcap` |
| `loi-ruleset.md`, `soc.nft`, `ruleset.txt` | Sửa và nạp tường lửa |
| `chan.txt`, `hoan-tac.txt` | Chứng minh chặn và hoàn tác |
| `bao-cao-soc.md` | Báo cáo ca trực |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | [c6-b1] `ss` có `127.0.0.1:8080` và một cổng TCP 20000–40000 lạ; điều tra đúng PID, lệnh `python3 soc-lab.py`, thư mục `.../lab-mang/c6-kt`, câu chào `SM-Agent 2.0 ready` | `ss.txt`, `dieu-tra.txt` | 10 |
| 2 | [c6-b2] Lệnh bắt dùng `-i lo`, `-n`, `-w soc.pcap`, bộ lọc hai cổng; `beacon.txt` có dòng `BEACON host=PC-KT-23 user=ketoan`; `dem.txt` có bộ lọc SYN đúng và số lớn hơn 0 | `bat.txt`, `beacon.txt`, `dem.txt` | 8 |
| 3 | [c6-b2 + c6-b3] Mọi yêu cầu tới `/bao-cao-quy4.xlsx` kèm `ketoan:KeToan@2026`; nhận ra chu kỳ khoảng 5 giây (beacon) | `http.txt` | 10 |
| 4 | [c6-b1 + c6-b4] SYN scan thấy đúng hai cổng `open` khớp `ss.txt`; `-sV` thấy 8080 là SimpleHTTPServer, cổng lạ là dịch vụ không rõ có chuỗi `SM-Agent` trong dấu vân tay | `quet.txt`, `quet-sV.txt` | 8 |
| 5 | [c6-b5] 52 gói; 41 Discover với 41 MAC client (40 MAC giả `02:de:ad:...` = DHCP starvation); Offer và ACK từ `10.10.10.200` (`08:00:27:c8:c8:c8`) mời `10.10.10.150`, router và DNS đều `10.10.10.200` | `vlan10.txt` | 12 |
| 6 | [c6-b5] `10.10.10.1` được khai bởi `00:1e:7a:10:10:01` và `08:00:27:c8:c8:c8` (3 gratuitous ARP); ICMP của PC-KT-23 đi tới MAC `08:00:27:c8:c8:c8` | `vlan10.txt` | 8 |
| 7 | [c6-b6] Đúng 3 lỗi: thiếu `ct state established,related accept` (mất web/DNS ra ngoài); `iif "lo" drop` chặn cả loopback, phải là `accept` và đặt **sau** luật chặn cổng lạ (web 8080 hỏng); `2222` phải là `22` (SSH không vào được) | `loi-ruleset.md` | 12 |
| 8 | [c6-b6] Ruleset đã nạp: trạng thái đứng đầu, chặn cổng lạ trên `lo` trước `iif "lo" accept`, có 22 và ICMP, `policy drop` | `soc.nft`, `ruleset.txt` | 8 |
| 9 | [c6-b4 + c6-b6] 8080 trả `200`; `nc` tới cổng lạ hết giờ; nmap cổng lạ `filtered`, 8080 `open`; HTTPS vẫn chạy; tcpdump thấy `[S]` lặp lại không có `[S.]` | `chan.txt` | 10 |
| 10 | [c6-b1 + c6-b6] `ss` không còn cổng lạ; có `GIONG BAN SAO LUU` | `hoan-tac.txt` | 6 |
| 11 | [c6-b3 + c6-b5] Báo cáo đủ 6 mục, bằng chứng khớp file; đề xuất có đổi mật khẩu `ketoan`, chuyển web nội bộ sang HTTPS, `ip dhcp snooping` + `ip dhcp snooping vlan 10` + `trust` cổng uplink + `limit rate`, `ip arp inspection vlan 10`, port-security | `bao-cao-soc.md` | 8 |
| | **Tổng** | | **100** |

## Sau khi xong

Antigravity ghi điểm vào dòng `c6-kt`. Dưới **80%**: xem các tiêu chí chưa đạt, ôn lại đúng bài có nhãn (ví dụ `[c6-b5]`), rồi làm lại bài kiểm tra. Đạt từ 80%: chạy `/danh-gia-course 6` trong Claude Code để AI đánh giá cả course và gợi ý cách học Course 7.
