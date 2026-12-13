# Bài 6 · Tường lửa trên Kali và so sánh với ACL

> **Course 6: Mạng cho cybersecurity trên Kali** · Mã bài: `c6-b6` · ⏱ ~2 giờ · Độ khó: ★★★★☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Phân biệt tường lửa **stateless** (không trạng thái) và **stateful** (có trạng thái), giải thích vì sao luật `ct state established,related accept` quan trọng.
- Đọc và viết ruleset **nftables**: table, chain, hook, policy, rule; nạp từ file, xem, sửa, xoá.
- Chọn giữa `drop` và `reject`, và đoán trước nmap, curl sẽ thấy gì với mỗi kiểu.
- Đọc được luật `iptables` cũ và đổi sang nftables bằng `iptables-translate`.
- So sánh nftables với **ACL Cisco** (c5-b4, c5-b5) và **security group / network ACL** trên AWS.
- Sửa tường lửa an toàn: sao lưu trước, hoàn tác sau.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Tường lửa là lớp chặn cuối cùng giữa dịch vụ và kẻ tấn công. Bài c6-b1 bạn tắt dịch vụ không cần; nhưng có dịch vụ phải chạy mà chỉ được phép cho vài người dùng: đó là việc của tường lửa. Trên máy chủ Linux, tường lửa của hệ điều hành là `nftables` (thay cho `iptables`). Cùng một tư duy "luật từ trên xuống, khớp là dừng, cuối cùng là chặn hết" có ở ACL Cisco, ở security group của cloud và ở tường lửa doanh nghiệp: học một chỗ, dùng mọi chỗ.

- CCNA mục 5.6: cấu hình và kiểm tra ACL. Bài này đặt ACL cạnh tường lửa host và cloud để thấy chỗ giống, chỗ khác.

## 📘 Lý thuyết

### 1. Stateless và stateful

Kali mở trang web: gói **đi ra** tới cổng 443 của server, gói **trả về** đến từ cổng 443 tới một cổng tạm (c6-b1) của Kali.

- **Stateless**: mỗi gói được xét riêng. Muốn cho gói trả về vào, bạn phải mở cả dải cổng tạm 1024–65535 cho chiều vào: rộng và nguy hiểm. ACL Cisco là stateless (từ khoá `established` ở c5-b5 chỉ kiểm cờ ACK, không nhớ kết nối).
- **Stateful**: tường lửa **nhớ** các kết nối (bảng *conntrack*). Gói trả về của kết nối do chính máy mở ra được nhận ra là `established` và cho qua; gói "từ trên trời rơi xuống" thì bị chặn.

| Trạng thái `ct state` | Nghĩa |
|---|---|
| `new` | Gói mở một kết nối mới (ví dụ SYN) |
| `established` | Thuộc kết nối đã thấy hai chiều |
| `related` | Liên quan một kết nối có sẵn (ví dụ ICMP báo lỗi cho kết nối đó) |
| `invalid` | Không khớp kết nối nào, sai trạng thái: nên bỏ |

### 2. Netfilter, iptables và nftables

Trong nhân Linux, **netfilter** là bộ móc (hook) để xét gói. `iptables` là công cụ cũ để viết luật; `nftables` (lệnh `nft`) là công cụ mới, gọn hơn, xử lý được IPv4 và IPv6 trong một bảng. Kali (như Debian) đã dùng nftables bên dưới; lệnh `iptables` trên Kali thực chất là `iptables-nft`, ghi luật vào nftables.

### 3. Cấu trúc nftables

```text
table inet saomai {                       ← TABLE: họ địa chỉ + tên tự đặt
    chain input {                         ← CHAIN: một chuỗi luật
        type filter hook input priority 0; policy drop;
        ct state established,related accept      ← RULE: điều kiện + quyết định
        iif "lo" accept
        tcp dport 22 accept
    }
}
```

| Thành phần | Ý nghĩa |
|---|---|
| Họ (family) | `ip` (IPv4), `ip6`, `inet` (cả hai), `arp`, `bridge` |
| `hook` | Gắn chain vào đâu: `input` (gói tới chính máy), `output` (gói máy gửi đi), `forward` (gói đi xuyên qua, khi máy làm router) |
| `priority` | Thứ tự giữa các chain cùng hook, số nhỏ chạy trước; `0` là mức `filter` |
| `policy` | Quyết định mặc định khi **không luật nào khớp**: `accept` hoặc `drop` |
| Điều kiện | `iif "lo"`, `ip saddr 10.10.30.0/24`, `tcp dport 22`, `udp dport 53`, `icmp type echo-request`, `ct state ...` |
| Quyết định | `accept`, `drop`, `reject`, thêm `counter` để đếm gói khớp, `log` để ghi log |

Luật xét **từ trên xuống**, gặp `accept`/`drop`/`reject` là dừng. Không khớp gì thì theo `policy`. Giống ACL Cisco: cuối ACL có "deny any" ngầm, còn ở đây là `policy drop`.

