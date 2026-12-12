# Lab c3-b5 · Dự án: điều tra auth.log bị brute-force

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-03-xu-ly-van-ban-log/bai-05-du-an-dieu-tra-auth-log/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c3-b5`

> Tình huống: 8 giờ sáng 10/12, quản trị viên của máy chủ giả lập `web01` thấy một tài khoản lạ trong nhóm `sudo`. Họ gửi bạn file `auth.log` của đêm qua. Bạn là người trực SOC: hãy tìm ra chuyện gì đã xảy ra và viết báo cáo sự cố.

Đây là bài dự án: gợi ý ít hơn các bài trước. Hãy tự áp dụng quy trình 6 bước trong bài học trước khi mở gợi ý.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c3-b5
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c3-b5`, gồm `auth.log` (log giả lập) và `mau-bao-cao.md` (mẫu báo cáo).
- Câu trả lời ghi vào `~/lab/c3-b5/answers/`.

Gợi ý: `cd ~/lab/c3-b5`, rồi đọc lướt cả file một lượt bằng `less auth.log` trước khi gõ lệnh lọc.

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Phần 1: Trả lời câu hỏi điều tra

### Câu 1: Phạm vi

Đêm qua có **tổng cộng bao nhiêu lần đăng nhập thất bại** (số dòng `Failed password`)? Ghi vào `answers/q1.txt`.

<details><summary>💡 Gợi ý</summary>Một lệnh <code>grep</code> với tuỳ chọn đếm. Đừng đếm dòng <code>Invalid user</code>, vì nó là dòng báo trước của cùng một lần thử.</details>

### Câu 2: Kẻ tấn công chính

IP nào có **nhiều lần thất bại nhất**? Ghi IP vào `answers/q2.txt`.

<details><summary>💡 Gợi ý</summary>Xem mục 5 trong bài học: IP là từ đứng ngay sau chữ <code>from</code>. Lấy ra rồi xếp hạng bằng <code>sort | uniq -c | sort -nr</code>.</details>

### Câu 3: Tên đăng nhập bị thử

Liệt kê **mọi username** mà IP ở câu 2 đã thử (cả user có thật lẫn không có thật), mỗi tên một dòng, không trùng, vào `answers/users.txt`.

<details><summary>💡 Gợi ý 1</summary>Lọc các dòng <code>Failed password</code> của đúng IP đó trước (<code>grep -F</code>).</details>
<details><summary>💡 Gợi ý 2</summary>Username là từ đứng ngay <b>trước</b> chữ <code>from</code>: <code>$(i-1)</code>. Kết thúc bằng <code>sort -u</code>.</details>

### Câu 4: Kẻ tấn công vào được lúc nào?

Ghi **thời điểm** IP ở câu 2 **đăng nhập thành công lần đầu**, dạng `Dec 10 HH:MM:SS`, vào `answers/q4.txt`.

<details><summary>💡 Gợi ý</summary>Thành công thì log ghi <code>Accepted</code>. Lọc theo IP rồi lấy 3 cột đầu.</details>

### Câu 5: Tài khoản bị chiếm

Kẻ tấn công vào bằng **tài khoản nào**? Ghi tên user vào `answers/q5.txt`.

### Câu 6: Bao nhiêu IP?

Có **bao nhiêu IP khác nhau** xuất hiện trong các dòng `Failed password`? Ghi con số vào `answers/q6.txt`.

Sau đó xem từng IP: IP nào thật sự là tấn công, IP nào chỉ là người dùng nội bộ gõ nhầm?

<details><summary>💡 Gợi ý</summary>Dùng lại lệnh trích IP ở câu 2, nối sang <code>sort -u | wc -l</code>.</details>

### Câu 7: Cửa hậu

Sau khi vào được, kẻ tấn công đã **tạo một tài khoản mới** để quay lại sau. Ghi tên tài khoản đó vào `answers/q7.txt`.

<details><summary>💡 Gợi ý</summary>Tìm các sự kiện xảy ra <b>sau</b> dòng <code>Accepted</code> ở câu 4: <code>grep -E "sudo:|useradd|usermod" auth.log</code></details>

## Phần 2: Viết báo cáo sự cố

1. Sao chép mẫu: `cp ~/lab/c3-b5/mau-bao-cao.md ~/lab/c3-b5/answers/bao-cao.md`
2. Mở file bằng trình soạn thảo (ví dụ `nano answers/bao-cao.md` hoặc `mousepad`) và điền **đủ 4 mục**, giữ nguyên các tiêu đề `##`:
   - **Tóm tắt**: 2–3 câu.
   - **Dòng thời gian**: ít nhất 5 sự kiện, kèm thời điểm: lúc bắt đầu brute-force, lúc vào được, các lệnh `sudo`, lúc tạo tài khoản, lúc nâng quyền.
   - **Chỉ dấu xâm nhập (IOC)**: IP tấn công, tài khoản bị chiếm, tài khoản backdoor, **tên file script** kẻ tấn công tải về.
   - **Khuyến nghị**: ít nhất 3 việc: làm ngay và phòng ngừa lâu dài.

<details><summary>💡 Gợi ý cho phần khuyến nghị</summary>Nghĩ theo ba hướng: (1) đuổi kẻ tấn công ra: khoá/đổi mật khẩu tài khoản bị chiếm, xoá tài khoản backdoor; (2) tìm thiệt hại: phân tích file script đã chạy, kiểm tra cron, các máy khác có IOC tương tự không; (3) ngăn lần sau: tắt đăng nhập SSH bằng mật khẩu, fail2ban, chặn IP.</details>

Script chỉ kiểm tra được báo cáo có đủ 4 mục và có nêu các IOC chính. Chất lượng câu chữ thì do bạn tự đánh giá, hoặc nhờ AI nhận xét khi đánh giá course.

## 🏆 Thử thách thêm (không chấm điểm)

1. Kẻ tấn công thử bao nhiêu lần trước khi vào được? Mất bao nhiêu phút từ lần thử đầu tiên?
2. Vì sao mật khẩu của `deploy` bị đoán ra được? Đề xuất chính sách mật khẩu và cấu hình SSH để chặn chuyện này.
3. Nếu là Kali hay Debian 12 dùng journald, bạn sẽ viết lại câu 1 và câu 2 bằng `journalctl` như thế nào?
4. Viết một dòng lệnh in ra **dòng thời gian** gọn gàng của riêng IP tấn công (giờ + sự kiện).

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc gợi ý, sửa file câu trả lời rồi chấm lại, bao nhiêu lần cũng được.

## Dọn dẹp

```bash
bash lab.sh reset
```

> 💾 Muốn giữ báo cáo làm portfolio thì sao chép `answers/bao-cao.md` ra chỗ khác **trước** khi reset.

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c3-b5`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.

🎉 Đây là bài học cuối của Course 3. Tiếp theo, làm [🧪 bài kiểm tra tổng hợp Course 3](../c3-kt/lab.md) (đạt từ 80% là qua), ghi điểm vào Excel, rồi mở Claude Code tại `D:\learn linux` và gõ `/danh-gia-course 3`.
