# Bài 3 · OSPF đơn vùng

> **Course 4: Định tuyến (Routing)** · Mã bài: `c4-b3` · ⏱ ~2,5 giờ · Độ khó: ★★★★☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Giải thích OSPF là giao thức **link-state**: router trao đổi bản đồ mạng rồi tự tính đường ngắn nhất.
- Biết **router ID** được chọn thế nào và vì sao nó phải duy nhất.
- Bật OSPF bằng `router ospf` + `network ... wildcard area 0`, và bằng `ip ospf 1 area 0` trên cổng.
- Đọc `show ip ospf neighbor`, `show ip route ospf`, `show ip protocols`; biết các trạng thái neighbor.
- Tìm ra vì sao hai router **không lên neighbor**: sai area, sai wildcard, khác subnet, khác hello/dead.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Ở c4-b2, mỗi mạng mới là một loạt lệnh trên mọi router, và đường dự phòng chỉ chạy khi cổng down. OSPF tự học đường, tự đổi đường trong vài giây khi một router chết. Nhưng router OSPF **tin mọi hàng xóm** nói cùng "ngôn ngữ": kẻ cắm được một router (hay máy Linux chạy phần mềm định tuyến) vào mạng có thể thành neighbor và **quảng bá tuyến giả** để hút lưu lượng. Vì vậy bài c4-b4 sẽ học `passive-interface` và xác thực OSPF. Hiểu neighbor hình thành thế nào là bước đầu để chặn chuyện đó.

- CCNA mục 3.4 (OSPFv2 đơn vùng: neighbor adjacency, point-to-point, broadcast, router ID). Đây là một trong những phần nặng điểm nhất của đề.

## 📘 Lý thuyết

### 1. Định tuyến động và link-state

| | Static (c4-b2) | OSPF |
|---|---|---|
| Ai viết tuyến | Bạn, từng dòng | Router tự học |
| Mạng mới | Gõ trên mọi router | Chỉ bật OSPF trên router có mạng đó |
| Đường hỏng mà cổng vẫn up | Không biết | Mất hello → bỏ neighbor → tính lại |
| AD | 1 | 110 |

OSPF là **link-state**: mỗi router gửi cho mọi router khác trong vùng một mô tả "tôi là ai, nối với mạng nào, cost bao nhiêu" (LSA). Mọi router gom thành **cùng một bản đồ** (LSDB), rồi tự chạy thuật toán **SPF** (Dijkstra) để tìm đường có **tổng cost nhỏ nhất** tới mỗi mạng. Cost mặc định = 100 Mbps chia băng thông cổng (Gigabit và FastEthernet đều ra 1; bài c4-b4 sẽ chỉnh).

**Area** (vùng) là nhóm router dùng chung một LSDB. Mạng nhỏ dùng một vùng duy nhất là **area 0** (backbone). CCNA chỉ yêu cầu đơn vùng.

### 2. Router ID

Mỗi router OSPF có một **router ID** (RID) 32 bit, viết như IPv4. Chọn theo thứ tự:

1. Lệnh `router-id` gõ tay (bài c4-b4).
2. IP **lớn nhất** trên các cổng **loopback**.
3. IP lớn nhất trên các cổng vật lý đang `up`.

Trong mạng Sao Mai: R-HQ có Loopback1 nên RID là `10.10.1.1` (dù nhỏ hơn IP 198.51.100.2 của cổng thật). R-CN1 không có loopback nên RID là `172.16.1.1`, lớn nhất trong ba cổng. RID chọn **lúc tiến trình OSPF khởi động**; đổi IP sau đó không làm RID đổi theo.

### 3. Hello và neighbor

Router gửi gói **Hello** ra mọi cổng bật OSPF tới địa chỉ multicast `224.0.0.5`, mặc định **10 giây** một lần trên Ethernet. Không nghe hello của hàng xóm trong **40 giây** (dead interval) thì coi như hàng xóm đã chết.

Hai router chỉ thành neighbor khi **khớp**:

