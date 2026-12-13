# Lab c4-b4 · Chỉnh và khoá OSPF

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** · Nộp bài vào `bai-lam/c4-b4/`

> **Tình huống:** OSPF của *Sao Mai* đã chạy, nhưng đợt kiểm tra bảo mật vừa rồi ghi bốn điểm yếu: (1) router ID tự chọn, khó đọc log; (2) router gửi hello ra LAN nhân viên, ai cắm máy lạ cũng thành hàng xóm; (3) không có xác thực giữa các router; (4) chi nhánh không ra được Internet. Thêm nữa, cáp quang R-HQ ↔ R-CN1 đang bị nhà mạng hạ xuống gói rẻ, sếp muốn lưu lượng ưu tiên **đi vòng qua chi nhánh 2**, chỉ dùng đường đó khi cần.

## Sơ đồ

Giữ nguyên mạng của lab c4-b3:

```text
                      R-ISP   Lo0 203.0.113.1/24
                        │ 198.51.100.0/29
                      R-HQ    Lo1 10.10.1.1/24
             G0/0 .1  ╱        ╲  G0/1 .5
     10.255.255.0/30 ╱          ╲ 10.255.255.4/30
             G0/0 .2╱            ╲G0/0 .6
                R-CN1 ─────────── R-CN2
                G0/2 .9  10.255.255.8/30  .10 G0/2
          172.16.1.0/24 (G0/1)       172.16.2.0/24 (G0/1)
```

## Yêu cầu cấu hình

| Mục | R-HQ | R-CN1 | R-CN2 |
|---|---|---|---|
| Router ID | `1.1.1.1` | `2.2.2.2` | `3.3.3.3` |
| `auto-cost reference-bandwidth` | 1000 | 1000 | 1000 |
| OSPF priority | G0/0: 100 | (mặc định) | G0/0: 0 |
| OSPF cost | G0/0: 50 | G0/0: 50 | (mặc định) |
| Passive | Loopback1 | G0/1 | G0/1 |
| Quảng bá default route | có | | |
| Xác thực MD5, khoá số 1, mật khẩu `SaoMai@Ospf1` | G0/0 | G0/0 | |

> `SaoMai@Ospf1` là mật khẩu lab. Ngoài đời mỗi đường nối một khoá riêng, dài và ngẫu nhiên.

## Chuẩn bị

Mở `bai-lam/c4-b3/mang.pkt`, **Save As** thành `bai-lam/c4-b4/mang.pkt`. Kiểm tra cả ba router đều có 2 neighbor `FULL`.

## Nhiệm vụ

### Nhiệm vụ 1: Router ID

Đặt router ID cho ba router theo bảng. Làm cho RID mới có hiệu lực. Kiểm tra bằng `show ip ospf neighbor` trên R-HQ: cột Neighbor ID phải là `2.2.2.2` và `3.3.3.3`.

<details><summary>💡 Gợi ý</summary>IOS báo <code>Reload or use "clear ip ospf process"</code>. Chạy lệnh đó ở chế độ <code>#</code> trên cả ba router. Packet Tracer không nhận thì lưu cấu hình và <code>reload</code>.</details>

### Nhiệm vụ 2: Ai làm DR

Đặt priority theo bảng. Mục tiêu: trên dây R-HQ ↔ R-CN1, **R-HQ là DR**; trên dây R-HQ ↔ R-CN2, R-CN2 **không bao giờ** làm DR hay BDR. Chạy `show ip ospf neighbor` trên R-HQ và R-CN2, copy vào `dr-bdr.txt`.

<details><summary>💡 Gợi ý 1</summary>Đặt priority xong mà DR không đổi là đúng lý thuyết: bầu cử không giành lại.</details>
<details><summary>💡 Gợi ý 2</summary>Chạy <code>clear ip ospf process</code> trên router <b>đang</b> làm DR mà lẽ ra không được làm. Khi nó rời đi, BDR lên thay; khi nó quay lại, nó chỉ còn làm BDR.</details>

### Nhiệm vụ 3: Đẩy lưu lượng đi vòng

