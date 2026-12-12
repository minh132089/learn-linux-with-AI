# Lab c6-b2 · Vòng lặp, hàm và tự động hoá recon

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-06-bash-va-hardening/bai-02-vong-lap-ham-recon/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c6-b2`

> Tình huống: máy chủ nội bộ vừa được cấu hình lại. Bạn có một danh sách cổng cần xác minh và không được cài thêm công cụ. Hãy viết một script Bash thuần đọc danh sách đó và báo cổng nào đang mở. Mọi thứ chạy trên `127.0.0.1`, tức là chính máy của bạn.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c6-b2
bash lab.sh setup
```

- Lệnh setup bật vài **dịch vụ giả lập** chỉ lắng nghe trên `127.0.0.1` (cổng trong khoảng 18620–18624) và tạo file `~/lab/c6-b2/ports.txt`.
- Script bạn viết phải nằm ở: `~/lab/c6-b2/kiem-tra-cong.sh`.
- Câu trả lời dạng chữ ghi vào `~/lab/c6-b2/answers/`, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c6-b2/answers/q1.txt
```

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

### Nhiệm vụ 1: Đọc danh sách cổng

Xem nội dung `~/lab/c6-b2/ports.txt`. Chú ý file có **dòng trống** và **dòng chú thích** bắt đầu bằng `#`.

Thử kiểm tra tay một cổng:

```bash
timeout 1 bash -c "</dev/tcp/127.0.0.1/18620" && echo open || echo closed
```

<details><summary>💡 Gợi ý</summary>Xem file bằng <code>cat -A ~/lab/c6-b2/ports.txt</code>: dòng trống hiện thành <code>$</code>, giúp bạn thấy rõ cấu trúc.</details>

### Nhiệm vụ 2: Viết script kiểm tra cổng

Viết `~/lab/c6-b2/kiem-tra-cong.sh` với yêu cầu:

- Có shebang và quyền thực thi.
- Nhận **đường dẫn file danh sách cổng** làm đối số thứ nhất (không ghi cứng `ports.txt` trong script).
- Định nghĩa **ít nhất một hàm** (ví dụ hàm kiểm tra một cổng).
- Bỏ qua dòng trống và dòng chú thích.
- Với mỗi cổng in **đúng một dòng** theo định dạng `CỔNG open` hoặc `CỔNG closed`:

```text
18620 open
18621 closed
```

Khung gợi ý (bạn tự điền phần `TODO`):

```bash
#!/usr/bin/env bash
# kiem-tra-cong.sh <file-danh-sach-cong>
FILE="$1"

kiem_tra() {
  local port="$1"
  # TODO: thử kết nối tới 127.0.0.1:$port bằng /dev/tcp với timeout 1 giây
  # TODO: in "$port open" hoặc "$port closed"
}

while read -r port; do
  # TODO: bỏ qua dòng trống và dòng bắt đầu bằng #
  kiem_tra "$port"
done < "$FILE"
```

Chạy thử:

```bash
cd ~/lab/c6-b2
./kiem-tra-cong.sh ports.txt
```

<details><summary>💡 Gợi ý 1</summary>Bỏ dòng không cần: <code>[[ -z "$port" || "$port" == \#* ]] &amp;&amp; continue</code></details>
<details><summary>💡 Gợi ý 2</summary>Trong hàm: <code>if timeout 1 bash -c "&lt;/dev/tcp/127.0.0.1/$port" 2&gt;/dev/null; then echo "$port open"; else echo "$port closed"; fi</code></details>

### Nhiệm vụ 3: Đếm cổng mở

Dựa vào kết quả script, ghi **số cổng đang mở** trong `ports.txt` vào `q1.txt`.

<details><summary>💡 Gợi ý</summary><code>./kiem-tra-cong.sh ports.txt | grep -c ' open$'</code></details>

### Nhiệm vụ 4: Lưu kết quả

Chạy script trên `ports.txt` và lưu kết quả vào `~/lab/c6-b2/ket-qua.txt`, đồng thời vẫn thấy kết quả trên màn hình.

<details><summary>💡 Gợi ý</summary>Lệnh <code>tee</code>: <code>./kiem-tra-cong.sh ports.txt | tee ket-qua.txt</code></details>

> 🔎 Khi chấm, `lab.sh` còn chạy script của bạn với **một file danh sách khác**. Nếu bạn ghi cứng tên file hoặc ghi cứng kết quả, mục đó sẽ ✗.

## 🏆 Thử thách thêm (không chấm điểm)

1. Cho script nhận thêm đối số thứ hai là host (mặc định `127.0.0.1`).
2. Chấp nhận dòng dạng dải `18620-18624` và tự mở rộng thành từng cổng.
3. Kiểm tra song song bằng `&` và `wait` cho nhanh hơn, sau đó sắp xếp lại output bằng `sort -n`.
4. So kết quả của bạn với `nmap -p 18620-18624 127.0.0.1`.

## Chấm điểm

```bash
bash lab.sh check
```

Lab có 7 mục chấm. Mục nào ✗ thì đọc gợi ý, sửa rồi chấm lại, bao nhiêu lần cũng được.

> 💡 Nếu bạn khởi động lại máy, dịch vụ giả lập sẽ tắt. Lệnh `check` sẽ tự bật lại; nếu vẫn lỗi, chạy `bash lab.sh reset` rồi `bash lab.sh setup`.

## Dọn dẹp

```bash
bash lab.sh reset
```

Lệnh này tắt các dịch vụ giả lập và xoá `~/lab/c6-b2`.

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c6-b2`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.
