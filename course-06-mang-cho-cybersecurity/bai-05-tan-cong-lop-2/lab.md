# Lab c6-b5 · Pháp y một buổi sáng ở phòng Kinh doanh

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trên **Kali** (máy ảo của bạn), dùng `scapy`, Wireshark và `tshark` · Nộp bài vào `bai-lam/c6-b5/`

> **Tình huống:** Sáng 13/12, phòng Kinh doanh (VLAN 20, `10.10.20.0/24`) của *Sao Mai* báo: "mạng chập chờn, máy mới cắm vào nhận IP lạ". Switch có bật cổng SPAN, nhưng file pcap gốc không được mang ra khỏi công ty. Anh Khoa viết một script `scapy` **dựng lại** đúng những gì xảy ra, ghi ra file `l2.pcap`. Bạn phân tích file đó, chỉ ra kẻ tấn công, kiểu tấn công, và lệnh Cisco nào lẽ ra đã chặn được.

> ⚖️ Script chỉ **ghi file** bằng `wrpcap`, không gửi gói nào lên mạng. Không sửa script để gửi gói, và không bao giờ thử các kiểu tấn công này trên mạng thật.

## Sơ đồ

```text
                    R-HQ (gateway) 10.10.20.1   MAC 00:1e:7a:10:20:01
                               │
   ───────────── SW-KD (VLAN 20, cổng SPAN) ─────────────────────────
     │                  │                     │                   │
  PC-KD15          May-la                DHCP-la              May-moi
  10.10.20.15      10.10.20.66           10.10.20.250         (đang xin IP)
  00:50:56:aa:20:15 00:0c:29:66:66:66    00:0c:29:fa:fa:fa    00:50:56:aa:20:77
```

| Thiết bị | IP | MAC | Ghi chú |
|---|---|---|---|
| R-HQ (gateway, DHCP server thật) | 10.10.20.1 | 00:1e:7a:10:20:01 | DNS thật của công ty: 10.10.30.10 |
| PC-KD15 | 10.10.20.15 | 00:50:56:aa:20:15 | Máy nhân viên |
| May-la | 10.10.20.66 | 00:0c:29:66:66:66 | Laptop không rõ của ai |
| DHCP-la | 10.10.20.250 | 00:0c:29:fa:fa:fa | Không có trong danh sách thiết bị |
| May-moi | (chưa có) | 00:50:56:aa:20:77 | Vừa cắm vào, gửi DHCP Discover |

## Chuẩn bị

