# Bài 4 · OSPF: DR/BDR, cost và passive-interface

> **Course 4: Định tuyến (Routing)** · Mã bài: `c4-b4` · ⏱ ~2,5 giờ · Độ khó: ★★★★☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Đặt **router ID** bằng tay và áp dụng nó đúng cách.
- Giải thích vì sao mạng đa truy cập cần **DR/BDR**, điều khiển cuộc bầu bằng `ip ospf priority`.
- Đổi đường OSPF chọn bằng **cost** (`ip ospf cost`, `auto-cost reference-bandwidth`).
- Khoá OSPF lại: `passive-interface` trên cổng người dùng, **xác thực MD5** giữa các router.
- Quảng bá default route vào OSPF bằng `default-information originate`; hiểu FHRP/HSRP ở mức khái niệm.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Ở câu 6 của lab c4-b3, bạn đã thấy: router gửi hello ra cả LAN người dùng, ai cắm một máy nói OSPF vào là thành hàng xóm và **bơm tuyến giả** được. Hai lớp phòng thủ của bài này: `passive-interface` (không nói chuyện OSPF ở nơi không có router) và **xác thực** (chỉ tin hàng xóm biết khoá). Kiểm tra cấu hình router trong một cuộc audit, người ta luôn hỏi: "OSPF có passive trên cổng truy cập không? Có xác thực không?". Còn cost và DR/BDR quyết định gói đi đường nào, tức là đi qua thiết bị giám sát nào.

- CCNA mục 3.4 (router ID, DR/BDR, mạng point-to-point và broadcast) và 3.5 (mục đích của FHRP).

## 📘 Lý thuyết

### 1. Router ID gõ tay

RID tự chọn (c4-b3) dễ đổi bất ngờ khi thêm loopback. Mạng thật luôn đặt tay, theo quy ước dễ nhớ:

```text
R-HQ(config)# router ospf 1
R-HQ(config-router)# router-id 1.1.1.1
% OSPF: Reload or use "clear ip ospf process" command, for this to take effect
R-HQ(config-router)# end
R-HQ# clear ip ospf process
Reset ALL OSPF processes? [no]: yes
```

RID chỉ đổi khi tiến trình OSPF khởi động lại. `clear ip ospf process` làm mọi neighbor rớt rồi lên lại vài giây: ngoài đời chỉ làm trong giờ bảo trì. (Nếu Packet Tracer không nhận lệnh này: `copy run start` rồi `reload`.)

### 2. Mạng đa truy cập và DR/BDR

Trên một switch có 5 router, nếu ai cũng kết bạn `FULL` với ai thì có 10 cặp, mỗi thay đổi bị gửi đi 10 lần. OSPF chọn một router làm **DR** (Designated Router) và một **BDR** (dự bị):

```text
            R1 (DR)
              │
  R2 ── [ switch ] ── R3 (BDR)
         │      │
        R4     R5          R2, R4, R5 là DROTHER
```

- Mọi router gửi cập nhật cho DR và BDR (`224.0.0.6`), DR phát lại cho tất cả (`224.0.0.5`).
- DROTHER với nhau chỉ dừng ở **2-WAY**, đó là bình thường, không phải lỗi.
- Đường Ethernet giữa **hai** router (như các dây `/30` của Sao Mai) vẫn là mạng kiểu *broadcast*, nên vẫn bầu DR/BDR: một bên DR, một bên BDR.

Luật bầu:

1. **Priority** của cổng cao nhất thắng (mặc định 1, từ 0 tới 255).
2. Bằng nhau thì **RID** cao nhất thắng.
3. Priority **0** = không bao giờ làm DR/BDR.
4. **Không giành lại** (non-preemptive): DR đã có thì router mới, dù priority cao hơn, cũng phải chờ DR cũ chết hoặc tiến trình khởi động lại.

```text
R-HQ(config)# interface g0/0
R-HQ(config-if)# ip ospf priority 100
```

Đọc kết quả ở cột `State` của `show ip ospf neighbor` (vai trò của **hàng xóm**, không phải của mình):

