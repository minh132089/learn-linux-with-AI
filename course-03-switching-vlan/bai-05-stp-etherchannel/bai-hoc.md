# Bài 5 · STP và EtherChannel

> **Course 3: Switching & VLAN** · Mã bài: `c3-b5` · ⏱ ~2,5 giờ · Độ khó: ★★★★☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Giải thích vì sao đường dự phòng ở lớp 2 gây **vòng lặp**, **bão broadcast**, và **STP** chặn nó thế nào.
- Xác định **root bridge**, **root port**, **designated port**, cổng bị chặn từ `show spanning-tree`.
- Chuyển sang **Rapid PVST+** và đặt root đúng switch mình muốn.
- Bật **PortFast** và **BPDU Guard** trên cổng người dùng, khôi phục cổng bị `err-disabled`.
- Gộp hai dây thành một **EtherChannel** bằng LACP và kiểm tra bằng `show etherchannel summary`.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

STP tin mọi BPDU (gói tin STP) nó nhận được. Kẻ xấu cắm một switch (hoặc một máy giả BPDU) có priority thấp nhất là **giành được vai root**: lưu lượng giữa các switch đổi đường, chạy qua thiết bị của kẻ xấu (kẻ đứng giữa), hoặc cả mạng tính lại cây và gián đoạn. Một nhân viên tự mang switch nhỏ cắm hai dây vào tường cũng có thể tạo vòng lặp làm sập cả tầng. **BPDU Guard** chặn cả hai chuyện ngay tại cổng. Trong điều tra sự cố, "mạng chập chờn cả tầng, đèn switch nháy liên tục" là dấu hiệu kinh điển của vòng lặp lớp 2.

- CCNA mục 2.4 (EtherChannel LACP) và 2.5 (Rapid PVST+: root port, root bridge, trạng thái cổng, PortFast, BPDU Guard).

## 📘 Lý thuyết

### 1. Dự phòng tạo vòng lặp

Ba switch nối tam giác để một dây đứt vẫn còn đường khác. Nhưng khung Ethernet **không có TTL** (khác gói IP, c1-b6). Một broadcast đi vòng tam giác mãi mãi:

- **Bão broadcast**: mỗi vòng lại nhân thêm bản sao, chiếm hết băng thông và CPU.
- **Bảng MAC chập chờn**: switch thấy cùng một MAC nguồn đến từ hai cổng, cập nhật liên tục.
- **Khung trùng lặp**: máy đích nhận cùng một khung nhiều lần.

**STP** (Spanning Tree Protocol, IEEE 802.1D) giữ dây dự phòng nhưng **chặn bớt cổng** để cây không có vòng. Dây chính đứt thì cổng bị chặn tự mở ra.

### 2. Bầu root bridge

Mỗi switch có **Bridge ID** (BID) = **priority** + **MAC**. Priority mặc định 32768, cộng thêm số VLAN (*extended system ID*): VLAN 10 có priority mặc định 32768 + 10 = **32778**.

1. Switch có **BID nhỏ nhất** làm **root bridge**. Priority bằng nhau thì MAC nhỏ nhất thắng, tức là thường **switch cũ nhất** làm root: không phải điều bạn muốn.
2. Mỗi switch khác chọn **một root port**: cổng có tổng **cost** về root nhỏ nhất.
3. Mỗi đoạn dây chọn **một designated port**: cổng ở phía gần root hơn (cost nhỏ hơn; hoà thì switch có BID nhỏ hơn).
4. Cổng còn lại bị **chặn** (alternate, trạng thái blocking/discarding).

| Tốc độ | Cost (STP thường) |
|---|---|
| 10 Mbps | 100 |
| 100 Mbps (FastEthernet) | 19 |
| 1 Gbps | 4 |
| 10 Gbps | 2 |

Hoà cost thì xét BID của switch gửi, rồi tới **port ID** (priority cổng 128 + số cổng, ví dụ `128.23`): nhỏ hơn thắng.

### 3. Vai trò và trạng thái cổng

STP cũ (802.1D) đi qua *blocking → listening (15 s) → learning (15 s) → forwarding*, mất 30–50 giây mới hội tụ. **RSTP** (802.1w) nhanh hơn nhiều, chỉ còn ba trạng thái: *discarding, learning, forwarding*.