```bash
mkdir -p ~/lab-mang/c6-b5 && cd ~/lab-mang/c6-b5
cat > tao-l2.py <<'EOF'
# tao-l2.py: TAO file pcap mo phong tan cong lop 2. KHONG gui goi nao len mang.
from scapy.all import Ether, ARP, IP, UDP, ICMP, BOOTP, DHCP, wrpcap, mac2str

BC = "ff:ff:ff:ff:ff:ff"
GW_IP, GW_MAC = "10.10.20.1", "00:1e:7a:10:20:01"          # gateway VLAN 20
PC_IP, PC_MAC = "10.10.20.15", "00:50:56:aa:20:15"         # may nhan vien
ATK_IP, ATK_MAC = "10.10.20.66", "00:0c:29:66:66:66"       # may la
ROGUE_IP, ROGUE_MAC = "10.10.20.250", "00:0c:29:fa:fa:fa"  # DHCP server la
NEW_MAC, XID = "00:50:56:aa:20:77", 0x5A0A2026             # may moi xin IP
pkts, t = [], [1797127200.0]                               # 13/12/2026 09:00 gio VN

def them(p, cach=0.5):          # them goi, cach goi truoc 'cach' giay
    t[0] += cach
    p.time = t[0]
    pkts.append(p)

# 1) Binh thuong: PC hoi MAC gateway, gateway tra loi, PC ping ra ngoai
them(Ether(src=PC_MAC, dst=BC) / ARP(op=1, hwsrc=PC_MAC, psrc=PC_IP, pdst=GW_IP))
them(Ether(src=GW_MAC, dst=PC_MAC) / ARP(op=2, hwsrc=GW_MAC, psrc=GW_IP, hwdst=PC_MAC, pdst=PC_IP))
them(Ether(src=PC_MAC, dst=GW_MAC) / IP(src=PC_IP, dst="198.51.100.10") / ICMP())
# 2) ARP spoofing: may la noi doi voi ca PC va gateway, moi ben 5 lan
for i in range(5):
    them(Ether(src=ATK_MAC, dst=PC_MAC) / ARP(op=2, hwsrc=ATK_MAC, psrc=GW_IP, hwdst=PC_MAC, pdst=PC_IP), 2)
    them(Ether(src=ATK_MAC, dst=GW_MAC) / ARP(op=2, hwsrc=ATK_MAC, psrc=PC_IP, hwdst=GW_MAC, pdst=GW_IP), 0.01)
# 3) Sau do PC gui goi ra Internet toi... MAC cua may la
them(Ether(src=PC_MAC, dst=ATK_MAC) / IP(src=PC_IP, dst="198.51.100.10") / ICMP())
# 4) MAC flooding: 100 khung, moi khung mot MAC nguon gia
for i in range(100):
    gia = "02:00:00:00:%02x:%02x" % (i // 256, i % 256)
    them(Ether(src=gia, dst=BC) / IP(src=ATK_IP, dst="10.10.20.255") / UDP(sport=40000 + i, dport=9), 0.001)
# 5) DHCP: may moi xin IP, nhan Offer tu HAI server
them(Ether(src=NEW_MAC, dst=BC) / IP(src="0.0.0.0", dst="255.255.255.255") / UDP(sport=68, dport=67)
     / BOOTP(op=1, chaddr=mac2str(NEW_MAC), xid=XID, flags=0x8000)
     / DHCP(options=[("message-type", "discover"), "end"]), 3)
for srv_ip, srv_mac, cap_ip, dns in [(ROGUE_IP, ROGUE_MAC, "10.10.20.151", ROGUE_IP),
                                     (GW_IP, GW_MAC, "10.10.20.101", "10.10.30.10")]:
    them(Ether(src=srv_mac, dst=BC) / IP(src=srv_ip, dst="255.255.255.255") / UDP(sport=67, dport=68)
         / BOOTP(op=2, yiaddr=cap_ip, siaddr=srv_ip, chaddr=mac2str(NEW_MAC), xid=XID, flags=0x8000)
         / DHCP(options=[("message-type", "offer"), ("server_id", srv_ip), ("subnet_mask", "255.255.255.0"),
                         ("router", srv_ip), ("name_server", dns), ("lease_time", 86400), "end"]), 0.05)

wrpcap("l2.pcap", pkts)
print("Da GHI", len(pkts), "goi vao l2.pcap. Khong goi nao duoc gui len mang.")
EOF
```

## Nhiệm vụ

### Nhiệm vụ 1: Đọc mã trước khi chạy, rồi mới chạy

Thói quen của người làm bảo mật: **không chạy script chưa đọc**. Kiểm tra script không có hàm gửi gói, rồi chạy nó và xem thông tin file:

```bash
{ echo "== tim ham gui goi:"; grep -nE 'send|srp?\(' tao-l2.py || echo "khong co"; \
  python3 tao-l2.py; capinfos l2.pcap; } > tao.txt
```

### Nhiệm vụ 2: Toàn cảnh

Lưu vào `phs.txt`: Protocol Hierarchy của `l2.pcap`, và bảng Endpoints Ethernet (`-z endpoints,eth`) bằng `tshark`.

### Nhiệm vụ 3: Ai nói dối về ARP

