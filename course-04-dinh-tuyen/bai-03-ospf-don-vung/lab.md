# Lab c4-b3 · Để router tự tìm đường

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** · Nộp bài vào `bai-lam/c4-b3/`

> **Tình huống:** Mạng static của c4-b2 chạy tốt, nhưng *Sao Mai* sắp mở thêm phòng ban: mỗi mạng mới là cả chục dòng `ip route` trên mọi router, quên một dòng là mất tuyến về. Sếp đồng ý chuyển ba router nội bộ sang **OSPF**. Đường ra Internet vẫn giữ static trên R-HQ. Đồng nghiệp mới vào nghề sẽ cấu hình R-CN2 theo kiểu `ip ospf` trên cổng; bạn làm R-HQ, R-CN1 theo kiểu `network`, rồi chứng minh hai kiểu sống chung được.

## Sơ đồ

Giữ nguyên mạng của lab c4-b2 (cùng sơ đồ, cùng địa chỉ):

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

## Yêu cầu OSPF

| Router | Cách bật | Cổng chạy OSPF (area 0) | Không chạy OSPF |
|---|---|---|---|
| R-HQ | `router ospf 1` + `network` | G0/0, G0/1, Loopback1 | G0/2 (ra ISP) |
| R-CN1 | `router ospf 1` + `network` | G0/0, G0/1, G0/2 | |
| R-CN2 | `ip ospf 1 area 0` trên từng cổng | G0/0, G0/1, G0/2 | |

Không gõ `router-id` ở bài này: để router tự chọn.

## Chuẩn bị

Mở `bai-lam/c4-b2/mang.pkt`, **Save As** thành `bai-lam/c4-b3/mang.pkt`. Kiểm tra mọi dây xanh.

## Nhiệm vụ

### Nhiệm vụ 1: Dọn static

Trên R-HQ, R-CN1, R-CN2: xoá **mọi** tuyến tĩnh (cả tuyến chính lẫn floating AD 200), **trừ** default route của R-HQ ra R-ISP. Không đụng vào R-ISP. Chạy `show running-config | include ip route` trên ba router, gom vào `static-con-lai.txt`.

Kiểm tra nhanh: PC-CN1 ping `10.10.1.1` giờ phải **lỗi**. Đúng như vậy mới làm tiếp.

<details><summary>💡 Gợi ý</summary>Copy từng dòng trong output <code>show running-config | include ip route</code>, thêm <code>no</code> phía trước, dán vào chế độ config.</details>

### Nhiệm vụ 2: OSPF trên R-HQ và R-CN1

Bật OSPF trên R-HQ và R-CN1 theo bảng yêu cầu, dùng `network` với wildcard đúng cho từng mạng. Chạy `show ip protocols` trên cả hai, gom vào `protocols.txt`.

<details><summary>💡 Gợi ý 1</summary>Mỗi mạng nối với router là một dòng <code>network</code>. <code>/30</code> có wildcard <code>0.0.0.3</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Mạng <code>198.51.100.0/29</code> của R-HQ không được có dòng <code>network</code> nào khớp. Kiểm tra lại dòng "Routing for Networks" của <code>show ip protocols</code>.</details>

### Nhiệm vụ 3: OSPF trên R-CN2, kiểu mới

Trên R-CN2, bật OSPF bằng lệnh `ip ospf 1 area 0` dưới **từng** cổng. Copy `show running-config` của R-CN2 vào `CN2-run.txt`.

> Nếu Packet Tracer báo `Invalid input` với `ip ospf 1 area 0`, dùng `router ospf 1` + `network` như R-CN1 và ghi một dòng chú thích ở đầu `CN2-run.txt`.

### Nhiệm vụ 4: Hàng xóm và bảng định tuyến

1. `show ip ospf neighbor` trên **ba** router → `ospf-neighbor.txt` (có tiêu đề từng router).
2. `show ip route ospf` trên R-CN1 và R-CN2 → `route-ospf.txt`.

<details><summary>💡 Gợi ý</summary>Neighbor mất vài chục giây mới lên <code>FULL</code>. Router nào thiếu hàng xóm: so area, wildcard, và xem cổng đó đã thật sự chạy OSPF chưa bằng <code>show ip ospf interface &lt;cổng&gt;</code>.</details>

### Nhiệm vụ 5: Kiểm tra kết nối

Ping và copy vào `ping.txt`:

- PC-CN1 → `10.10.1.1`, `172.16.2.10`
- PC-CN2 → `10.10.1.1`, `172.16.1.10`
- PC-CN1 → `203.0.113.1` (ghi lại kết quả, đúng hay sai cũng chép)

### Nhiệm vụ 6: Đứt cáp, OSPF tự vòng

1. Xoá dây R-HQ G0/0 ↔ R-CN1 G0/0. Chờ khoảng 10 giây.
2. `show ip route ospf` trên R-CN1, rồi từ PC-CN1 `tracert 10.10.1.1`. Copy vào `doi-duong.txt`.
3. Nối lại dây, chờ neighbor `FULL` trở lại.

### Nhiệm vụ 7: Hai lỗi cố ý

Làm lần lượt, lỗi nào sửa xong mới sang lỗi sau. Gom mọi output vào `loi-ospf.txt`, có dòng tiêu đề cho từng bước.

1. **Sai area:** trên R-CN2, đổi cổng G0/0 sang `ip ospf 1 area 1`. Chờ 40 giây. Chạy `show ip ospf neighbor` trên R-HQ và R-CN2. Từ PC-CN2 ping `10.10.1.1` và `tracert 10.10.1.1`. Sửa lại area 0, chờ `FULL`.
2. **Sai wildcard:** trên R-HQ, xoá dòng `network` của mạng `10.255.255.4/30` và gõ `network 10.255.255.4 0.0.0.0 area 0`. Chạy `show ip protocols` và `show ip ospf neighbor` trên R-HQ. Sửa lại cho đúng, chờ `FULL`, chạy lại `show ip ospf neighbor`.