| Phải giống nhau | Sai thì |
|---|---|
| Area ID trên đường nối | Không lên neighbor |
| Subnet và mask của hai đầu dây | Không lên neighbor |
| Hello và dead interval | Không lên neighbor |
| Xác thực (nếu bật) | Không lên neighbor |
| RID phải **khác nhau** | Lỗi trùng RID, bảng loạn |
| Cổng không bị `passive` | Không gửi hello, không lên neighbor |

Các trạng thái neighbor, đi từ đầu tới cuối:

```text
Down → Init → 2-Way → ExStart → Exchange → Loading → Full
       (nghe   (thấy RID   (thoả thuận  (trao đổi    (xin LSA   (bản đồ
       hello)  mình trong   ai gửi      danh sách    còn thiếu) giống nhau)
               hello bạn)   trước)      LSA)
```

`FULL` là đích. Kẹt ở `INIT` hoặc không thấy neighbor thì xem bảng khớp ở trên.

### 4. Bật OSPF bằng lệnh `network`

```text
R-HQ(config)# router ospf 1
R-HQ(config-router)# network 10.255.255.0 0.0.0.3 area 0
R-HQ(config-router)# network 10.255.255.4 0.0.0.3 area 0
R-HQ(config-router)# network 10.10.1.0 0.0.0.255 area 0
```

- `1` là **process ID**, chỉ có nghĩa trong router đó. Hai router dùng số khác nhau vẫn thành neighbor (nhưng nên dùng chung cho dễ đọc).
- `network` **không** quảng bá "mạng" như tên gọi. Nó nói: *cổng nào có IP khớp mẫu này thì bật OSPF trên cổng đó, vào area này*. Mạng của cổng đó sẽ được quảng bá.
- **Wildcard mask** là mask đảo ngược: `255.255.255.255 − mask`. `/30` (`255.255.255.252`) → `0.0.0.3`; `/24` → `0.0.0.255`. Bit 0 = phải khớp, bit 1 = bỏ qua.
- Muốn bật đúng một cổng, dùng chính IP của nó với wildcard `0.0.0.0`: `network 10.255.255.1 0.0.0.0 area 0`.
- **Không** bật trên cổng ra ISP (`198.51.100.0/29`): không có lý do gửi hello cho nhà mạng.

### 5. Bật OSPF ngay trên cổng

Cách mới hơn, rõ ràng hơn: khỏi tính wildcard.

```text
R-CN2(config)# interface g0/0
R-CN2(config-if)# ip ospf 1 area 0
```

`show running-config` hiện dòng `ip ospf 1 area 0` dưới cổng thay vì dòng `network`. Hai cách cho kết quả như nhau và dùng chung được trong một mạng.

### 6. Kiểm tra

```text
R-HQ# show ip ospf neighbor

Neighbor ID     Pri   State           Dead Time   Address         Interface
172.16.1.1        1   FULL/DR         00:00:33    10.255.255.2    GigabitEthernet0/0
172.16.2.1        1   FULL/DR         00:00:38    10.255.255.6    GigabitEthernet0/1
```

`Neighbor ID` là **RID** của hàng xóm, `Address` là IP cổng của nó. Đuôi `/DR`, `/BDR` học ở c4-b4.

```text
R-CN1# show ip route ospf
     10.0.0.0/8 is variably subnetted, 6 subnets, 2 masks
O       10.10.1.1/32 [110/2] via 10.255.255.1, 00:02:10, GigabitEthernet0/0
O       10.255.255.4/30 [110/2] via 10.255.255.1, 00:02:10, GigabitEthernet0/0
                        [110/2] via 10.255.255.10, 00:02:10, GigabitEthernet0/2
     172.16.0.0/16 is variably subnetted, 3 subnets, 2 masks
O       172.16.2.0/24 [110/2] via 10.255.255.10, 00:02:10, GigabitEthernet0/2
```

- `[110/2]`: AD 110 của OSPF, cost 2 (cổng ra 1 + mạng đích 1).
- `10.255.255.4/30` có **hai** đường cost bằng nhau: OSPF dùng cả hai (cân bằng tải, đã nói ở c4-b1).
- Loopback được quảng bá thành `/32`, vì OSPF coi loopback là một điểm chứ không phải mạng. Ping `10.10.1.1` vẫn chạy. (Nếu Packet Tracer của bạn hiện `/24` thì cũng không sao.)