1. `arp-reply.txt`: mọi ARP reply, mỗi dòng gồm số frame, IP người gửi tự khai, MAC người gửi tự khai, MAC đích của khung.
2. `arp-dem.txt`: đếm số lần mỗi cặp (IP tự khai, MAC tự khai) xuất hiện trong các ARP reply.

<details><summary>💡 Gợi ý 1</summary>Trường cần: <code>frame.number</code>, <code>arp.src.proto_ipv4</code>, <code>arp.src.hw_mac</code>, <code>eth.dst</code>. Lọc reply bằng <code>arp.opcode == 2</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Phần đếm: bỏ <code>frame.number</code> và <code>eth.dst</code>, rồi nối <code>| sort | uniq -c</code> (mục 7 bài học).</details>

### Nhiệm vụ 4: Wireshark cũng thấy

Mở `l2.pcap` trong Wireshark, gõ display filter `arp.duplicate-address-detected`. Mở một gói, kéo tới dòng cảnh báo `duplicate use of ... detected!`. Chụp màn hình, lưu `arp-trung.png`.

### Nhiệm vụ 5: Bão MAC

`mac-dem.txt` gồm: số MAC nguồn khác nhau trong cả file, và 5 MAC nguồn gửi nhiều khung nhất (kèm số khung).

<details><summary>💡 Gợi ý</summary>Lấy trường <code>eth.src</code>. Đếm khác nhau: <code>sort -u | wc -l</code>. Top 5: <code>sort | uniq -c | sort -rn | head -5</code>.</details>

### Nhiệm vụ 6: Hai DHCP server

`dhcp-offer.txt`: mọi DHCP **Offer**, mỗi dòng gồm số frame, MAC nguồn, IP server, IP được mời (your IP), router, DNS.

### Nhiệm vụ 7: Nạn nhân đã trúng chưa

`icmp.txt`: mọi gói ICMP, mỗi dòng gồm số frame, MAC đích của khung, IP đích.

### Nhiệm vụ 8: Bảng phòng thủ

Tạo `phong-thu.md`, một bảng 4 dòng (ARP spoofing, MAC flooding, DHCP giả mạo, VLAN hopping), các cột: **Tấn công · Dấu hiệu thấy trong `l2.pcap` (số frame, MAC, IP cụ thể; VLAN hopping ghi "không có trong file", nêu dấu hiệu cần tìm) · Tính năng Cisco chặn · Lệnh cấu hình trên SW-KD (VLAN 20)**. Lệnh tự viết theo c3-b3, c3-b6, có cả lệnh cho cổng uplink nếu cần.

### Nhiệm vụ 9: Trả lời câu hỏi

Tạo `bai-lam/c6-b5/cau-hoi.md`:

1. Theo `arp-dem.txt`, MAC nào là kẻ tấn công? Nó nói dối **ai**, về **điều gì**? Vì sao nói dối cả hai phía?
2. Theo `icmp.txt`, vì sao gói ICMP thứ hai chứng minh PC-KD15 đã bị đầu độc ARP?
3. 105 MAC nguồn trong `mac-dem.txt` gồm những ai? Nếu cổng của May-la có `switchport port-security maximum 2` và `violation shutdown`, chuyện gì xảy ra, ở khoảng khung thứ mấy của đợt bão MAC?
4. Offer nào tới trước? Nếu May-moi nhận Offer đó thì gateway và DNS của nó là gì, hậu quả cụ thể?
5. Vì sao Dynamic ARP Inspection cần DHCP snooping bật trước? PC đặt IP tĩnh thì DAI xử lý thế nào?
6. Đồng nghiệp đề nghị: "Thử ARP spoofing trên Wi-Fi quán cà phê cho thật." Bạn trả lời thế nào, và đề xuất cách luyện hợp pháp?

## 🏆 Thử thách thêm (không chấm điểm)

1. Sửa script thêm 30 DHCP Discover với `chaddr` giả khác nhau (DHCP starvation), chạy lại, lọc `dhcp.option.dhcp == 1` và đếm `dhcp.hw.mac_addr` khác nhau.
2. Trong Wireshark: **Statistics › Endpoints › Ethernet**, sắp xếp theo cột Packets. MAC nào nổi bật?

