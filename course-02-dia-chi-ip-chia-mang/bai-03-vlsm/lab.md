# Lab c2-b3 · Kế hoạch địa chỉ trụ sở 10.10.8.0/24

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** + vài lệnh trên **Kali** · Nộp bài vào `bai-lam/c2-b3/`

> **Tình huống:** Trụ sở Sao Mai dọn sang toà nhà mới và nhận khối `10.10.8.0/24`. Nhu cầu không đều: Kinh doanh 100 thiết bị, Kế toán 50, IT 25, phòng máy chủ 10, cộng **hai đường nối router** (R-HQ ↔ R-Bien ra Internet, R-HQ ↔ R-Kho ở kho hàng). Người tiền nhiệm để lại một bản nháp, nhưng IT đã báo "cấu hình theo bản nháp thì router không cho". Bạn lập lại kế hoạch VLSM, soát bản nháp, rồi dựng phần của R-HQ để chứng minh kế hoạch chạy được.

## Sơ đồ

```text
  PC-KD ── SW-KinhDoanh ── G0/0 ┐
                                [R-HQ] G0/2 ──────── G0/0 [R-Bien]
  PC-KT ── SW-KeToan ──── G0/1 ┘        (đường nối 1)
```

| Thiết bị | Cổng | IPv4 | Default gateway |
|---|---|---|---|
| R-HQ (2911) | G0/0 | host đầu của mạng **Kinh doanh** | |
| R-HQ | G0/1 | host đầu của mạng **Kế toán** | |
| R-HQ | G0/2 | host đầu của **đường nối 1** | |
| R-Bien (2911) | G0/0 | host thứ hai của đường nối 1 | |
| PC-KD | | host thứ 50 của Kinh doanh | gateway của mạng |
| PC-KT | | host thứ 20 của Kế toán | gateway của mạng |

Mạng IT, phòng máy chủ và đường nối 2 chỉ lập trên giấy (R-HQ hết cổng). Mọi con số do bạn tính.

## Chuẩn bị

Tạo file Packet Tracer mới, lưu `bai-lam/c2-b3/mang.pkt`. Phần kế hoạch làm trên giấy trước.

## Nhiệm vụ

### Nhiệm vụ 1: Lập kế hoạch VLSM

Tạo `bai-lam/c2-b3/bang-vlsm.md`, mục **Kế hoạch**, kẻ bảng theo đúng thứ tự cấp phát:

| Thứ tự | Mạng | Nhu cầu | Prefix | Mask | Địa chỉ mạng | Host đầu – cuối | Broadcast | Gateway |
|---|---|---|---|---|---|---|---|---|

Sáu dòng: Kinh doanh, Kế toán, IT, Máy chủ, Đường nối 1, Đường nối 2. Bắt đầu từ `10.10.8.0`. Cuối bảng ghi **phần còn trống** (địa chỉ/prefix).

<details><summary>💡 Gợi ý 1</summary>Bước 1 là sắp xếp. Mạng 100 host cần mấy bit host? 2^6 − 2 = 62 có đủ không?</details>
<details><summary>💡 Gợi ý 2</summary>Mạng kế tiếp luôn bắt đầu ở (broadcast của mạng trước) + 1. Kiểm lại nó có chia hết cho block size của chính nó không.</details>

### Nhiệm vụ 2: Soát bản nháp

Bản nháp của người tiền nhiệm:

| Mạng | Bản nháp |
|---|---|
| Kinh doanh | 10.10.8.0/25 |
| Kế toán | 10.10.8.128/26 |
| IT | 10.10.8.160/27 |
| Máy chủ | 10.10.8.200/28 |
| Đường nối 1 | 10.10.8.240/30 |
| Đường nối 2 | 10.10.8.242/30 |

Bản nháp có **3 dòng sai**. Trong `bang-vlsm.md`, mục **Soát bản nháp**: chỉ ra dòng sai, nói sai kiểu gì (chồng lấn với mạng nào, hay sai ranh giới), và dòng đó đúng ra phải là gì theo kế hoạch của bạn.

### Nhiệm vụ 3: Tự kiểm lại trên Kali

Trên Kali, tạo file kiểm tra:

