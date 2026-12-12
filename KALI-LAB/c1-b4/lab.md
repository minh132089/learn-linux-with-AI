# Lab c1-b4 · Đọc và so sánh nội dung file

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-01-nen-tang-kali/bai-04-doc-so-sanh-noi-dung/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c1-b4`

> Tình huống: một máy chủ nghi bị xâm nhập. Đội ứng cứu gửi cho bạn một gói bằng chứng: vài file có đuôi đáng ngờ, một file nhị phân lạ, hai bản cấu hình SSH, ba bản "công cụ" tải từ Internet và một file log. Hãy dùng các lệnh đọc và so sánh để trả lời từng câu hỏi.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c1-b4
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c1-b4` gồm `evidence/`, `config/`, `downloads/`, `logs/`.
- Mỗi câu trả lời ghi vào **một file** trong `~/lab/c1-b4/answers/`, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c1-b4/answers/q1.txt
```

> ⚠️ Đừng mở `lab.sh` để xem đáp án. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

### Nhiệm vụ 1: Kẻ đội lốt

Trong `evidence/` có một file mang đuôi tài liệu nhưng thực chất là **script shell**. Ghi **tên file** đó vào `q1.txt`.

<details><summary>💡 Gợi ý 1</summary>Đừng tin đuôi file. Có một lệnh tên đúng là <code>file</code>.</details>
<details><summary>💡 Gợi ý 2</summary><code>file ~/lab/c1-b4/evidence/*</code> kiểm tra tất cả cùng lúc.</details>

### Nhiệm vụ 2: readme.txt thật ra là gì?

`evidence/readme.txt` không phải file văn bản. Ghi **loại file thật** của nó (một từ, ví dụ `JPEG`) vào `q2.txt`.

<details><summary>💡 Gợi ý</summary>Xem output của <code>file</code>, rồi đối chiếu với 4 byte đầu bằng <code>xxd readme.txt | head -n 1</code>.</details>

### Nhiệm vụ 3: Bí mật trong file nhị phân

`evidence/blob.bin` là file nhị phân. Bên trong có lộ một **API key**. Ghi **giá trị** của key (phần sau dấu `=`) vào `q3.txt`.

<details><summary>💡 Gợi ý 1</summary><code>cat</code> sẽ ra ký tự rác. Dùng lệnh moi các chuỗi đọc được.</details>
<details><summary>💡 Gợi ý 2</summary><code>strings blob.bin | grep -i key</code></details>

### Nhiệm vụ 4: Cấu hình bị sửa trộm

`config/sshd_config.bak` là bản sao lưu cũ, `config/sshd_config` là bản đang dùng. Có **đúng một dòng** đã bị đổi. Ghi **dòng mới** (như nó xuất hiện trong bản đang dùng) vào `q4.txt`.

<details><summary>💡 Gợi ý 1</summary><code>diff sshd_config.bak sshd_config</code></details>
<details><summary>💡 Gợi ý 2</summary>Dòng bắt đầu bằng <code>&gt;</code> thuộc file thứ hai. Chỉ ghi phần sau dấu <code>&gt;</code>.</details>

### Nhiệm vụ 5: Bản tải nào là thật?

`downloads/` có ba file `linpeas_1.sh`, `linpeas_2.sh`, `linpeas_3.sh` trông gần giống nhau. Hash SHA-256 chính thức nằm trong `downloads/SHA256-chinh-thuc.txt`. Ghi **tên file khớp hash chính thức** vào `q5.txt`.

<details><summary>💡 Gợi ý 1</summary><code>sha256sum downloads/*.sh</code> rồi so với nội dung file hash chính thức.</details>
<details><summary>💡 Gợi ý 2</summary>Để máy so giúp: <code>sha256sum downloads/*.sh | grep "$(cat downloads/SHA256-chinh-thuc.txt)"</code></details>

### Nhiệm vụ 6: Log dài bao nhiêu?

`logs/access.log` có **bao nhiêu dòng**? Ghi con số vào `q6.txt`.

<details><summary>💡 Gợi ý</summary><code>wc -l &lt; logs/access.log</code> chỉ in con số.</details>

### Nhiệm vụ 7: Ai truy cập cuối cùng?

Ghi **địa chỉ IP** ở **dòng cuối cùng** của `logs/access.log` vào `q7.txt`.

<details><summary>💡 Gợi ý</summary><code>tail -n 1</code> lấy dòng cuối. IP là cụm đầu tiên của dòng.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Chạy `xxd` trên từng file trong `evidence/` và tìm magic bytes, đối chiếu với bảng trong bài học.
2. `holiday.jpg` thật ra là gì? Thử giải nén nó (gợi ý: `zcat`).
3. Dùng `diff -u` cho Nhiệm vụ 4 và so sánh cách hiển thị với `diff` thường.
4. Mở một terminal khác chạy `tail -f ~/lab/c1-b4/logs/access.log`, rồi từ terminal này chạy `echo "1.2.3.4 test" >> ~/lab/c1-b4/logs/access.log`. Chuyện gì xảy ra? (Làm xong nhớ chấm lại Nhiệm vụ 6 và 7.)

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

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c1-b4`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.
