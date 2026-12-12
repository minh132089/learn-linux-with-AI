# Lab c5-b4 · Netcat: con dao đa năng

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-05-mang-tren-linux/bai-04-netcat/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c5-b4`

> Tình huống: trong máy lab có vài dịch vụ "lạ" mà bạn không có client chuyên dụng để nói chuyện. Chỉ có `nc`. Hãy dò xem cổng nào mở, đọc banner, nói chuyện với dịch vụ, gửi bằng chứng về máy chủ thu thập, và bắt một bản tin tự động gửi tới cổng của bạn.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c5-b4
bash lab.sh setup
```

- Lab chạy vài dịch vụ nhỏ trên `127.0.0.1` (chỉ trong máy bạn), trong dải cổng **18538–18546**.
- Mỗi câu trả lời ghi vào **một file** trong `~/lab/c5-b4/answers/`, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c5-b4/answers/q1.txt
```

- Bạn sẽ cần **2 cửa sổ terminal** ở Nhiệm vụ 6.

> ⚠️ Đừng mở `lab.sh` hay các file trong `.srv/` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

### Nhiệm vụ 1: Dò cổng mở

Dùng `nc -z` kiểm tra các cổng **18538 đến 18546** trên `127.0.0.1`. Ghi **các cổng đang mở** vào `q1.txt` (mỗi cổng một dòng hoặc cách nhau bằng dấu cách).

<details><summary>💡 Gợi ý 1</summary><code>nc -zvn -w 1 127.0.0.1 18538-18546</code></details>
<details><summary>💡 Gợi ý 2</summary>Kết quả của <code>-v</code> in ra stderr. Muốn lọc bằng grep thì thêm <code>2&gt;&amp;1</code>: <code>... 2&gt;&amp;1 | grep open</code></details>

### Nhiệm vụ 2: Đọc banner

Kết nối tới cổng **18540**. Dịch vụ tự khai **tên phần mềm và phiên bản**. Ghi cả hai (ví dụ `XyzServer 1.2.3`) vào `q2.txt`.

<details><summary>💡 Gợi ý</summary><code>nc -nv 127.0.0.1 18540</code>. Dòng đầu tiên server gửi là banner. Bấm <code>Ctrl+C</code> để thoát.</details>

### Nhiệm vụ 3: Nói chuyện với dịch vụ

Vẫn ở cổng **18540**, gõ lệnh `USER guest` rồi Enter. Server trả lời bằng một **mã 3 chữ số**. Ghi mã đó vào `q3.txt`.

<details><summary>💡 Gợi ý 1</summary>Sau khi thấy banner, cứ gõ <code>USER guest</code> và nhấn Enter ngay trong phiên <code>nc</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Hoặc làm một lần: <code>echo "USER guest" | nc -q 2 127.0.0.1 18540</code></details>

### Nhiệm vụ 4: Lời chào bí mật

Cổng **18541** chỉ đưa flag cho ai gửi đúng lời chào. Kết nối, đọc hướng dẫn và làm theo. Ghi flag vào `q4.txt`.

<details><summary>💡 Gợi ý</summary>Server muốn nhận đúng một dòng. Thử gõ trong phiên <code>nc</code>, hoặc dùng <code>echo ... | nc ...</code>.</details>

### Nhiệm vụ 5: Gửi bằng chứng về máy chủ thu thập

Cổng **18542** là "máy chủ thu thập": nó lưu mọi dữ liệu bạn gửi tới. Hãy gửi file `~/lab/c5-b4/loot/bang-chung.txt` tới cổng này bằng `nc`.

Server xác nhận số byte và mã sha256 đã nhận. So với `sha256sum` của file gốc để chắc file đi nguyên vẹn. Không cần ghi file trả lời; bộ chấm kiểm tra file server đã nhận.

<details><summary>💡 Gợi ý 1</summary>Dùng chuyển hướng <code>&lt;</code> để đưa nội dung file vào nc.</details>
<details><summary>💡 Gợi ý 2</summary><code>nc -nv -q 1 127.0.0.1 18542 &lt; ~/lab/c5-b4/loot/bang-chung.txt</code></details>

### Nhiệm vụ 6: Bắt bản tin tự động

Có một chương trình cứ vài giây lại **thử kết nối tới cổng 18543** để gửi bản tin, nhưng chưa ai lắng nghe ở đó. Hãy mở listener ở cổng **18543**, nhận bản tin và ghi flag vào `q6.txt`.

<details><summary>💡 Gợi ý 1</summary>Bạn cần chế độ lắng nghe <code>-l</code>. Bản nc mặc định của Kali cần thêm <code>-p</code> trước số cổng.</details>
<details><summary>💡 Gợi ý 2</summary><code>nc -lvnp 18543</code>, rồi đợi tối đa vài giây.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Mở 2 terminal và chat với chính mình: `nc -lvnp 18549` ở một bên, `nc 127.0.0.1 18549` ở bên kia.
2. Ở cổng 18540, thử lần lượt `USER guest`, `PASS 123`, `QUIT`. Mỗi mã trả lời có ý nghĩa gì? (Tìm "FTP reply codes".)
3. Lặp lại Nhiệm vụ 5 nhưng **bỏ** `-q 1`. Chuyện gì xảy ra, và vì sao server vẫn xử lý được?
4. Chạy `ss -tlnp` trong lúc listener ở Nhiệm vụ 6 đang mở. Bạn thấy tiến trình `nc` của chính mình không?

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc gợi ý, sửa file câu trả lời rồi chấm lại, bao nhiêu lần cũng được.

## Dọn dẹp

```bash
bash lab.sh reset
```

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c5-b4`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.