```bash
cat > kiem_vlsm.py <<'EOF'
import ipaddress, itertools, sys
mang = [ipaddress.ip_network(a) for a in sys.argv[1:]]   # báo lỗi nếu sai ranh giới
for a, b in itertools.combinations(mang, 2):
    if a.overlaps(b):
        print("CHONG LAN:", a, b)
for m in mang:
    print(m, "mask", m.netmask, "bc", m.broadcast_address, "host", m.num_addresses - 2)
EOF
```

Chạy với **6 mạng trong kế hoạch của bạn** (thay `...` bằng các mạng của bạn, cách nhau bằng dấu cách):

```bash
python3 kiem_vlsm.py ... > kali-vlsm.txt 2>&1
```

Chép `kali-vlsm.txt` sang `bai-lam/c2-b3/`. Thấy `CHONG LAN` hoặc `ValueError` thì sửa kế hoạch và chạy lại.

### Nhiệm vụ 4: Dựng R-HQ và thử bản nháp

1. Dựng sơ đồ, đổi tên thiết bị. Trên R-HQ: hostname, G0/0 và G0/1 theo bảng, có `description`, bật cổng.
2. **Thử bản nháp:** vào `interface g0/2`, gõ địa chỉ gateway của mạng IT **theo bản nháp** (`10.10.8.161`, mask của `/27`). Copy lệnh và phản hồi của IOS vào `overlap.txt`.
3. Cấu hình G0/2 đúng theo kế hoạch của bạn (đường nối 1). Lưu cấu hình. Copy `show running-config` vào `R-HQ-run.txt`, `show ip route` vào `R-HQ-route.txt`.

<details><summary>💡 Gợi ý</summary>IOS chỉ so chồng lấn với các cổng đang có địa chỉ. Làm bước 2 <b>sau khi</b> G0/1 đã có IP và đã <code>no shutdown</code>.</details>

### Nhiệm vụ 5: Đường nối và giới hạn của mạng nối trực tiếp

1. Trên R-Bien: hostname, G0/0 theo bảng, bật cổng.
2. Đặt IP cho PC-KD, PC-KT.
3. Kiểm tra và copy **tất cả** vào `ping.txt`:
   - Từ R-HQ: `ping` địa chỉ của R-Bien.
   - Từ PC-KD: ping PC-KT, ping `G0/2` của R-HQ, ping `G0/0` của R-Bien.

Một lần ping trong số đó **sẽ thất bại**. Đó là đúng như dự kiến, đừng sửa: câu 3 hỏi vì sao.

### Nhiệm vụ 6: Trả lời câu hỏi

Tạo `bai-lam/c2-b3/cau-hoi.md`:

1. Vì sao phải cấp mạng lớn trước? Nếu cấp IT (`/27`) ở `10.10.8.0` trước, mạng Kinh doanh `/25` phải bắt đầu ở đâu, phí bao nhiêu địa chỉ?
2. Đường nối dùng `/30`: mấy host? Nếu mỗi đường nối dùng `/24` thì bỏ phí bao nhiêu địa chỉ mỗi đường? `/31` khác `/30` ở đâu?
3. Ping nào ở nhiệm vụ 5 thất bại? Gói đi tới đâu rồi hỏng ở chiều nào? (Gợi ý: R-Bien biết những mạng nào?)
4. Tính summary:
   - a. `172.16.0.0/24`, `172.16.1.0/24`, `172.16.2.0/24`, `172.16.3.0/24`
   - b. `172.16.4.0/24` → `172.16.7.0/24` (4 mạng)
   - c. Một tuyến duy nhất trỏ về **toàn bộ** trụ sở trong lab này
   - d. `172.16.2.0/24` → `172.16.5.0/24` (4 mạng): gộp thành một `/22` được không? Nếu cố gộp thành một prefix thì là gì, nguy hiểm ở đâu?
5. `overlap.txt`: IOS nói gì? Câu đó nghĩa là gì?
6. Phần còn trống của kế hoạch là bao nhiêu địa chỉ? Có đủ cho một mạng camera 5 thiết bị không, prefix nào?

## 🏆 Thử thách thêm (không chấm điểm)

