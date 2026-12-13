# Bài 6 · Bảo mật lớp 2

> **Course 3: Switching & VLAN** · Mã bài: `c3-b6` · ⏱ ~2,5 giờ · Độ khó: ★★★★☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Kể tên các tấn công lớp 2 chính và biết mỗi cái chặn bằng tính năng nào của switch.
- Khoá cổng không dùng: chế độ access, VLAN 999, `shutdown`.
- Cấu hình **port-security**: giới hạn số MAC, MAC **sticky**, ba chế độ vi phạm, khôi phục cổng `err-disabled`.
- Cấu hình **DHCP snooping**: cổng trusted/untrusted, giới hạn tốc độ, chặn máy chủ DHCP giả.
- Hiểu **Dynamic ARP Inspection** (DAI) dựa trên bảng DHCP snooping để chặn ARP spoofing.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Tường lửa đứng ở biên, còn cổng switch nằm ngay dưới bàn làm việc: ai có quyền vào văn phòng là có quyền cắm dây. Phần lớn tấn công trong LAN (nghe lén, giả gateway, cấp IP giả) bắt đầu từ một cổng switch để cấu hình mặc định. Các tính năng trong bài này là **kiểm soát ở lớp truy cập**, rẻ và hiệu quả, và luôn có trong checklist kiểm tra bảo mật mạng nội bộ. Ở c6-b5, bạn sẽ đứng ở phía bên kia: nhận diện chính các tấn công này trong file pcap.

- CCNA mục 5.7 (cấu hình các tính năng bảo mật lớp 2: DHCP snooping, dynamic ARP inspection, port security).

## 📘 Lý thuyết

### 1. Tấn công lớp 2 và cách chặn

| Tấn công | Kẻ xấu làm gì | Chặn bằng |
|---|---|---|
| **MAC flooding** | Gửi hàng nghìn MAC nguồn giả, bảng MAC đầy, switch flood mọi khung như hub (c1-b4) | Port-security (giới hạn số MAC) |
| **Máy lạ cắm vào** | Mang laptop cắm vào cổng của người khác | Port-security sticky, tắt cổng không dùng |
| **DHCP starvation** | Xin hết địa chỉ trong pool bằng MAC giả | Port-security, DHCP snooping `limit rate` |
| **DHCP giả (rogue)** | Dựng máy chủ DHCP cấp gateway/DNS của kẻ xấu | DHCP snooping (cổng untrusted) |
| **ARP spoofing** | Nhận mình là gateway (c1-b6) | Dynamic ARP Inspection |
| **VLAN hopping** | Switch spoofing, double tagging (c3-b3) | `mode access`, `nonegotiate`, native 999 |
| **Giành root STP** | Cắm switch priority thấp (c3-b5) | BPDU Guard, root guard |

### 2. Cổng không dùng

Đã làm ở c3-b2, nhắc lại vì đây là việc đầu tiên trong mọi checklist:

```text
SW(config)# interface range fa0/10 - 24, gi0/2
SW(config-if-range)# switchport mode access
SW(config-if-range)# switchport access vlan 999
SW(config-if-range)# shutdown
```

`interface range` nhận nhiều dải cách nhau bằng dấu phẩy.

### 3. Port-security

Giới hạn **những MAC nào, bao nhiêu MAC** được dùng một cổng.

```text
SW(config)# interface fa0/1
SW(config-if)# switchport mode access
SW(config-if)# switchport access vlan 10
SW(config-if)# switchport port-security
SW(config-if)# switchport port-security maximum 1
SW(config-if)# switchport port-security mac-address sticky
SW(config-if)# switchport port-security violation shutdown
```

- Port-security chỉ bật được trên cổng **access** (hoặc trunk) cố định. Cổng để mặc định `dynamic auto` báo `Command rejected: FastEthernet0/1 is a dynamic port.`
- `switchport port-security` (dòng không tham số) mới là lệnh **bật**. Thiếu nó, các dòng khác chỉ nằm đó.
- `maximum 1`: một MAC. Cổng có điện thoại IP + PC phía sau thì để 2.
- **sticky**: MAC đầu tiên học được được **ghi vào running-config** (`switchport port-security mac-address sticky 0001.4268.3A01`). Lưu cấu hình thì nhớ cả sau khởi động lại.