### Nhiệm vụ 8: Trả lời câu hỏi

Tạo `bai-lam/c4-b3/cau-hoi.md`:

1. Theo `ospf-neighbor.txt`, RID của từng router là gì? Giải thích theo quy tắc chọn RID. Vì sao RID của R-HQ không phải `198.51.100.2`?
2. Ở nhiệm vụ 5, vì sao PC-CN1 không ping được `203.0.113.1` dù R-HQ có default route ra ISP?
3. Trong `route-ospf.txt` của R-CN1, mạng nào có **hai** dòng `via`? Vì sao, cost bao nhiêu?
4. Lỗi sai area: R-HQ và R-CN2 không còn là neighbor, vậy mà PC-CN2 vẫn ping được `10.10.1.1`. Gói đi đường nào (dựa vào tracert)? Điều đó nói gì về OSPF so với static?
5. Lỗi sai wildcard: vì sao `network 10.255.255.4 0.0.0.0` không bật OSPF trên G0/1? Nếu muốn khớp **đúng một cổng** G0/1, viết dòng `network` thế nào?
6. Kẻ xấu cắm laptop chạy phần mềm định tuyến (nói được OSPF) vào SW-CN1. Với cấu hình hiện tại, R-CN1 có gửi hello ra G0/1 không? Kẻ đó có thể làm gì?

## 🏆 Thử thách thêm (không chấm điểm)

1. `show ip ospf interface g0/0` trên R-HQ: tìm dòng cost, `Hello 10, Dead 40`, và trạng thái DR/BDR.
2. Trên R-CN1, đổi hello interval của G0/2 thành 5 (`ip ospf hello-interval 5`). Neighbor với R-CN2 ra sao? Đổi lại 10.

## 📤 Nộp bài

Trong `bai-lam/c4-b3/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer (đã sửa hết lỗi, dây đã nối lại) |
| `static-con-lai.txt` | Tuyến tĩnh còn lại trên 3 router |
| `protocols.txt` | `show ip protocols` của R-HQ và R-CN1 |
| `CN2-run.txt` | `show running-config` của R-CN2 |
| `ospf-neighbor.txt`, `route-ospf.txt` | Neighbor và tuyến OSPF |
| `ping.txt` | Nhiệm vụ 5 |
| `doi-duong.txt` | Bảng định tuyến và tracert khi đứt cáp |
| `loi-ospf.txt` | Hai lỗi cố ý và sau khi sửa |
| `cau-hoi.md` | Trả lời 6 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Chỉ còn `ip route 0.0.0.0 0.0.0.0 198.51.100.1` trên R-HQ; R-CN1, R-CN2 không còn tuyến tĩnh | `static-con-lai.txt` | 5 |
| 2 | R-HQ có `network` cho 10.255.255.0, 10.255.255.4 (wildcard `0.0.0.3`) và 10.10.1.0 (`0.0.0.255`), area 0, không có mạng 198.51.100.0; R-CN1 có đủ 3 mạng đúng wildcard | `protocols.txt` | 15 |
| 3 | R-CN2 có `ip ospf 1 area 0` dưới G0/0, G0/1, G0/2 (hoặc 3 dòng `network` đúng nếu có ghi chú PT không hỗ trợ) | `CN2-run.txt` | 10 |
| 4 | Mỗi router có 2 neighbor `FULL`; RID lần lượt 10.10.1.1, 172.16.1.1, 172.16.2.1 | `ospf-neighbor.txt` | 15 |
| 5 | R-CN1 có tuyến `O` tới 10.10.1.1 (hoặc 10.10.1.0/24) và 172.16.2.0/24; R-CN2 có `O` tới 10.10.1.x và 172.16.1.0/24 | `route-ospf.txt` | 10 |
| 6 | 4 ping nội bộ thành công; ping 203.0.113.1 từ PC-CN1 thất bại | `ping.txt` | 10 |
| 7 | Khi đứt cáp: tuyến tới 10.10.1.x đi `via 10.255.255.10` với cost 3; tracert qua 172.16.1.1 → 10.255.255.10 → 10.10.1.1 | `doi-duong.txt` | 10 |
| 8 | Sai area: R-HQ thiếu neighbor R-CN2, PC-CN2 vẫn ping được; sai wildcard: `show ip protocols` hiện `10.255.255.4 0.0.0.0`, mất neighbor 172.16.2.1; sau khi sửa trở lại 2 neighbor `FULL` | `loi-ospf.txt` | 15 |
| 9 | Câu 1–3: RID = IP loopback (R-HQ) hoặc IP vật lý lớn nhất (CN1, CN2), loopback được ưu tiên dù nhỏ hơn; default static không tự vào OSPF nên chi nhánh không biết đường ra Internet; 10.255.255.4/30 có hai đường cost 2 bằng nhau (qua R-HQ và qua R-CN2) | `cau-hoi.md` | 5 |
| 10 | Câu 4–6: gói vòng qua R-CN1 (OSPF tự tìm đường khác, static thì không); `0.0.0.0` chỉ khớp IP `.4` không cổng nào có, đúng là `network 10.255.255.5 0.0.0.0 area 0`; R-CN1 gửi hello ra LAN nên laptop lạ thành neighbor được và quảng bá tuyến giả để hút lưu lượng | `cau-hoi.md` | 5 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Câu 6 là lý do của `passive-interface` ở bài c4-b4: nhớ mang câu trả lời của bạn sang bài sau.