## 📤 Nộp bài

Trong `bai-lam/c6-b5/`:

| File | Nội dung |
|---|---|
| `tao-l2.py`, `l2.pcap` | Script (không sửa) và file tạo ra |
| `tao.txt` | Kiểm tra không có hàm gửi, kết quả chạy, `capinfos` |
| `phs.txt` | Protocol Hierarchy và Endpoints Ethernet |
| `arp-reply.txt`, `arp-dem.txt`, `arp-trung.png` | Phân tích ARP |
| `mac-dem.txt` | Phân tích bão MAC |
| `dhcp-offer.txt` | Hai DHCP Offer |
| `icmp.txt` | Gói ICMP của nạn nhân |
| `phong-thu.md` | Bảng phòng thủ |
| `cau-hoi.md` | Trả lời 6 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | `grep` không thấy hàm gửi gói; script in `Da GHI 117 goi`; `capinfos` báo 117 gói | `tao.txt` | 5 |
| 2 | Protocol Hierarchy có `eth`, `arp`, `ip`, `udp`, `dhcp`, `icmp`; có bảng Endpoints Ethernet | `phs.txt` | 5 |
| 3 | `10.10.20.1` có hai MAC: `00:1e:7a:10:20:01` (1 lần) và `00:0c:29:66:66:66` (5 lần); `10.10.20.15` cũng được `00:0c:29:66:66:66` khai 5 lần | `arp-reply.txt`, `arp-dem.txt` | 15 |
| 4 | Ảnh có filter `arp.duplicate-address-detected` và dòng cảnh báo `duplicate use of ... detected` | `arp-trung.png` | 10 |
| 5 | 105 MAC nguồn khác nhau; nhận ra đợt 100 MAC dạng `02:00:00:00:..` mỗi MAC 1 khung; `00:0c:29:66:66:66` nằm trong top | `mac-dem.txt` | 10 |
| 6 | Hai Offer: `10.10.20.250` (MAC `00:0c:29:fa:fa:fa`) mời `10.10.20.151`, router và DNS đều `10.10.20.250`; `10.10.20.1` mời `10.10.20.101`, DNS `10.10.30.10`; Offer lạ tới trước | `dhcp-offer.txt` | 15 |
| 7 | ICMP thứ nhất có MAC đích `00:1e:7a:10:20:01`, thứ hai có MAC đích `00:0c:29:66:66:66` | `icmp.txt` | 5 |
| 8 | Bảng đủ 4 dòng, dấu hiệu khớp file; port-security, DHCP snooping (cổng uplink `trust`), DAI `ip arp inspection vlan 20`, chống VLAN hopping (`mode access`, `nonegotiate`, native VLAN 999); lệnh đúng cú pháp | `phong-thu.md` | 15 |
| 9 | Câu 1–3: kẻ tấn công `00:0c:29:66:66:66` nói với PC "tôi là gateway", với gateway "tôi là PC" để đứng giữa cả hai chiều; ICMP ra ngoài đi tới MAC máy lạ; 105 = 100 MAC giả + 5 máy thật/lạ, port-security cắt cổng ngay ở khoảng khung giả thứ 2–3 | `cau-hoi.md` | 10 |
| 10 | Câu 4–6: Offer lạ tới trước, gateway và DNS thành `10.10.20.250`: mọi lưu lượng và câu hỏi DNS đi qua kẻ tấn công; DAI so ARP với bảng binding của DHCP snooping, máy IP tĩnh cần ARP ACL; từ chối vì là tấn công trái phép, luyện trên pcap, lab ảo riêng hoặc nền tảng hợp pháp | `cau-hoi.md` | 10 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Nếu `sort | uniq -c` còn lạ, ghi lại: đó là "vũ khí" chính của người phân tích log và pcap.