| Vai trò RSTP | Nghĩa |
|---|---|
| Root | Cổng tốt nhất về root (mỗi switch không phải root có một) |
| Designated | Cổng chuyển tiếp của một đoạn dây |
| Alternate | Đường dự phòng về root, đang chặn |
| Backup | Dự phòng trên cùng một đoạn (hiếm gặp) |

Cisco chạy STP **riêng cho từng VLAN**: PVST+ (mặc định trên 2960) và bản nhanh **Rapid PVST+**. Mỗi VLAN có thể có root khác nhau.

### 4. Cấu hình Rapid PVST+ và chọn root

```text
SW1(config)# spanning-tree mode rapid-pvst
SW1(config)# spanning-tree vlan 10,20,30,99 root primary
SW2(config)# spanning-tree mode rapid-pvst
SW2(config)# spanning-tree vlan 10,20,30,99 root secondary
```

- `root primary` đặt priority 24576 (hoặc thấp hơn root hiện tại nếu cần). `root secondary` đặt 28672: dự phòng khi root hỏng.
- Cách khác: `spanning-tree vlan 10 priority 4096`. Priority phải là **bội số của 4096**.
- Đặt root ở switch **trung tâm, mạnh nhất** (switch phân phối, lõi), không để STP tự chọn.

### 5. Đọc `show spanning-tree`

```text
SW2# show spanning-tree vlan 10
VLAN0010
  Spanning tree enabled protocol rstp
  Root ID    Priority    24586
             Address     0001.4268.3A01
             Cost        19
             Port        23(FastEthernet0/23)
             Hello Time  2 sec  Max Age 20 sec  Forward Delay 15 sec

  Bridge ID  Priority    28682  (priority 28672 sys-id-ext 10)
             Address     0060.2F84.7B12
             Hello Time  2 sec  Max Age 20 sec  Forward Delay 15 sec
             Aging Time  300

Interface        Role Sts Cost      Prio.Nbr Type
---------------- ---- --- --------- -------- --------------------------------
Fa0/1            Desg FWD 19        128.1    P2p Edge
Fa0/22           Desg FWD 19        128.22   P2p
Fa0/23           Root FWD 19        128.23   P2p
Fa0/24           Altn BLK 19        128.24   P2p
```

- *Root ID* là root của VLAN này: priority 24586 = 24576 + 10. *Cost 19, Port 23*: SW2 về root qua Fa0/23.
- *Bridge ID* là chính SW2. Trên root, dòng *Root ID* ghi `This bridge is the root`.
- `Altn BLK`: Fa0/24 là đường dự phòng song song với Fa0/23, bị chặn. Cả hai cùng cost, Fa0/23 thắng nhờ port ID nhỏ hơn.
- `Edge`: cổng có PortFast.

### 6. PortFast và BPDU Guard

Cổng nối PC không bao giờ tạo vòng lặp, không cần chờ STP. **PortFast** cho cổng access chuyển ngay sang forwarding (PC nhận DHCP nhanh, không bị timeout lúc khởi động).

```text
SW3(config)# interface range fa0/1 - 20
SW3(config-if-range)# spanning-tree portfast
SW3(config-if-range)# spanning-tree bpduguard enable
```

Hoặc bật cho mọi cổng access cùng lúc: `spanning-tree portfast default` và `spanning-tree portfast bpduguard default` ở chế độ global.

**BPDU Guard**: cổng PortFast mà **nhận được BPDU** (nghĩa là có switch cắm vào) thì bị tắt ngay, chuyển sang **err-disabled**:

```text
%SPANTREE-2-BLOCK_BPDUGUARD: Received BPDU on port FastEthernet0/5 with BPDU Guard enabled. Disabling port.
%PM-4-ERR_DISABLE: bpduguard error detected on Fa0/5, putting Fa0/5 in err-disable state
```

Khôi phục: gỡ thiết bị lạ, rồi trên cổng gõ `shutdown` và `no shutdown`. `show interfaces status` cho thấy cột Status là `err-disabled`.

Không bật PortFast trên cổng nối switch khác: vòng lặp tạm thời trước khi STP kịp chặn.

### 7. EtherChannel

Hai dây song song giữa SW1 và SW2: STP chặn một dây, phí nửa băng thông. **EtherChannel** gộp 2–8 dây thành **một cổng logic** (`Port-channel`). STP chỉ thấy một cổng nên không chặn, lưu lượng chia đều theo từng luồng, một dây đứt thì cổng logic vẫn sống.