1. Chạy `kiem_vlsm.py` với 6 dòng của **bản nháp**. Script dừng ở đâu, báo gì?
2. Thêm `print(list(ipaddress.collapse_addresses(mang)))` vào cuối script, chạy với kế hoạch của bạn. Vì sao kết quả chưa gộp được thành `10.10.8.0/24`?

## 📤 Nộp bài

Trong `bai-lam/c2-b3/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer |
| `bang-vlsm.md` | Kế hoạch VLSM và phần soát bản nháp |
| `kali-vlsm.txt` | Output `kiem_vlsm.py` với kế hoạch của bạn |
| `overlap.txt` | Lệnh theo bản nháp và phản hồi của IOS |
| `R-HQ-run.txt`, `R-HQ-route.txt` | `show running-config`, `show ip route` của R-HQ |
| `ping.txt` | Các lần ping ở nhiệm vụ 5 |
| `cau-hoi.md` | Trả lời 6 câu |

## ✅ Tiêu chí chấm

> Bảng này có ý đáp án để AI chấm. Làm xong hẵng đọc.

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Thứ tự lớn → nhỏ, prefix đúng: Kinh doanh /25, Kế toán /26, IT /27, Máy chủ /28, hai đường nối /30 | `bang-vlsm.md` | 10 |
| 2 | Địa chỉ đúng: `10.10.8.0/25` (.1–.126, bc .127), `.128/26` (.129–.190, bc .191), `.192/27` (.193–.222, bc .223), `.224/28` (.225–.238, bc .239), `.240/30` (.241–.242, bc .243), `.244/30` (.245–.246, bc .247); còn trống `10.10.8.248/29` | `bang-vlsm.md` | 20 |
| 3 | Soát bản nháp đủ 3 lỗi: IT `.160/27` chồng Kế toán `.128/26`; Máy chủ `.200/28` sai ranh giới; Đường nối 2 `.242/30` sai ranh giới, chồng đường nối 1. Mỗi lỗi có dòng sửa | `bang-vlsm.md` | 15 |
| 4 | Output thật của `kiem_vlsm.py` với 6 mạng, không có `CHONG LAN` hay lỗi | `kali-vlsm.txt` | 5 |
| 5 | R-HQ: G0/0 `10.10.8.1/25`, G0/1 `10.10.8.129/26`, G0/2 `10.10.8.241/30` (mask dạng chấm đúng), có `description`; bảng định tuyến có 3 dòng `C` tương ứng | `R-HQ-run.txt`, `R-HQ-route.txt` | 15 |
| 6 | IOS từ chối địa chỉ theo bản nháp với thông báo `overlaps with GigabitEthernet0/1` | `overlap.txt` | 5 |
| 7 | R-HQ ping được R-Bien `.242`; PC-KD (`10.10.8.50`) ping được PC-KT (`10.10.8.148`) và `.241`; ping `.242` từ PC-KD thất bại | `ping.txt` | 10 |
| 8 | Câu 1: phải bắt đầu ở `.128` (bội số 128), bỏ phí `.32`–`.127`; câu 2: 2 host, phí 252 mỗi đường, `/31` dùng cả 2 địa chỉ, không có mạng/broadcast | `cau-hoi.md` | 5 |
| 9 | Câu 3: gói tới R-Bien được, nhưng R-Bien không có tuyến về `10.10.8.0/25` nên không trả lời được (cần định tuyến, Course 4); câu 5, 6: hai mạng chồng nhau trên cùng router; còn 8 địa chỉ, đủ `/29` (6 host) | `cau-hoi.md` | 5 |
| 10 | Câu 4: a `172.16.0.0/22`; b `172.16.4.0/22`; c `10.10.8.0/24`; d không, một prefix phải là `172.16.0.0/21` bao cả mạng không thuộc mình (hút nhầm lưu lượng, luật mở rộng), đúng là `172.16.2.0/23` + `172.16.4.0/23` | `cau-hoi.md` | 10 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Bài này khó nhất Course 2: nếu tự tin ≤ 2, làm lại nhiệm vụ 1 với nhu cầu khác (ví dụ 200, 60, 30, 14 host từ `10.10.12.0/23`) sau một ngày.