### 4. Lệnh `nft` hay dùng

```bash
sudo nft list ruleset                                   # xem tất cả
sudo nft -c -f saomai.nft                               # kiểm tra cú pháp file, chưa nạp
sudo nft -f saomai.nft                                  # nạp cả file một lần (an toàn hơn gõ từng dòng)
sudo nft -a list chain inet saomai input                # xem chain kèm số "handle" của từng luật
sudo nft add rule inet saomai input tcp dport 8081 accept       # thêm vào CUỐI chain
sudo nft insert rule inet saomai input ct state established,related accept   # thêm vào ĐẦU chain
sudo nft replace rule inet saomai input handle 5 iif lo tcp dport 8080 reject with tcp reset
sudo nft delete rule inet saomai input handle 5         # xoá một luật theo handle
sudo nft delete table inet saomai                       # xoá cả table của bạn
```

Gõ trực tiếp trên shell, phần có `{ }` hoặc `;` phải đặt trong nháy đơn:

```bash
sudo nft 'add chain inet saomai input { type filter hook input priority 0; policy drop; }'
```

Cẩn thận: tạo chain có `policy drop` trước khi thêm luật cho phép là **tự khoá mình** ngay lập tức (nếu đang SSH vào máy thì mất kết nối). Vì vậy nên viết cả ruleset vào **file** rồi nạp một lần bằng `nft -f`.

### 5. `drop` hay `reject`

| | `drop` | `reject` (`with tcp reset`) |
|---|---|---|
| Gửi lại gì | Không gì cả | RST (TCP) hoặc ICMP unreachable |
| curl thấy | Chờ tới hết giờ: `Connection timed out` | Ngay lập tức: `Couldn't connect to server` |
| nmap thấy (c6-b4) | `filtered` | `closed` |
| Dùng khi | Chặn từ Internet: không cho kẻ quét biết gì, quét chậm đi | Trong nội bộ: người dùng biết ngay bị chặn, đỡ mất thời gian chờ |

### 6. Ruleset mẫu cho một máy chủ nhỏ

```text
table inet saomai {
    chain input {
        type filter hook input priority 0; policy drop;
        ct state established,related accept
        ct state invalid drop
        iif "lo" accept
        tcp dport 22 ip saddr 10.10.30.0/24 accept
        tcp dport 443 accept
        icmp type echo-request accept
        icmpv6 type { echo-request, nd-neighbor-solicit, nd-neighbor-advert, nd-router-advert } accept
    }
}
```

Đọc: trả về của kết nối có sẵn thì cho qua; gói sai trạng thái bỏ; mọi thứ trên loopback cho qua; SSH chỉ từ phòng IT; web 443 cho mọi người; cho ping; ICMPv6 cần thiết để IPv6 chạy; còn lại **drop**. Bỏ dòng `ct state established,related accept` thì máy này không duyệt web, không hỏi DNS được nữa: câu trả lời từ ngoài vào không khớp luật nào.

### 7. Đọc luật iptables cũ

```text
$ sudo iptables -L INPUT -n -v --line-numbers
Chain INPUT (policy DROP 12 packets, 720 bytes)
num   pkts bytes target  prot opt in   out  source          destination
1      340  28K  ACCEPT  all  --  *    *    0.0.0.0/0       0.0.0.0/0     ctstate RELATED,ESTABLISHED
2       10   600 ACCEPT  all  --  lo   *    0.0.0.0/0       0.0.0.0/0
3        3   180 ACCEPT  tcp  --  *    *    10.10.30.0/24   0.0.0.0/0     tcp dpt:22
```

Đổi sang nftables mà không phải chạy gì thật:

```text
$ iptables-translate -A INPUT -p tcp -s 10.10.30.0/24 --dport 22 -j ACCEPT
nft 'add rule ip filter INPUT ip saddr 10.10.30.0/24 tcp dport 22 counter accept'
```

### 8. So sánh bốn loại "tường lửa" bạn đã gặp

| | nftables (host Linux) | ACL Cisco (c5-b4, c5-b5) | AWS Security Group | AWS Network ACL |
|---|---|---|---|---|
| Có trạng thái | **Có** (khi dùng `ct state`) | **Không** | **Có**: chiều về tự cho qua | **Không**: phải mở cả chiều về |
| Gắn vào đâu | Một máy (hook input/output/forward) | Một cổng router, chiều `in` hoặc `out` | Card mạng của máy ảo (instance) | Cả subnet |
| Thứ tự luật | Từ trên xuống, khớp là dừng | Từ trên xuống, khớp là dừng | Không có thứ tự, xét **tất cả** | Theo số luật, nhỏ trước |
| Có luật chặn | Có (`drop`, `reject`) | Có (`deny`) | **Chỉ có luật cho phép** | Có (`DENY`) |
| Mặc định | Theo `policy` | `deny` ngầm ở cuối | Chặn hết chiều vào, cho hết chiều ra | NACL mặc định cho hết; NACL tự tạo chặn hết |

