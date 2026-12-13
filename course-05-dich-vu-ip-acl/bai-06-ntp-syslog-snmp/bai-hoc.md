# Bài 6 · Quản trị mạng: NTP, Syslog, SNMP, CDP/LLDP

> **Course 5: Dịch vụ IP & ACL** · Mã bài: `c5-b6` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Đồng bộ giờ cho thiết bị bằng **NTP** và hiểu vì sao giờ sai làm hỏng cả cuộc điều tra.
- Gửi log của router, switch về máy chủ **Syslog**, đọc được **mức độ** (severity) 0–7 và định dạng một dòng log Cisco.
- Đọc thông tin thiết bị bằng **SNMP** (MIB, OID, community), biết vì sao SNMPv2c yếu và SNMPv3 an toàn hơn.
- Dùng **CDP**, **LLDP** để vẽ lại sơ đồ mạng, và tắt chúng ở nơi không tin cậy.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Đây là "hệ thần kinh" của đội vận hành và đội SOC. **Syslog** là nguồn dữ liệu đầu vào cho SIEM: ai đăng nhập, ai sửa cấu hình, cổng nào lên xuống. Nhưng log chỉ có giá trị khi **giờ đúng**: ba thiết bị lệch nhau vài phút là không ghép nổi dòng sự kiện của một cuộc tấn công. **SNMP** cho phép theo dõi, nhưng community `public` mặc định là món quà cho kẻ trinh sát. **CDP** tự khai tên, model, phiên bản IOS, địa chỉ IP với bất kỳ ai cắm vào cổng: kẻ tấn công chỉ cần nghe là biết thiết bị có lỗ hổng nào.

- CCNA mục 2.3 (CDP, LLDP), 4.2 (NTP client/server), 4.4 (chức năng SNMP), 4.5 (Syslog: facility, severity).

## 📘 Lý thuyết

### 1. NTP: giờ chuẩn cho mọi thiết bị

Router mới bật thường có giờ sai (năm 1993, hoặc giờ lúc xuất xưởng). **NTP** (Network Time Protocol, UDP 123) đồng bộ giờ theo **tầng** (stratum): đồng hồ nguyên tử là stratum 0, máy chủ nối trực tiếp với nó là stratum 1, máy hỏi máy chủ stratum 1 là stratum 2...

```text
R-HQ(config)# ntp server 10.10.50.12
R-HQ(config)# clock timezone ICT 7
R-HQ(config)# service timestamps log datetime msec
```

| Lệnh | Ý nghĩa |
|---|---|
| `ntp server <ip>` | Lấy giờ từ máy chủ này |
| `clock timezone ICT 7` | Múi giờ Việt Nam (UTC+7). Packet Tracer báo `Invalid input` thì bỏ qua: log sẽ theo giờ UTC |
| `service timestamps log datetime msec` | Mỗi dòng log ghi ngày giờ tới mili giây (thay vì "thời gian từ lúc bật máy") |

Kiểm tra:

```text
R-HQ# show ntp status
Clock is synchronized, stratum 2, reference is 10.10.50.12
...
R-HQ# show clock
14:05:32.117 UTC Sun Dec 13 2026
```

Đồng bộ mất vài phút: bấm **Fast Forward Time** (góc dưới Packet Tracer) cho nhanh. Bảo mật thêm: `ntp authenticate` + khoá để không ai giả máy chủ giờ (thử thách thêm).

### 2. Syslog: gom log về một chỗ

Một dòng log Cisco:

```text
*Dec 13 14:05:40.221: %LINEPROTO-5-UPDOWN: Line protocol on Interface GigabitEthernet0/2, changed state to down
          │              │        │  │
       thời gian    facility   mức   mnemonic: tên sự kiện
```

Mức độ (severity), **càng nhỏ càng nặng**:

