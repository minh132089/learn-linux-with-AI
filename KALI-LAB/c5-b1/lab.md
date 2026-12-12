# Lab c5-b1 · Cấu hình mạng và DNS

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-05-mang-tren-linux/bai-01-cau-hinh-mang-dns/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c5-b1`

> Tình huống: bạn vừa cắm máy Kali vào mạng của khách hàng để bắt đầu pentest. Trưởng nhóm cần một "bản đồ" nhanh: máy bạn dùng interface nào, IP gì, ra ngoài qua đâu, hỏi DNS ở đâu. Nhóm cũng dựng một máy mục tiêu nội bộ tên `target.lab` mà DNS không biết, nên bạn phải tự khai báo nó.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c5-b1
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c5-b1`.
- Mỗi câu trả lời ghi vào **một file** trong `~/lab/c5-b1/answers/`, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c5-b1/answers/q1.txt
```

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

### Nhiệm vụ 1: Interface chính

Interface nào đang được dùng để ra Internet (interface của **default route**)? Ghi tên (ví dụ `eth0`) vào `q1.txt`.

<details><summary>💡 Gợi ý 1</summary>Chạy <code>ip route</code> và tìm dòng bắt đầu bằng <code>default</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Tên interface đứng ngay sau chữ <code>dev</code> trong dòng đó.</details>

### Nhiệm vụ 2: Địa chỉ IPv4 của bạn

Ghi **địa chỉ IPv4** của interface ở Nhiệm vụ 1 vào `q2.txt`. Chỉ ghi địa chỉ, **không** kèm `/24`.

<details><summary>💡 Gợi ý</summary><code>ip -4 a show &lt;tên-interface&gt;</code>, xem dòng <code>inet</code>.</details>

### Nhiệm vụ 3: Default gateway

Ghi địa chỉ IP của **default gateway** vào `q3.txt`.

<details><summary>💡 Gợi ý</summary>Trong dòng <code>default via X.X.X.X dev ...</code>, gateway là địa chỉ sau chữ <code>via</code>.</details>

### Nhiệm vụ 4: Loopback

Ghi địa chỉ IPv4 của interface `lo` vào `q4.txt`.

<details><summary>💡 Gợi ý</summary><code>ip -4 a show lo</code></details>

### Nhiệm vụ 5: Máy chủ DNS

Máy bạn đang hỏi DNS ở đâu? Ghi địa chỉ IP của một `nameserver` vào `q5.txt`.

<details><summary>💡 Gợi ý</summary>Đọc file <code>/etc/resolv.conf</code>.</details>

### Nhiệm vụ 6: Khai báo máy mục tiêu `target.lab`

1. Thêm dòng `127.0.0.1 target.lab` vào cuối `/etc/hosts` (cần sudo, và **không được ghi đè** file).
2. Kiểm tra bằng `getent hosts target.lab`.
3. Ping đúng 2 gói tới `target.lab` và lưu toàn bộ output:

```bash
ping -c 2 target.lab > ~/lab/c5-b1/ping.txt
```

<details><summary>💡 Gợi ý 1</summary><code>sudo echo ... &gt;&gt; /etc/hosts</code> sẽ báo <i>Permission denied</i>. Hãy đọc lại mục "Lỗi hay gặp" trong bài học.</details>
<details><summary>💡 Gợi ý 2</summary><code>echo "127.0.0.1 target.lab" | sudo tee -a /etc/hosts</code>, nhớ là có <code>-a</code>.</details>

### Nhiệm vụ 7: Tra DNS bằng `dig` (cần Internet)

1. Tra bản ghi A của `kali.org` và lưu **toàn bộ** output (không dùng `+short`):

```bash
dig kali.org A > ~/lab/c5-b1/dig.txt
```

2. Mở `dig.txt`, tìm phần `ANSWER SECTION` và ghi **một** địa chỉ IPv4 trong đó vào `q7.txt`.

Máy không có Internet thì bỏ qua nhiệm vụ này; bộ chấm sẽ tự bỏ qua.

<details><summary>💡 Gợi ý</summary>Dòng kết quả có dạng <code>kali.org.  300  IN  A  x.x.x.x</code>. Lấy cột cuối.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Chạy `ip neigh`. Bạn thấy những máy nào quanh mình? MAC của gateway là gì?
2. Tra `dig kali.org MX` và `dig kali.org NS`. Mail và DNS của Kali do ai quản lý?
3. So sánh `dig target.lab` với `getent hosts target.lab` và giải thích vì sao khác nhau.
4. Đọc `/etc/nsswitch.conf`, tìm dòng `hosts:`.

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc gợi ý, sửa file câu trả lời rồi chấm lại, bao nhiêu lần cũng được.

## Dọn dẹp

```bash
bash lab.sh reset
```

Lệnh này cũng **tự xoá dòng `target.lab`** khỏi `/etc/hosts` (có hỏi mật khẩu sudo). Bản sao lưu được giữ ở `/etc/hosts.bak-c5-b1`.

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c5-b1`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.