```text
Neighbor ID     Pri   State           Dead Time   Address         Interface
2.2.2.2           1   FULL/BDR        00:00:36    10.255.255.2    GigabitEthernet0/0
3.3.3.3           0   FULL/DROTHER    00:00:31    10.255.255.6    GigabitEthernet0/1
```

Muốn bỏ hẳn bầu cử trên đường nối hai router: `ip ospf network point-to-point` ở cả hai đầu (neighbor hiện `FULL/  -`). Nếu Packet Tracer báo `Invalid input` thì bỏ qua.

### 3. Cost và reference bandwidth

```text
cost = reference bandwidth / băng thông cổng      (mặc định reference = 100 Mbps)
FastEthernet 100 Mbps  → 1
GigabitEthernet 1 Gbps → 100/1000 = 0,1 → làm tròn lên 1
```

Gigabit và FastEthernet cùng cost 1: OSPF không phân biệt được đường nhanh hơn. Sửa trên **mọi** router (phải giống nhau):

```text
R-HQ(config-router)# auto-cost reference-bandwidth 1000
% OSPF: Reference bandwidth is changed.
        Please ensure reference bandwidth is consistent across all routers.
```

Với 1000: Gigabit cost 1, FastEthernet cost 10.

Ép cost bằng tay trên một cổng (cost tính cho **chiều đi ra** cổng đó, muốn đối xứng thì đặt cả hai đầu):

```text
R-CN1(config)# interface g0/0
R-CN1(config-if)# ip ospf cost 50
```

Ví dụ: đặt cost 50 trên dây R-HQ ↔ R-CN1 thì từ R-CN1 tới LAN trụ sở: đi thẳng = 50 + 1 = 51, vòng qua R-CN2 = 1 + 1 + 1 = 3. OSPF chọn đường vòng. Kiểm tra bằng dòng `Cost:` trong `show ip ospf interface g0/0`, hoặc metric trong `show ip route`.

### 4. passive-interface

```text
R-CN1(config)# router ospf 1
R-CN1(config-router)# passive-interface g0/1
```

Cổng passive: **vẫn quảng bá mạng** của nó (PC chi nhánh vẫn được biết tới), nhưng **không gửi và không nhận hello** → không ai thành neighbor qua cổng đó. Dùng cho mọi cổng nối PC, máy chủ, loopback.

Kiểu ngược, an toàn hơn khi router có nhiều cổng LAN: passive tất cả rồi mở từng cổng nối router.

```text
R-CN1(config-router)# passive-interface default
R-CN1(config-router)# no passive-interface g0/0
R-CN1(config-router)# no passive-interface g0/2
```

`show ip protocols` liệt kê các cổng dưới dòng `Passive Interface(s):`.

### 5. Quảng bá default route

Router biên có default static ra ISP (c4-b2). Một lệnh để mọi router OSPF biết đường ra Internet:

```text
R-HQ(config)# router ospf 1
R-HQ(config-router)# default-information originate
```

Trên chi nhánh:

```text
O*E2 0.0.0.0/0 [110/1] via 10.255.255.1, 00:00:12, GigabitEthernet0/0
```

`E2` là tuyến **ngoài** OSPF (đưa từ nguồn khác vào), metric 1 cố định. R-HQ phải **có** default trong bảng thì lệnh mới quảng bá.

### 6. Xác thực OSPF bằng MD5

Hai đầu dây dùng cùng số khoá và mật khẩu; gói OSPF mang mã băm, router lạ không biết khoá thì không thành neighbor.

```text
R-HQ(config)# interface g0/0
R-HQ(config-if)# ip ospf authentication message-digest
R-HQ(config-if)# ip ospf message-digest-key 1 md5 SaoMai@Ospf1
```

- Bật một đầu trước: neighbor **rớt** sau dead interval (40 giây). Bật đầu kia: lên lại. Ngoài đời, làm vào giờ bảo trì.
- `show ip ospf interface g0/0` có dòng `Message digest authentication enabled` và `Youngest key id is 1`.
- MD5 đã cũ; IOS thật hỗ trợ SHA (key chain), nhưng CCNA và Packet Tracer dùng MD5 là đủ để hiểu ý.
- Bật cho cả vùng: `area 0 authentication message-digest` dưới `router ospf 1`, rồi vẫn đặt `message-digest-key` trên từng cổng.