| Số | Tên | Ví dụ |
|---|---|---|
| 0 | emergencies | Hệ thống không dùng được |
| 1 | alerts | Cần xử lý ngay |
| 2 | critical | Lỗi phần cứng nghiêm trọng |
| 3 | errors | Lỗi cổng, lỗi giao thức |
| 4 | warnings | Cảnh báo (vượt ngưỡng...) |
| 5 | notifications | Cổng lên/xuống, **có người vào config** (`%SYS-5-CONFIG_I`) |
| 6 | informational | Gói bị ACL chặn (khi bật `log`), thông tin thường |
| 7 | debugging | Output của `debug` |

Mẹo nhớ thứ tự: *"Every Awesome Cisco Engineer Will Need Ice cream Daily"*.

```text
R-HQ(config)# logging host 10.10.50.12
R-HQ(config)# logging trap informational
```

`logging trap 6` (informational) = gửi mức 0 tới 6 về máy chủ, bỏ mức 7. Log còn hiện trên console và lưu trong bộ nhớ đệm: xem bằng `show logging`.

Packet Tracer: **Server › Services › SYSLOG** bật **On**, bảng phía dưới hiện log thiết bị gửi tới.

Syslog chạy **UDP 514**, không mã hoá, không xác nhận: kẻ xấu đọc được, và gói rơi là log mất. Mạng thật dùng syslog qua TLS hoặc đưa log vào mạng quản trị riêng.

### 3. SNMP: hỏi thiết bị đang thế nào

**SNMP** (UDP 161) cho máy quản lý (NMS) hỏi thiết bị (agent) các giá trị như tên, thời gian chạy, lưu lượng từng cổng. Thiết bị cũng tự gửi **trap** (UDP 162) khi có chuyện.

- **MIB**: "cây" các thông tin. Mỗi lá có một **OID**, ví dụ `1.3.6.1.2.1.1.5.0` là `sysName` (tên thiết bị).
- **GET** đọc, **SET** ghi, **TRAP/INFORM** thiết bị báo lên.

```text
R-HQ(config)# snmp-server community SaoMai-RO ro
```

| Phiên bản | Xác thực | Mã hoá | Ghi nhớ |
|---|---|---|---|
| v1, v2c | Chỉ chuỗi **community** gửi dạng chữ thường | Không | Ai bắt được gói là có "mật khẩu" |
| v3 | User + băm (SHA) | Có (AES) | Dùng cho mạng thật (`authPriv`) |

Quy tắc an toàn: không bao giờ dùng `public`/`private`; chỉ `ro` (read-only), không `rw` nếu không bắt buộc; giới hạn máy được hỏi bằng ACL (ví dụ `snmp-server community SaoMai-RO ro 5`, dùng ACL 5 của c5-b4); ưu tiên SNMPv3.

Packet Tracer: PC › Desktop › **MIB Browser** › *Advanced*: điền địa chỉ thiết bị, community đọc, phiên bản v2; chọn `sysName` trong cây rồi **GET**.

### 4. CDP và LLDP: hàng xóm tự giới thiệu

**CDP** (Cisco Discovery Protocol) là giao thức lớp 2 của Cisco, bật sẵn, mỗi 60 giây gửi "tôi là ai" ra mọi cổng (giữ 180 giây).

```text
R-HQ# show cdp neighbors
Capability Codes: R - Router, T - Trans Bridge, B - Source Route Bridge
                  S - Switch, H - Host, I - IGMP, r - Repeater, P - Phone
Device ID    Local Intrfce   Holdtme    Capability   Platform    Port ID
SW-HQ        Gig 0/1         163        S            2960        Gig 0/1
R-CN1        Gig 0/0         151        R            C2900       Gig 0/0
R-ISP        Gig 0/2         170        R            C2900       Gig 0/0
```

`show cdp neighbors detail` thêm **địa chỉ IP** và **phiên bản IOS** của hàng xóm: rất tiện để vẽ sơ đồ, và cũng rất tiện cho kẻ trinh sát.

**LLDP** (802.1AB) là chuẩn mở, làm việc tương tự, dùng được giữa thiết bị khác hãng:

```text
R-HQ(config)# lldp run
R-HQ# show lldp neighbors
```