| Giao thức | Chế độ | Ghép được |
|---|---|---|
| **LACP** (chuẩn IEEE 802.3ad) | `active`, `passive` | active–active, active–passive |
| PAgP (riêng Cisco) | `desirable`, `auto` | desirable–desirable, desirable–auto |
| Tĩnh | `on` | on–on |

passive–passive (hoặc auto–auto) **không** lên. Các dây phải giống nhau: tốc độ, song công, chế độ (access/trunk), native VLAN, allowed VLAN.

```text
SW1(config)# interface range fa0/23 - 24
SW1(config-if-range)# channel-group 1 mode active
SW1(config-if-range)# exit
SW1(config)# interface port-channel 1
SW1(config-if)# switchport mode trunk
SW1(config-if)# switchport trunk native vlan 999
SW1(config-if)# switchport trunk allowed vlan 10,20,30,99
```

Cấu hình trunk trên `port-channel 1` sẽ áp xuống các cổng thành viên.

```text
SW1# show etherchannel summary
Flags:  D - down        P - in port-channel
        I - stand-alone s - suspended
        R - Layer3      S - Layer2
        U - in use
...
Number of channel-groups in use: 1
Number of aggregators:           1

Group  Port-channel  Protocol    Ports
------+-------------+-----------+----------------------------------------------
1      Po1(SU)           LACP   Fa0/23(P) Fa0/24(P)
```

`Po1(SU)`: lớp 2, đang dùng. `(P)`: cổng đã vào bó. Thấy `(I)` hoặc `(s)` là cổng chưa vào được, thường do hai đầu cấu hình lệch.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Chế độ | Tác dụng |
|---|---|---|
| `spanning-tree mode rapid-pvst` | config | Dùng Rapid PVST+ |
| `spanning-tree vlan <ds> root primary/secondary` | config | Chọn root, root dự phòng |
| `spanning-tree vlan <số> priority <bội 4096>` | config | Đặt priority tay |
| `spanning-tree portfast` | interface | Cổng access lên ngay |
| `spanning-tree bpduguard enable` | interface | Nhận BPDU thì err-disabled |
| `channel-group 1 mode active` | interface | Đưa cổng vào EtherChannel LACP |
| `interface port-channel 1` | config | Cấu hình cổng logic |
| `show spanning-tree vlan <số>` | `#` | Root, vai trò, trạng thái cổng |
| `show etherchannel summary` | `#` | Trạng thái EtherChannel |
| `show interfaces status` | `#` | Thấy cổng `err-disabled` |

## ⚠️ Lỗi hay gặp

- **Để STP tự chọn root**: switch cũ, yếu, ở góc phòng làm root, lưu lượng đi vòng.
- **PortFast trên cổng nối switch**: vòng lặp tạm thời.
- **Priority không phải bội số 4096**: IOS từ chối.
- **EtherChannel một đầu `active`, đầu kia chưa cấu hình** hoặc hai đầu `passive`: không lên bó.
- **Cấu hình khác nhau giữa các cổng thành viên** (một trunk, một access; khác native): cổng bị treo (`s`) hoặc đứng riêng (`I`).
- **Bật lại cổng err-disabled mà chưa gỡ thiết bị lạ**: cổng lại bị tắt ngay.

## ✅ Tự kiểm tra nhanh

1. Vì sao khung Ethernet chạy vòng mãi còn gói IP thì không?
2. Ba switch cùng priority. Switch nào làm root?
3. Priority hiển thị 24596 cho VLAN 20. Priority đã cấu hình là bao nhiêu?
4. Cổng `Altn BLK` nghĩa là gì?
5. Hai đầu EtherChannel đều `passive`. Kết quả?

<details><summary>Đáp án</summary>

1. Khung Ethernet không có trường TTL; gói IP có TTL giảm dần qua mỗi router.
2. Switch có địa chỉ MAC nhỏ nhất.
3. 24576 (24596 − 20).
4. Cổng dự phòng về root, đang chặn (discarding), sẽ mở nếu đường chính hỏng.
5. Không lên: passive chỉ trả lời, không bên nào chủ động.

</details>

## 🔗 Tham khảo thêm

- LabEx: *Network+ › Configure Link Aggregation with Bonding* (gộp card mạng trên Linux, cùng ý tưởng với EtherChannel).
- CCNA 200-301: mục 2.4, 2.5.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