1. Đặt `auto-cost reference-bandwidth 1000` trên cả ba router.
2. Đặt cost 50 trên **hai đầu** dây R-HQ ↔ R-CN1.
3. Trên R-CN1: `show ip ospf interface g0/0` (tìm dòng `Cost`) và `show ip route ospf`. Từ PC-CN1: `tracert 10.10.1.1`. Copy tất cả vào `cost.txt`.

<details><summary>💡 Gợi ý</summary>Tính trước trên giấy: đi thẳng = cost cổng G0/0 của R-CN1 + cost Loopback1 của R-HQ. Đi vòng = cộng ba cổng ra trên đường đi. Bên nào nhỏ hơn?</details>

### Nhiệm vụ 4: Im lặng với người dùng

Đặt passive theo bảng. Trên R-CN1: `show ip protocols` và `show ip ospf neighbor`. Copy vào `passive.txt`. Kiểm tra PC-CN2 vẫn ping được PC-CN1 (mạng LAN vẫn được quảng bá).

<details><summary>💡 Gợi ý</summary>Lệnh nằm trong <code>router ospf 1</code>, không nằm dưới cổng. Neighbor mất đi sau lệnh này nghĩa là bạn passive nhầm cổng nối router.</details>

### Nhiệm vụ 5: Chi nhánh ra Internet

Trên R-HQ, quảng bá default route vào OSPF. Chạy `show ip route` trên R-CN1 và R-CN2. Từ PC-CN1 và PC-CN2 ping `203.0.113.1`. Copy tất cả vào `default-ospf.txt`.

### Nhiệm vụ 6: Xác thực MD5 (làm hỏng rồi sửa)

Gom mọi output vào `md5.txt`, có dòng tiêu đề cho từng bước:

1. Chỉ trên **R-HQ** G0/0: bật xác thực MD5 theo bảng. Chờ 40 giây, `show ip ospf neighbor` trên R-HQ.
2. Trên **R-CN1** G0/0: bật MD5 nhưng **cố ý gõ sai** mật khẩu thành `SaoMai@0spf1` (số 0 thay chữ O). Chờ 40 giây, `show ip ospf neighbor` trên R-CN1.
3. Sửa mật khẩu đúng trên R-CN1 (xoá khoá sai bằng `no ip ospf message-digest-key 1`, gõ lại). Chờ `FULL`, chạy `show ip ospf neighbor` trên R-CN1 và `show ip ospf interface g0/0` trên R-HQ.

<details><summary>💡 Gợi ý</summary>Mỗi cổng cần hai lệnh: một lệnh bật kiểu xác thực message-digest, một lệnh đặt khoá số 1 với mật khẩu.</details>

### Nhiệm vụ 7: Lưu cấu hình

Lưu cấu hình ba router. Copy `show running-config` vào `HQ-run.txt`, `CN1-run.txt`, `CN2-run.txt`.

### Nhiệm vụ 8: Trả lời câu hỏi

Tạo `bai-lam/c4-b4/cau-hoi.md`:

1. Theo `dr-bdr.txt`: trên dây R-HQ ↔ R-CN1, ai là DR, ai là BDR? Vì sao R-CN1 có RID cao hơn mà không làm DR? Nếu chỉ đặt priority mà không khởi động lại tiến trình thì sao?
2. Vì sao trên dây R-HQ ↔ R-CN2 không có BDR?
3. Tính tay cost hai đường từ R-CN1 tới `10.10.1.1` sau nhiệm vụ 3, so với `cost.txt`. Vì sao phải đặt cost ở **cả hai đầu** dây?
4. Sau nhiệm vụ 4, mạng `172.16.1.0/24` còn trong bảng định tuyến của R-HQ không? Kẻ cắm laptop nói OSPF vào SW-CN1 giờ làm được gì?
5. Tuyến `O*E2` nghĩa là gì? Nếu dây R-HQ ↔ R-ISP đứt (R-HQ mất default static), tuyến đó trên chi nhánh ra sao?
6. Xác thực MD5 chống được điều gì? Nó có **mã hoá** nội dung gói OSPF không?