Packet Tracer có thể chưa hỗ trợ đủ LLDP: nếu báo `Invalid input`, chỉ cần nắm khái niệm.

Tắt ở nơi không tin cậy:

```text
R-HQ(config)# interface g0/2
R-HQ(config-if)# no cdp enable            ← tắt CDP trên cổng ra ISP
R-HQ(config)# no cdp run                  ← tắt CDP toàn thiết bị (cân nhắc: mất công cụ vẽ sơ đồ)
```

Cổng nối nhà mạng, cổng nối máy khách, cổng ở phòng chờ: không cần CDP. Cổng nối router, switch nội bộ: giữ lại để vận hành.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Chế độ | Tác dụng |
|---|---|---|
| `ntp server <ip>` | config | Đồng bộ giờ |
| `clock timezone ICT 7` | config | Múi giờ (nếu PT hỗ trợ) |
| `service timestamps log datetime msec` | config | Log có ngày giờ |
| `show ntp status`, `show clock` | `#` | Kiểm tra giờ |
| `logging host <ip>` | config | Gửi log về máy chủ Syslog |
| `logging trap <mức>` | config | Mức nặng nhất tới mức nào thì gửi |
| `show logging` | `#` | Cấu hình log và log trong bộ nhớ |
| `snmp-server community <chuỗi> ro` | config | Bật SNMP v2c chỉ đọc |
| `show cdp neighbors [detail]` | `#` | Hàng xóm CDP |
| `no cdp enable` / `no cdp run` | interface / config | Tắt CDP trên cổng / toàn bộ |
| `lldp run`, `show lldp neighbors` | config / `#` | LLDP (nếu PT hỗ trợ) |

## ⚠️ Lỗi hay gặp

- **Log không có ngày giờ**, chỉ `00:12:41`: quên `service timestamps log datetime`.
- **Máy chủ Syslog trống**: dịch vụ SYSLOG chưa On, sai IP, hoặc thiết bị không có đường tới máy chủ.
- **`logging trap` quá thấp** (ví dụ `warnings`): sự kiện mức 5 như cổng lên xuống, ai vào config không được gửi.
- **Dùng community `public`**: ai trong mạng cũng đọc được thiết bị.
- **Tắt CDP mà vẫn thấy trên hàng xóm**: hàng xóm giữ thông tin tới hết holdtime (180 giây). Chờ, hoặc bấm Fast Forward Time.
- **Quên rằng ACL `in` có thể chặn UDP 123/514/161** của chính các dịch vụ này khi đi qua router.

## ✅ Tự kiểm tra nhanh

1. Mức nào nặng hơn: 3 (errors) hay 5 (notifications)? `logging trap 4` có gửi sự kiện mức 5 không?
2. Vì sao NTP quan trọng với điều tra sự cố?
3. SNMPv2c gửi community thế nào? Phiên bản nào nên dùng?
4. Lệnh nào cho biết IP và phiên bản IOS của router hàng xóm?
5. Vì sao nên tắt CDP trên cổng nối nhà mạng?

<details><summary>Đáp án</summary>

1. 3 nặng hơn (số nhỏ hơn). Không: `trap 4` chỉ gửi mức 0–4.
2. Để ghép log của nhiều thiết bị theo đúng trình tự thời gian; giờ lệch thì dòng sự kiện sai, bằng chứng yếu.
3. Dạng chữ thường trong gói UDP. Dùng SNMPv3 (authPriv).
4. `show cdp neighbors detail` (hoặc `show lldp neighbors detail`).
5. CDP lộ tên, model, IOS, IP của thiết bị cho bên ngoài; giúp kẻ xấu tìm lỗ hổng.

</details>

## 🔗 Tham khảo thêm

- LabEx: *Network+ › Configure Secure Monitoring with SNMPv3* (cấu hình SNMPv3 trên Linux, thấy rõ khác biệt với v2c).
- CCNA 200-301: mục 2.3, 4.2, 4.4, 4.5.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