**Ba chế độ vi phạm** khi MAC lạ xuất hiện:

| Chế độ | Bỏ khung lạ | Ghi log, tăng bộ đếm | Tắt cổng |
|---|---|---|---|
| `protect` | có | không | không |
| `restrict` | có | **có** | không |
| `shutdown` (mặc định) | có | có | **có**, cổng `err-disabled` |

`protect` im lặng, không ai biết có chuyện. `restrict` hợp khi không muốn làm gián đoạn người dùng thật. `shutdown` an toàn nhất nhưng cần người khôi phục.

```text
%PORT_SECURITY-2-PSECURE_VIOLATION: Security violation occurred, caused by MAC address 00d0.ba12.3456 on port FastEthernet0/1.
%PM-4-ERR_DISABLE: psecure-violation error detected on Fa0/1, putting Fa0/1 in err-disable state
```

### 4. Kiểm tra port-security

```text
SW# show port-security interface fa0/1
Port Security              : Enabled
Port Status                : Secure-shutdown
Violation Mode             : Shutdown
Aging Time                 : 0 mins
Aging Type                 : Absolute
SecureStatic Address Aging : Disabled
Maximum MAC Addresses      : 1
Total MAC Addresses        : 1
Configured MAC Addresses   : 0
Sticky MAC Addresses       : 1
Last Source Address:Vlan   : 00D0.BA12.3456:10
Security Violation Count   : 1
```

- `Port Status`: `Secure-up` là bình thường, `Secure-shutdown` là đã bị tắt.
- `Last Source Address`: MAC của thiết bị vi phạm. Đây là bằng chứng điều tra.
- `show port-security` (tóm tắt mọi cổng), `show port-security address` (danh sách MAC đã học).

**Khôi phục** cổng err-disabled: gỡ thiết bị lạ, rồi `shutdown` → `no shutdown` trên cổng. Có thể cho tự khôi phục sau một thời gian bằng `errdisable recovery cause psecure-violation` (nếu Packet Tracer báo `Invalid input`, bỏ qua).

### 5. DHCP snooping

DHCP (c2-b4 đã thấy APIPA khi nó hỏng; dựng máy chủ ở c5-b1) không có xác thực: máy chủ nào trả lời trước thì PC tin. Kẻ xấu dựng máy chủ DHCP giả cấp **gateway là máy mình** → mọi lưu lượng ra ngoài đi qua kẻ xấu.

**DHCP snooping** chia cổng thành hai loại:

- **Trusted**: cổng nối về máy chủ DHCP thật (hoặc trunk lên switch phân phối). Cho mọi gói DHCP đi qua.
- **Untrusted** (mặc định mọi cổng): chỉ cho gói của **client** (Discover, Request). Gói của **server** (Offer, Ack) đến từ cổng untrusted bị **bỏ**.

```text
SW(config)# ip dhcp snooping
SW(config)# ip dhcp snooping vlan 10
SW(config)# interface fa0/24
SW(config-if)# ip dhcp snooping trust
SW(config-if)# interface range fa0/1 - 23
SW(config-if-range)# ip dhcp snooping limit rate 10
```

- Phải bật **cả hai**: `ip dhcp snooping` (toàn cục) **và** `ip dhcp snooping vlan <ds>`.
- `limit rate 10`: tối đa 10 gói DHCP mỗi giây trên cổng, chống starvation.
- Nếu bật snooping xong mà cả PC hợp lệ cũng không nhận được IP, thử thêm `no ip dhcp snooping information option` (tắt option 82, một số máy chủ DHCP từ chối gói có option này).

```text
SW# show ip dhcp snooping
Switch DHCP snooping is enabled
DHCP snooping is configured on following VLANs:
10
...
Interface                  Trusted    Rate limit (pps)
-----------------------    -------    ----------------
FastEthernet0/24           yes        unlimited
FastEthernet0/1            no         10
```

Snooping còn ghi lại **bảng binding** (MAC – IP – VLAN – cổng) của mọi lần cấp IP hợp lệ: `show ip dhcp snooping binding`.

### 6. Dynamic ARP Inspection (DAI)