Một thiết kế tốt dùng **nhiều lớp**: NACL hoặc ACL ở biên subnet, security group hoặc nftables ở từng máy (phòng thủ theo chiều sâu, *defense in depth*).

### 9. Sửa tường lửa an toàn

1. Chụp **snapshot** máy ảo.
2. Sao lưu: `sudo nft list ruleset > ~/nft-backup.nft`.
3. Viết luật vào **table riêng** (ví dụ `inet saomai`), nạp bằng file.
4. Kiểm tra từ "phía người dùng" (curl, nmap) chứ không chỉ nhìn ruleset.
5. Hoàn tác: `sudo nft delete table inet saomai`. Lỡ làm rối cả máy: `sudo nft flush ruleset`, và nếu bản sao lưu không rỗng thì `sudo nft -f ~/nft-backup.nft`.

Luật nạp bằng lệnh `nft` **mất khi khởi động lại** (trừ khi ghi vào `/etc/nftables.conf` và bật dịch vụ `nftables`). Ở lab đó là điều tốt: khởi động lại là sạch.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Ở đâu | Tác dụng |
|---|---|---|
| `sudo nft list ruleset > ~/nft-backup.nft` | Kali | Sao lưu ruleset |
| `sudo nft -c -f file.nft` / `sudo nft -f file.nft` | Kali | Kiểm tra / nạp ruleset từ file |
| `sudo nft -a list chain inet saomai input` | Kali | Xem luật kèm handle và bộ đếm |
| `sudo nft add` / `insert` / `replace` / `delete rule ...` | Kali | Thêm cuối / thêm đầu / thay / xoá luật |
| `sudo nft delete table inet saomai` | Kali | Hoàn tác: xoá table của bạn |
| `sudo nft flush ruleset` | Kali | Xoá **mọi** luật (dùng khi cần, rồi nạp lại bản sao lưu) |
| `sudo iptables -L -n -v --line-numbers` | Kali | Đọc luật dạng iptables |
| `iptables-translate <luật iptables>` | Kali | Đổi luật iptables sang nft |
| `curl -m 5 <url>` | Kali | Thử kết nối, chờ tối đa 5 giây |

## ⚠️ Lỗi hay gặp

- **Quên `ct state established,related accept`** khi `policy drop`: máy vẫn bật, nhưng không duyệt web, không phân giải DNS, như "mất mạng".
- **Chặn `lo`**: nhiều dịch vụ nói chuyện với nhau qua 127.0.0.1 (cơ sở dữ liệu, DNS cục bộ). Chặn loopback làm hỏng chính máy mình.
- **Thứ tự sai**: đặt `iif "lo" accept` **trước** luật chặn cổng 8080 trên `lo` thì luật chặn không bao giờ được xét tới.
- **Gõ `{ }` trên shell không có nháy đơn**: bash hiểu sai, `nft` báo `syntax error`.
- **Tự khoá mình khi đang SSH**: tạo chain `policy drop` rồi mới thêm luật cho phép. Viết vào file, nạp một lần, và có snapshot.
- **`flush ruleset` khi máy có luật của người khác** (Docker, VPN...): xoá luôn luật của họ. Ưu tiên `delete table` của riêng bạn.

## ✅ Tự kiểm tra nhanh

1. Với `policy drop` ở chain input, vì sao cần luật `ct state established,related accept`?
2. Cổng 8080 bị `drop` thì nmap báo gì? Đổi sang `reject with tcp reset` thì sao?
3. Viết một luật nft: chỉ cho phép SSH từ `10.10.30.0/24`.
4. Security group của AWS khác network ACL ở hai điểm chính nào?
5. Ruleset có `tcp dport 22 accept` rồi mới tới `tcp dport 22 ip saddr 203.0.113.0/24 drop`. Luật thứ hai có tác dụng không?

<details><summary>Đáp án</summary>

1. Gói trả về của những kết nối do máy tự mở (DNS, web) đi vào chain input; không có luật này chúng bị `policy drop`.
2. `drop`: `filtered`. `reject with tcp reset`: `closed`.
3. `tcp dport 22 ip saddr 10.10.30.0/24 accept` (đặt trong chain input có `policy drop`).
4. Security group có trạng thái và chỉ có luật cho phép, gắn vào từng máy; NACL không trạng thái, có cả luật chặn, xét theo số thứ tự, gắn vào cả subnet.
5. Không: luật đầu đã `accept` mọi SSH, gói dừng ở đó. Phải đặt luật chặn lên trước.

</details>

## 🔗 Tham khảo thêm

- LabEx: *AWS VPC › Security Group*, *Network ACL*.
- CCNA 200-301: mục 5.6.
- nftables wiki (*wiki.nftables.org*): mục *Quick reference* và *Simple ruleset for a server*; `man nft`.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
