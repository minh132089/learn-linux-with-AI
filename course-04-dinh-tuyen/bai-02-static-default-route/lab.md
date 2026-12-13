# Lab c4-b2 · Ba chi nhánh, một đường dự phòng

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** · Nộp bài vào `bai-lam/c4-b2/`

> **Tình huống:** *Sao Mai* có thêm **chi nhánh 2** và một đường Internet thuê của nhà mạng (R-ISP). Sếp muốn: mọi LAN nói chuyện được với nhau và ra được Internet. Đường nối hai chi nhánh với nhau (R-CN1 ↔ R-CN2) chỉ dùng **dự phòng**: khi cáp trụ sở ↔ chi nhánh 1 bị đào đứt (chuyện đã xảy ra năm ngoái), chi nhánh 1 phải tự vòng qua chi nhánh 2 mà không ai phải gõ lệnh.

## Sơ đồ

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
         SW-CN1 ── PC-CN1 .10      SW-CN2 ── PC-CN2 .10
          172.16.1.0/24              172.16.2.0/24
```

| Thiết bị | Cổng | IPv4 | Mask | Gateway |
|---|---|---|---|---|
| R-ISP (2911) | G0/0 | 198.51.100.1 | 255.255.255.248 | |
| R-ISP | Loopback0 | 203.0.113.1 | 255.255.255.0 | |
| R-HQ (2911) | G0/0 | 10.255.255.1 | 255.255.255.252 | |
| R-HQ | G0/1 | 10.255.255.5 | 255.255.255.252 | |
| R-HQ | G0/2 | 198.51.100.2 | 255.255.255.248 | |
| R-HQ | Loopback1 | 10.10.1.1 | 255.255.255.0 | |
| R-CN1 (2911) | G0/0 | 10.255.255.2 | 255.255.255.252 | |
| R-CN1 | G0/1 | 172.16.1.1 | 255.255.255.0 | |
| R-CN1 | G0/2 | 10.255.255.9 | 255.255.255.252 | |
| R-CN2 (2911) | G0/0 | 10.255.255.6 | 255.255.255.252 | |
| R-CN2 | G0/1 | 172.16.2.1 | 255.255.255.0 | |
| R-CN2 | G0/2 | 10.255.255.10 | 255.255.255.252 | |
| PC-CN1 | | 172.16.1.10 | 255.255.255.0 | 172.16.1.1 |
| PC-CN2 | | 172.16.2.10 | 255.255.255.0 | 172.16.2.1 |

> ISP cấp cho Sao Mai khối `198.51.100.0/29`: `.1` là ISP, `.2` là R-HQ, `.3`–`.6` để dành.

## Yêu cầu định tuyến

| Router | Phải có |
|---|---|
| R-HQ | Tuyến tới 172.16.1.0/24 và 172.16.2.0/24 theo **đường trực tiếp**; default ra R-ISP; với mỗi LAN chi nhánh, một floating static **AD 200** đi đường vòng qua chi nhánh kia |
| R-CN1 | Default về R-HQ; tuyến tới 172.16.2.0/24 qua R-CN2; floating default **AD 200** qua R-CN2 |
| R-CN2 | Đối xứng với R-CN1: default về R-HQ, tuyến tới 172.16.1.0/24 qua R-CN1, floating default AD 200 qua R-CN1 |
| R-ISP | Đúng **hai** tuyến tổng hợp về R-HQ: `10.0.0.0/8` và `172.16.0.0/16` |

Chỉ dùng kiểu **next-hop**. Không dùng OSPF ở bài này.

## Chuẩn bị

Mở `bai-lam/c4-b1/mang.pkt`, **Save As** thành `bai-lam/c4-b2/mang.pkt`. Thêm R-CN2, SW-CN2, PC-CN2, R-ISP và nối theo sơ đồ. Tuyến `172.16.1.0/24` đã gõ ở nhiệm vụ 5 của c4-b1 vẫn dùng được.

## Nhiệm vụ

### Nhiệm vụ 1: Dựng mạng

Dựng đủ thiết bị, đặt tên, IP theo bảng, `description` cho mọi cổng router. Chụp sơ đồ khi mọi dây xanh, lưu `so-do.png`. Chạy `show ip interface brief` trên **bốn** router, gom vào một file `ip-int-br.txt` (mỗi phần có dòng tiêu đề tên router).

### Nhiệm vụ 2: Tuyến chính

Gõ các tuyến **chính** (AD mặc định) trên R-HQ, R-CN1, R-CN2 và hai tuyến tổng hợp trên R-ISP. Chưa gõ floating.

<details><summary>💡 Gợi ý 1</summary>Trước khi gõ, vẽ mũi tên trên giấy cho gói PC-CN1 → 203.0.113.1 <b>và</b> gói trả lời 203.0.113.1 → PC-CN1. Mỗi router trên đường về cần một dòng nào?</details>
<details><summary>💡 Gợi ý 2</summary>R-CN1 không cần tuyến riêng tới <code>10.10.1.0/24</code>: default đã lo. Nhưng tuyến tới <code>172.16.2.0/24</code> thì cần, vì đường tốt nhất là đi thẳng sang R-CN2.</details>

### Nhiệm vụ 3: Kiểm tra lúc bình thường

1. Từ PC-CN1 ping `10.10.1.1`, `172.16.2.10`, `203.0.113.1`. Từ PC-CN2 ping `10.10.1.1`, `172.16.1.10`, `203.0.113.1`. Copy cả sáu vào `ping.txt`.
2. Từ PC-CN1: `tracert 203.0.113.1` → `tracert-truoc.txt`.
3. `show ip route` của R-HQ và R-CN1 → `route-truoc.txt`.

### Nhiệm vụ 4: Đường dự phòng

Gõ các floating static (AD 200) theo bảng yêu cầu. Trên **bốn** router chạy `show running-config | include ip route`, gom vào `ip-route-run.txt` (có tiêu đề từng router). Chạy lại `show ip route` trên R-CN1: tuyến AD 200 có trong bảng không?

<details><summary>💡 Gợi ý</summary>Lệnh floating giống hệt lệnh chính, chỉ khác next-hop và thêm số <code>200</code> ở cuối.</details>

### Nhiệm vụ 5: Đào đứt cáp

1. Xoá dây giữa R-HQ G0/0 và R-CN1 G0/0 (hoặc `shutdown` cổng G0/0 của R-CN1).
2. `show ip route` của R-CN1 và R-HQ → `route-sau.txt`.
3. Từ PC-CN1: ping `10.10.1.1`, ping `203.0.113.1`, rồi `tracert 203.0.113.1`. Copy vào `tracert-sau.txt`.
4. Nối lại dây (hoặc `no shutdown`), kiểm tra tuyến chính đã quay về.

<details><summary>💡 Gợi ý</summary>Ping lỗi vài gói đầu ngay sau khi đứt dây là bình thường: router cần một chút để đổi bảng và hỏi ARP next-hop mới. Ping lại.</details>

### Nhiệm vụ 6: Tìm lỗi tuyến về

1. Trên R-ISP, **xoá** tuyến `172.16.0.0/16` (dùng `no`).
2. Từ PC-CN1 ping `203.0.113.1`. Trên R-CN1 ping `203.0.113.1`. Hai kết quả khác nhau thế nào?
3. Gõ lại tuyến đã xoá, ping lại từ PC-CN1.

Copy cả ba bước vào `loi-tuyen-ve.txt`.

### Nhiệm vụ 7: Trả lời câu hỏi

Tạo `bai-lam/c4-b2/cau-hoi.md`:

1. Vì sao R-CN1 cần tuyến riêng tới `172.16.2.0/24` nhưng không cần tuyến riêng tới `10.10.1.0/24`?
2. Theo `ip-route-run.txt` và `route-truoc.txt`: tuyến AD 200 nằm ở đâu, không nằm ở đâu, vì sao?
3. Nếu R-HQ **không** có floating tới `172.16.1.0/24`, ở nhiệm vụ 5 PC-CN1 ping `203.0.113.1` ra sao? Giải thích bằng tuyến đi và tuyến về.
4. Nhiệm vụ 6: vì sao R-CN1 ping được `203.0.113.1` còn PC-CN1 thì không? (Gợi ý: IP nguồn của gói do router tự gửi là gì?)
5. Vì sao dùng tuyến tổng hợp trên R-ISP tốt hơn liệt kê từng mạng? Tuyến `10.0.0.0/8` có rủi ro gì nếu sau này có mạng `10.x` không thuộc Sao Mai?
6. Floating static chỉ chuyển khi cổng down. Kể một tình huống đường chính "dây vẫn sáng mà không đi được", chi nhánh 1 sẽ ra sao?

## 🏆 Thử thách thêm (không chấm điểm)

1. Viết lại tuyến chính của R-CN1 tới `172.16.2.0/24` theo kiểu đầy đủ (cổng + next-hop). Bảng hiện khác gì?
2. Cố ý cho R-CN1 và R-CN2 trỏ default vào nhau (xoá default về R-HQ trên cả hai), rồi `tracert 203.0.113.1`. Bạn thấy vòng lặp thế nào? Sửa lại như cũ.

## 📤 Nộp bài

Trong `bai-lam/c4-b2/`:

| File | Nội dung |
|---|---|
| `mang.pkt`, `so-do.png` | File Packet Tracer (đã nối lại dây) và ảnh sơ đồ |
| `ip-int-br.txt` | `show ip interface brief` của 4 router |
| `ping.txt`, `tracert-truoc.txt`, `route-truoc.txt` | Kiểm tra lúc bình thường |
| `ip-route-run.txt` | `show running-config \| include ip route` của 4 router |
| `route-sau.txt`, `tracert-sau.txt` | Bảng định tuyến và tracert khi đứt dây |
| `loi-tuyen-ve.txt` | Nhiệm vụ 6 |
| `cau-hoi.md` | Trả lời 6 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Đủ 4 router, 2 switch, 2 PC đúng tên, dây xanh | `so-do.png` | 5 |
| 2 | Mọi cổng router đúng IP theo bảng, `up / up` | `ip-int-br.txt` | 10 |
| 3 | R-HQ, R-CN1, R-CN2 có đủ tuyến chính và floating AD 200 đúng next-hop theo bảng yêu cầu; R-ISP có đúng `10.0.0.0/8` và `172.16.0.0/16` via `198.51.100.2` | `ip-route-run.txt` | 20 |
| 4 | Lúc bình thường: R-CN1 có `S* 0.0.0.0/0 [1/0] via 10.255.255.1`, R-HQ có `S 172.16.1.0/24 [1/0] via 10.255.255.2`, không dòng nào `[200/0]` | `route-truoc.txt` | 10 |
| 5 | Sáu lần ping đều có `Reply` (cho phép mất gói đầu) | `ping.txt` | 15 |
| 6 | Tracert 3 chặng: 172.16.1.1 → 10.255.255.1 → 203.0.113.1 | `tracert-truoc.txt` | 5 |
| 7 | Khi đứt dây: R-CN1 có `S* ... [200/0] via 10.255.255.10`, R-HQ có `S 172.16.1.0/24 [200/0] via 10.255.255.6`; ping vẫn thông; tracert đi 172.16.1.1 → 10.255.255.10 → 10.255.255.5 → 203.0.113.1 | `route-sau.txt`, `tracert-sau.txt` | 15 |
| 8 | Khi thiếu tuyến về: PC-CN1 `Request timed out`, R-CN1 ping thành công; sau khi gõ lại, PC-CN1 thành công | `loi-tuyen-ve.txt` | 10 |
| 9 | Câu 1–3: default đã bao mạng trụ sở và Internet, còn CN2 cần đường thẳng tốt hơn; AD 200 chỉ có trong running-config vì tuyến AD 1 cùng prefix đang thắng; thiếu floating trên R-HQ thì gói đi được nhưng trả lời quay về dây đứt nên timeout | `cau-hoi.md` | 5 |
| 10 | Câu 4–6: router gửi bằng IP cổng `10.255.255.2` thuộc `10.0.0.0/8` nên có đường về; tổng hợp gọn, ít lỗi, nhưng /8 có thể hút cả mạng không phải của mình; ví dụ router bên kia treo hoặc lỗi giữa đường mà cổng vẫn up → tuyến chính không rời bảng, chi nhánh mất kết nối | `cau-hoi.md` | 5 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Giữ file `mang.pkt` của bài này: c4-b3 và c4-b5 đều mở lại nó.