DAI kiểm tra mọi gói ARP trên cổng untrusted: cặp IP–MAC trong gói phải khớp **bảng binding của DHCP snooping**. Không khớp (ví dụ máy lạ nói "tôi là 10.10.10.1") thì bỏ.

```text
SW(config)# ip arp inspection vlan 10
SW(config)# interface fa0/24
SW(config-if)# ip arp inspection trust
```

DAI cần DHCP snooping chạy trước. Máy đặt IP tĩnh (máy chủ, máy in) không có trong bảng binding, phải khai báo thêm bằng ARP ACL, nếu không sẽ bị chặn. Packet Tracer có thể không hỗ trợ đủ DAI: trong lab, phần này là tuỳ chọn.

### 7. Thứ tự triển khai trên một switch truy cập

1. Cổng không dùng: access, VLAN 999, shutdown.
2. Cổng người dùng: `mode access`, PortFast + BPDU Guard (c3-b5), port-security.
3. Trunk: `nonegotiate`, native 999, allowed list (c3-b3).
4. DHCP snooping (trust cổng lên), rồi DAI.
5. Quản trị: SSH, VLAN 99 (c3-b1, c3-b2).

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Chế độ | Tác dụng |
|---|---|---|
| `switchport port-security` | interface | Bật port-security |
| `switchport port-security maximum <n>` | interface | Số MAC tối đa |
| `switchport port-security mac-address sticky` | interface | Ghi MAC học được vào cấu hình |
| `switchport port-security violation protect/restrict/shutdown` | interface | Chế độ vi phạm |
| `show port-security interface fa0/1` | `#` | Trạng thái, MAC vi phạm, bộ đếm |
| `ip dhcp snooping` + `ip dhcp snooping vlan <ds>` | config | Bật DHCP snooping |
| `ip dhcp snooping trust` | interface | Cổng về máy chủ DHCP thật |
| `ip dhcp snooping limit rate <pps>` | interface | Chống starvation |
| `show ip dhcp snooping`, `... binding` | `#` | Cổng trust, bảng binding |
| `ip arp inspection vlan <ds>` | config | Bật DAI (tuỳ chọn trong PT) |

## ⚠️ Lỗi hay gặp

- **Quên dòng `switchport port-security`** không tham số: cấu hình có vẻ đủ nhưng chưa bật.
- **Bật port-security trên cổng `dynamic auto`**: bị từ chối, đặt `switchport mode access` trước.
- **Bật snooping mà quên trust cổng máy chủ DHCP thật**: cả công ty không nhận được IP.
- **Chỉ gõ `ip dhcp snooping vlan 10` mà quên `ip dhcp snooping`** (hoặc ngược lại): snooping không chạy.
- **Khôi phục cổng err-disabled khi thiết bị lạ còn cắm**: cổng lại tắt ngay.
- **Sticky mà không lưu cấu hình**: khởi động lại là mất danh sách MAC.

## ✅ Tự kiểm tra nhanh

1. Chế độ vi phạm nào bỏ khung mà không để lại dấu vết gì?
2. `maximum 1`, `sticky`, PC-A đã cắm. Thay bằng laptop khác. Với `violation shutdown`, chuyện gì xảy ra?
3. Cổng nào phải đặt `ip dhcp snooping trust`?
4. Máy chủ DHCP giả cắm vào cổng untrusted. Gói Offer của nó bị gì?
5. Vì sao DAI cần DHCP snooping?

<details><summary>Đáp án</summary>

1. `protect`.
2. Cổng chuyển `err-disabled`, có log, bộ đếm vi phạm tăng; phải gỡ laptop rồi `shutdown`/`no shutdown`.
3. Cổng nối về máy chủ DHCP thật, và trunk lên switch phía trên dẫn tới máy chủ đó.
4. Bị switch bỏ, không tới được PC.
5. DAI so gói ARP với bảng binding IP–MAC mà DHCP snooping ghi lại.

</details>

## 🔗 Tham khảo thêm

- LabEx: chưa có lab tương ứng. Phần nhận diện tấn công lớp 2 bằng Wireshark học ở c6-b5.
- CCNA 200-301: mục 5.7.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