### 7. FHRP và HSRP (khái niệm)

PC chỉ có **một** default gateway. Router gateway chết thì cả LAN mất mạng, dù có router thứ hai ngay bên cạnh. **FHRP** (First Hop Redundancy Protocol) cho hai router chia nhau một **IP ảo** và **MAC ảo** làm gateway: một router *active* trả lời, router *standby* theo dõi bằng hello và tiếp quản khi active chết. PC không phải đổi gì.

| Giao thức | Của ai | Ghi nhớ |
|---|---|---|
| HSRP | Cisco | active/standby, `standby 1 ip 10.10.1.254` |
| VRRP | chuẩn mở | master/backup |
| GLBP | Cisco | chia tải giữa nhiều router |

CCNA chỉ hỏi **mục đích** và tên gọi. Packet Tracer có hỗ trợ HSRP cơ bản nếu bạn muốn thử (thử thách thêm của lab).

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Chế độ | Tác dụng |
|---|---|---|
| `router-id 1.1.1.1` | router ospf | Đặt RID |
| `clear ip ospf process` | `#` | Khởi động lại OSPF để RID/bầu cử mới có hiệu lực |
| `ip ospf priority <0-255>` | interface | Ưu tiên làm DR |
| `ip ospf cost <n>` | interface | Ép cost chiều ra |
| `auto-cost reference-bandwidth 1000` | router ospf | Đổi băng thông tham chiếu (mọi router) |
| `passive-interface <cổng>` / `default` | router ospf | Không gửi hello ra cổng |
| `default-information originate` | router ospf | Quảng bá default route |
| `ip ospf authentication message-digest` + `ip ospf message-digest-key 1 md5 <mk>` | interface | Xác thực MD5 |
| `show ip ospf interface <cổng>` | `#` | Cost, priority, DR/BDR, xác thực |

## ⚠️ Lỗi hay gặp

- **Đổi `router-id` rồi tưởng đã xong**: phải `clear ip ospf process` (hoặc reload).
- **Đổi priority mà DR không đổi**: bầu cử không giành lại. Khởi động lại tiến trình ở cả hai router.
- **`passive-interface` nhầm cổng nối router**: mất neighbor ngay. Passive chỉ cho cổng **không có router** phía sau.
- **Reference bandwidth khác nhau** giữa các router: mỗi router tính cost một kiểu, đường đi lệch nhau.
- **Mật khẩu MD5 khác nhau một ký tự**, hoặc khác **số khoá**: neighbor không lên. Gõ lại cẩn thận ở cả hai đầu.
- **`default-information originate` mà R-HQ chưa có default**: không có gì được quảng bá.

## ✅ Tự kiểm tra nhanh

1. Ba router trên một switch, priority đều 1, RID 1.1.1.1, 2.2.2.2, 3.3.3.3, bật cùng lúc. Ai là DR, ai là BDR?
2. Sau đó bạn đặt priority 200 cho R1. R1 có thành DR ngay không?
3. Reference 1000, cổng FastEthernet có cost bao nhiêu?
4. `passive-interface g0/1` trên cổng LAN: mạng của G0/1 còn được quảng bá không?
5. Tuyến `O*E2 0.0.0.0/0` trên chi nhánh đến từ lệnh nào ở trụ sở?

<details><summary>Đáp án</summary>

1. DR là 3.3.3.3, BDR là 2.2.2.2 (RID cao nhất khi priority bằng nhau).
2. Không: bầu cử không giành lại. Phải khởi động lại tiến trình OSPF (hoặc DR hiện tại chết).
3. 1000 / 100 = 10.
4. Còn. Passive chỉ dừng hello, không dừng quảng bá.
5. `default-information originate` (kèm một default route có sẵn trên R-HQ).

</details>

## 🔗 Tham khảo thêm

- LabEx không có khoá Cisco cho OSPF.
- CCNA 200-301: mục 3.4, 3.5.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