## 🏆 Thử thách thêm (không chấm điểm)

1. Đặt `ip ospf network point-to-point` ở hai đầu dây R-CN1 ↔ R-CN2. Cột State của neighbor đổi ra sao? (Packet Tracer báo `Invalid input` thì bỏ qua.)
2. HSRP: thêm router `R-HQ2` và một switch cho LAN thật của trụ sở, cấu hình `standby 1 ip ...` trên hai router, tắt router active và xem PC còn ping ra được không.
3. Dùng `passive-interface default` trên R-CN1 rồi mở lại đúng hai cổng nối router.

## 📤 Nộp bài

Trong `bai-lam/c4-b4/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer |
| `dr-bdr.txt` | Neighbor của R-HQ và R-CN2 sau khi chỉnh priority |
| `cost.txt` | Cost, bảng định tuyến R-CN1, tracert |
| `passive.txt` | `show ip protocols`, neighbor của R-CN1 |
| `default-ospf.txt` | Bảng định tuyến chi nhánh và ping Internet |
| `md5.txt` | Ba bước xác thực |
| `HQ-run.txt`, `CN1-run.txt`, `CN2-run.txt` | Cấu hình cuối |
| `cau-hoi.md` | Trả lời 6 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Có `router-id` 1.1.1.1, 2.2.2.2, 3.3.3.3 và các RID này hiện đúng ở cột Neighbor ID | `*-run.txt`, `dr-bdr.txt` | 10 |
| 2 | R-HQ thấy `2.2.2.2 ... FULL/BDR` trên G0/0 và `3.3.3.3 0 FULL/DROTHER` trên G0/1; R-CN2 thấy 1.1.1.1 là `FULL/DR`; cấu hình có priority 100 (R-HQ G0/0) và 0 (R-CN2 G0/0) | `dr-bdr.txt`, `*-run.txt` | 15 |
| 3 | Cả ba router có `auto-cost reference-bandwidth 1000`; G0/0 của R-HQ và R-CN1 có `ip ospf cost 50` | `*-run.txt` | 10 |
| 4 | `Cost: 50` trên G0/0 của R-CN1; tuyến tới 10.10.1.x `via 10.255.255.10` metric 3; tracert đi qua 10.255.255.10 | `cost.txt` | 10 |
| 5 | Passive đúng ba cổng (R-HQ Lo1, R-CN1 G0/1, R-CN2 G0/1), R-CN1 vẫn 2 neighbor `FULL` | `passive.txt`, `*-run.txt` | 10 |
| 6 | R-HQ có `default-information originate`; R-CN1 và R-CN2 có `O*E2 0.0.0.0/0`; hai PC ping được 203.0.113.1 | `default-ospf.txt`, `HQ-run.txt` | 15 |
| 7 | Bước 1 và 2 mất neighbor giữa 1.1.1.1 và 2.2.2.2; bước 3 trở lại `FULL`; R-HQ G0/0 hiện `Message digest authentication enabled` | `md5.txt` | 15 |
| 8 | Câu 1–3: R-HQ là DR nhờ priority 100 (priority xét trước RID), phải khởi động lại tiến trình vì bầu cử không giành lại; priority 0 không được làm DR/BDR nên chỉ còn DR; đi thẳng 51, đi vòng 3, cost tính theo chiều ra nên đặt một đầu thì hai chiều đi khác nhau | `cau-hoi.md` | 10 |
| 9 | Câu 4–6: mạng vẫn được quảng bá; laptop lạ không thành neighbor nên không bơm tuyến giả được; E2 = tuyến ngoài OSPF, mất default thì tuyến O*E2 biến mất; MD5 xác thực hàng xóm, chống router giả và tuyến giả, **không** mã hoá | `cau-hoi.md` | 5 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. DR/BDR và "không giành lại" là câu bẫy quen thuộc của đề CCNA: nếu bạn phải mở gợi ý 2 ở nhiệm vụ 2, ghi lại.
