# Course 4 · Định tuyến (Routing)

> Course thứ tư của giáo trình **Mạng máy tính cho Cybersecurity & CCNA**. Tổng thời lượng: **~14 giờ** (5 bài, mỗi bài có một lab trong Packet Tracer, và 1 bài kiểm tra tổng hợp).

## 🎯 Mục tiêu của course

Học xong course này, bạn có thể:

- Đọc `show ip route`: mã nguồn tuyến, AD, metric, gateway of last resort, và đoán đúng gói sẽ đi đâu theo **longest prefix match**.
- Viết static route, default route và **floating static** làm đường dự phòng; luôn nhớ **tuyến về**.
- Chạy **OSPF đơn vùng** cho ba router, đọc trạng thái neighbor, sửa lỗi sai area, sai wildcard.
- Tinh chỉnh OSPF: router ID, DR/BDR, cost, `passive-interface`, quảng bá default route, xác thực MD5.
- Định tuyến IPv6 tĩnh và xử lý sự cố định tuyến theo một quy trình có ghi chép.

## 🗺️ Mạng xuyên suốt course

*Sao Mai* giờ có **trụ sở** (R-HQ), **chi nhánh 1** (R-CN1), **chi nhánh 2** (R-CN2) và đường Internet qua **R-ISP**. Router `2911` chỉ có 3 cổng Gigabit, nên LAN của trụ sở được giả bằng cổng **Loopback1** (cổng ảo luôn `up`).

```text
                      R-ISP   Lo0 203.0.113.1/24 ("Internet")
                        │ G0/0 .1
                        │ 198.51.100.0/29
                        │ G0/2 .2
                      R-HQ    Lo1 10.10.1.1/24 (LAN tru so)
             G0/0 .1  ╱        ╲  G0/1 .5
     10.255.255.0/30 ╱          ╲ 10.255.255.4/30
             G0/0 .2╱            ╲G0/0 .6
                R-CN1 ─────────── R-CN2
                G0/2 .9  10.255.255.8/30  .10 G0/2
                G0/1 .1                   G0/1 .1
          172.16.1.0/24              172.16.2.0/24
             PC-CN1 .10                 PC-CN2 .10
```

## 📚 Danh sách bài học

| # | Bài | Mã | Thời lượng | Kỹ năng chính | Học | Lab |
|---|---|---|---|---|---|---|
| 1 | Router và bảng định tuyến | `c4-b1` | ~2 giờ | show ip route, connected/local, longest match, AD, metric | [bai-hoc](bai-01-bang-dinh-tuyen/bai-hoc.md) | [lab](bai-01-bang-dinh-tuyen/lab.md) |
| 2 | Static route và default route | `c4-b2` | ~2,5 giờ | ip route, default route, floating static | [bai-hoc](bai-02-static-default-route/bai-hoc.md) | [lab](bai-02-static-default-route/lab.md) |
| 3 | OSPF đơn vùng | `c4-b3` | ~2,5 giờ | router ospf, network, neighbor, show ip ospf neighbor | [bai-hoc](bai-03-ospf-don-vung/bai-hoc.md) | [lab](bai-03-ospf-don-vung/lab.md) |
| 4 | OSPF: DR/BDR, cost và passive-interface | `c4-b4` | ~2,5 giờ | router-id, priority, cost, passive-interface, default route | [bai-hoc](bai-04-ospf-nang-cao/bai-hoc.md) | [lab](bai-04-ospf-nang-cao/lab.md) |
| 5 | Định tuyến IPv6 và xử lý sự cố | `c4-b5` | ~2,5 giờ | ipv6 unicast-routing, ipv6 route, quy trình xử lý sự cố | [bai-hoc](bai-05-ipv6-va-xu-ly-su-co/bai-hoc.md) | [lab](bai-05-ipv6-va-xu-ly-su-co/lab.md) |

Học **theo thứ tự**: lab c4-b2 dựng mạng ở trên; c4-b3 và c4-b4 mở lại file `.pkt` của bài ngay trước; c4-b5 mở lại file static của c4-b2.

> Cần nền: chia subnet `/30`, tổng hợp tuyến (Course 2), router và `show ip route` cơ bản (c1-b5), `ping`, `tracert` (c1-b6).

## 🚀 Cách bắt đầu

Với mỗi bài:

1. Đọc `bai-hoc.md`, mở Packet Tracer làm theo ví dụ (đừng chỉ đọc).
2. Làm `lab.md` cạnh bài học. Kẹt thì mở **💡 Gợi ý** từng nấc, hoặc hỏi AI kèm output `show ...`.
3. Lưu bằng chứng vào `bai-lam/<mã bài>/` theo mục **📤 Nộp bài** cuối lab. Mẹo copy output: [bai-lam/README.md](../bai-lam/README.md). Output dài thì gõ `terminal length 0` trước.
4. Mở Antigravity tại thư mục giáo trình, dán **Lời nhắc 1** trong [PROMPT-ANTIGRAVITY.md](../PROMPT-ANTIGRAVITY.md). Lab thường cần **100%**: chưa đạt thì sửa và nộp lại.
5. Trả lời AI: độ khó (1–5), mức tự tin (1–5), giờ học và chỗ vướng.

> 💡 Định tuyến là phần "nghĩ bằng sơ đồ". Trước khi gõ lệnh, vẽ ra giấy: gói đi đường nào, và **gói trả lời về đường nào**.

## 🧪 Kiểm tra tổng hợp (`c4-kt`, ~2 giờ)

Học xong 5 bài thì làm bài kiểm tra tổng hợp trước khi đánh giá course:

1. Ôn nhanh: [kiem-tra-tong-hop/bai-hoc.md](kiem-tra-tong-hop/bai-hoc.md), bản đồ kiến thức và câu hỏi tự kiểm tra.
2. Làm lab: [kiem-tra-tong-hop/lab.md](kiem-tra-tong-hop/lab.md). Lần đầu đừng mở lại bài học, chỉ dùng `?` trong CLI.
3. Đạt từ **80%** là qua course. Mỗi tiêu chí ghi mã bài, tiêu chí nào chưa đạt thì ôn lại đúng bài đó.

## ✅ Khi xong course

1. Kiểm tra 6 dòng `c4-b1` → `c4-kt` trong Excel đã là **✅ Xong**, có điểm lab và ghi chú chỗ vướng.
2. Mở **Claude Code** tại thư mục giáo trình và gõ:

   ```text
   /danh-gia-course 4
   ```

3. AI đọc tiến độ, kết quả chấm và ghi chú của bạn, rồi chỉ ra điểm mạnh, chỗ cần ôn và cách học Course 5 hiệu quả hơn.

➡️ **Course tiếp theo:** [Course 5 · Dịch vụ IP & ACL](../course-05-dich-vu-ip-acl/README.md)
