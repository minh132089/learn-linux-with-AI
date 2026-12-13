# Lab c5-b3 · curl và wget với dịch vụ web

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-05-mang-tren-linux/bai-03-curl-wget/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c5-b3`

> Tình huống: khách hàng ACME nhờ kiểm tra nhanh cổng web nội bộ **ACME Portal** của họ. Bạn không có trình duyệt, chỉ có terminal. Hãy thu thập thông tin, tìm những thứ bị "giấu", và thử đăng nhập bằng **tài khoản kiểm thử** khách hàng cấp: `analyst` / `analyst123`.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c5-b3
bash lab.sh setup
```

- Lab chạy một web server giả lập tại **`http://127.0.0.1:18530/`** (chỉ trong máy bạn).
- Mỗi câu trả lời ghi vào **một file** trong `~/lab/c5-b3/answers/`, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c5-b3/answers/q1.txt
```

- Các flag có dạng `FLAG{...}`. Ghi nguyên flag vào file.

> ⚠️ Đừng mở `lab.sh` hay các file trong `.srv/` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

Bắt đầu bằng cách xem trang chủ:

```bash
curl http://127.0.0.1:18530/
```

## Nhiệm vụ

### Nhiệm vụ 1: Server chạy phần mềm gì?

Xem **header** của trang chủ. Ghi giá trị của header `Server` (tên phần mềm/phiên bản) vào `q1.txt`.

<details><summary>💡 Gợi ý</summary><code>curl -I http://127.0.0.1:18530/</code></details>

### Nhiệm vụ 2: Flag trong header

Trong các header trả về có một header lạ chứa flag. Ghi flag vào `q2.txt`.

<details><summary>💡 Gợi ý</summary>Vẫn là output của <code>curl -I</code>. Tìm header bắt đầu bằng <code>X-</code>.</details>

### Nhiệm vụ 3: Thứ admin không muốn Google thấy

Đọc `robots.txt`, đi tới đường dẫn bị `Disallow` và lấy flag. Ghi vào `q3.txt`.

<details><summary>💡 Gợi ý 1</summary><code>curl http://127.0.0.1:18530/robots.txt</code></details>
<details><summary>💡 Gợi ý 2</summary>Ghép đường dẫn sau <code>Disallow:</code> vào sau <code>http://127.0.0.1:18530</code>.</details>

### Nhiệm vụ 4: "Chỉ dành cho app di động"

Đường dẫn `/mobile-api` chỉ trả dữ liệu cho ứng dụng di động của ACME. Đọc kỹ thông báo lỗi, giả làm ứng dụng đó và lấy flag. Ghi vào `q4.txt`.

<details><summary>💡 Gợi ý 1</summary>Thông báo lỗi cho biết server kiểm tra header nào và giá trị mong muốn.</details>
<details><summary>💡 Gợi ý 2</summary><code>curl -A "&lt;giá trị trong thông báo&gt;" http://127.0.0.1:18530/mobile-api</code></details>

### Nhiệm vụ 5: Đăng nhập API lấy token

Gửi **POST** tới `/api/login` với `username=analyst` và `password=analyst123`. Server trả về một **token**. Ghi token (chỉ chuỗi token, ví dụ `tk-xxxx`) vào `q5.txt`.

Bạn có thể gửi dạng form hoặc dạng JSON; server nhận cả hai.

<details><summary>💡 Gợi ý 1</summary>Thử <code>curl http://127.0.0.1:18530/api/login</code> trước. Mã 405 cho biết bạn cần đổi method.</details>
<details><summary>💡 Gợi ý 2</summary><code>curl -d "username=analyst&amp;password=analyst123" http://127.0.0.1:18530/api/login</code></details>

### Nhiệm vụ 6: Vào trang profile

Trang `/profile` cần xác thực. Dùng token ở Nhiệm vụ 5 để vào và lấy flag. Ghi vào `q6.txt`.

Có 2 cách (thử cả hai!): header `Authorization: Bearer <token>`, hoặc cookie `session` mà server đã gửi lúc đăng nhập.

<details><summary>💡 Gợi ý 1</summary><code>curl -H "Authorization: Bearer &lt;token&gt;" http://127.0.0.1:18530/profile</code></details>
<details><summary>💡 Gợi ý 2</summary>Cách cookie: đăng nhập lại kèm <code>-c ~/lab/c5-b3/cookies.txt</code>, rồi gọi <code>/profile</code> với <code>-b ~/lab/c5-b3/cookies.txt</code>.</details>

### Nhiệm vụ 7: Đi theo chuyển hướng

Trang chủ có nhắc tới trang đăng nhập cũ `/old-login`. Nó chuyển hướng qua nhiều bước. Đi tới trang cuối cùng và lấy flag. Ghi vào `q7.txt`.

<details><summary>💡 Gợi ý 1</summary><code>curl -i http://127.0.0.1:18530/old-login</code> để thấy mã 301 và header <code>Location</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Để curl tự đi theo đến cuối: thêm <code>-L</code>.</details>

### Nhiệm vụ 8: Tải báo cáo về

Tải file `http://127.0.0.1:18530/files/report.txt` về đúng đường dẫn `~/lab/c5-b3/downloads/report.txt`. Dùng `wget` hoặc `curl` đều được.

<details><summary>💡 Gợi ý</summary><code>wget -P ~/lab/c5-b3/downloads http://127.0.0.1:18530/files/report.txt</code> hoặc <code>curl -o ~/lab/c5-b3/downloads/report.txt ...</code></details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Chạy `curl -v` với Nhiệm vụ 6 và chỉ ra dòng nào là header bạn gửi đi.
2. Gửi đăng nhập dạng **JSON** thay vì form. Nhớ khai báo `Content-Type`.
3. Thử đăng nhập sai mật khẩu và quan sát mã trạng thái.
4. Mở `cookies.txt` và tìm cột chứa giá trị cookie.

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

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c5-b3`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.

🎉 Đây là bài học cuối của Course 5. Tiếp theo, làm [🧪 bài kiểm tra tổng hợp Course 5](../c5-kt/lab.md) (đạt từ 80% là qua), ghi điểm vào Excel, rồi mở Claude Code tại `D:\learn linux` và gõ `/danh-gia-course 5`.