```text
R-HQ# show ip protocols
Routing Protocol is "ospf 1"
  Router ID 10.10.1.1
  Number of areas in this router is 1. 1 normal 0 stub 0 nssa
  Maximum path: 4
  Routing for Networks:
    10.255.255.0 0.0.0.3 area 0
    10.255.255.4 0.0.0.3 area 0
    10.10.1.0 0.0.0.255 area 0
  Routing Information Sources:
    Gateway         Distance      Last Update
    172.16.1.1           110      00:01:12
    172.16.2.1           110      00:01:12
  Distance: (default is 110)
```

`show ip ospf interface g0/0` cho biết cổng thuộc area nào, cost, hello/dead (`Hello 10, Dead 40`).

### 7. Static và OSPF cùng có thì sao

Static AD 1 thắng OSPF AD 110 với **cùng prefix**. Chuyển từ static sang OSPF thì phải **xoá** các static cũ, nếu không OSPF chạy mà bảng vẫn đi theo static. Floating AD 200 của c4-b2 thì không cản (200 > 110) nhưng nên dọn cho gọn.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Chế độ | Tác dụng |
|---|---|---|
| `router ospf 1` | config | Bật tiến trình OSPF số 1 |
| `network <ip> <wildcard> area 0` | router | Bật OSPF trên cổng có IP khớp mẫu |
| `ip ospf 1 area 0` | interface | Bật OSPF ngay trên cổng |
| `show ip ospf neighbor` | `#` | Hàng xóm và trạng thái |
| `show ip route ospf` | `#` | Chỉ các tuyến `O` |
| `show ip protocols` | `#` | RID, các lệnh network, nguồn tuyến |
| `show ip ospf interface <cổng>` | `#` | Area, cost, hello/dead của một cổng |
| `no router ospf 1` | config | Xoá cả tiến trình (cẩn thận) |

## ⚠️ Lỗi hay gặp

- **Wildcard viết như mask** (`network 10.255.255.0 255.255.255.252 area 0`): IOS hiểu ngược, khớp lung tung hoặc không khớp cổng nào.
- **Wildcard `0.0.0.0` với địa chỉ mạng** (`network 10.255.255.4 0.0.0.0`): chỉ khớp đúng IP `.4`, không cổng nào có IP đó.
- **Sai area** ở một đầu dây: hai router không bao giờ lên neighbor.
- **Quên xoá static cũ**: OSPF FULL nhưng bảng vẫn hiện `S`, `tracert` đi theo đường cũ.
- **Quên quảng bá LAN**: neighbor FULL nhưng PC bên kia không tới được LAN của bạn.
- **Hai router trùng RID** (copy cấu hình từ máy này sang máy kia có dòng `router-id`): bảng định tuyến chập chờn.

## ✅ Tự kiểm tra nhanh

1. Wildcard của `/26`? Của `/29`?
2. R-CN2 có ba cổng 10.255.255.6, 172.16.2.1, 10.255.255.10 và không có loopback. RID là gì?
3. `network 172.16.0.0 0.0.255.255 area 0` bật OSPF trên những cổng nào của R-CN1?
4. Hai router: một bên area 0, một bên area 1 trên cùng dây. `show ip ospf neighbor` thấy gì?
5. Vì sao `[110/2]` mà không phải `[110/1]` cho LAN của router hàng xóm?

<details><summary>Đáp án</summary>

1. `/26` → `0.0.0.63`; `/29` → `0.0.0.7`.
2. `172.16.2.1` (lớn nhất trong các cổng vật lý đang up).
3. Chỉ G0/1 (`172.16.1.1`): hai cổng kia là `10.x`.
4. Không thấy nhau (trống), vì area không khớp.
5. Cost cộng dồn: cổng ra của mình (1) + cổng LAN của hàng xóm (1) = 2.

</details>

## 🔗 Tham khảo thêm

- LabEx không có khoá Cisco cho OSPF. Muốn xem OSPF trên Linux, tìm hiểu FRRouting (`vtysh`) ở mức đọc thêm.
- CCNA 200-301: mục 3.4.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
