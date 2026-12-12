# Lab c2-b1 · Người dùng và nhóm

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-02-nguoi-dung-va-quyen/bai-01-nguoi-dung-nhom/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c2-b1`

> Tình huống: bạn nhận được bản sao `/etc/passwd` và `/etc/group` từ một máy chủ nghi bị xâm nhập. Nhiệm vụ: kiểm kê tài khoản, tìm dấu hiệu bất thường, rồi dựng lại một tài khoản dịch vụ đúng chuẩn trên máy Kali của mình.

## Chuẩn bị

```bash
cd ~/learn-linux/c2-b1
bash lab.sh setup
```

- Môi trường lab ở `~/lab/c2-b1`. Trong đó có `passwd.audit` và `group.audit` là hai file cần điều tra.
- Câu trả lời ghi vào `~/lab/c2-b1/answers/` (mỗi câu một file `qN.txt`).

> ⚠️ **Nhiệm vụ 6 và 7 cần `sudo`** vì phải tạo user và nhóm thật trên máy. Lab sẽ tự xoá chúng khi bạn chạy `bash lab.sh reset`.

## Nhiệm vụ

### Nhiệm vụ 1: Đếm tài khoản đăng nhập được

Trong `~/lab/c2-b1/passwd.audit`, đếm số tài khoản có **shell đăng nhập thật** (`/bin/bash`, `/bin/sh`, hoặc `/usr/bin/zsh`). Ghi **số** vào `q1.txt`.

<details><summary>💡 Gợi ý 1</summary>Shell là trường cuối cùng. Dùng <code>grep -E</code> với mẫu kết thúc dòng <code>$</code>.</details>
<details><summary>💡 Gợi ý 2</summary><code>grep -E ':(/bin/bash|/bin/sh|/usr/bin/zsh)$' passwd.audit | wc -l</code></details>

### Nhiệm vụ 2: Tài khoản UID 0 bất thường

File passwd có **hai** tài khoản UID 0. Một là `root` hợp lệ. Ghi **tên** tài khoản UID 0 **còn lại** (kẻ khả nghi) vào `q2.txt`.

<details><summary>💡 Gợi ý 1</summary>UID là trường thứ 3. Lọc các dòng có UID đúng bằng 0.</details>
<details><summary>💡 Gợi ý 2</summary><code>awk -F: '$3==0 {print $1}' passwd.audit</code> — bỏ <code>root</code> ra là còn kẻ khả nghi.</details>

### Nhiệm vụ 3: Thành viên của nhóm

Trong `~/lab/c2-b1/group.audit`, liệt kê **các thành viên phụ** của nhóm `developers` (tên user, mỗi tên một dòng, thứ tự không quan trọng) vào `q3.txt`.

<details><summary>💡 Gợi ý</summary>Tìm dòng bắt đầu bằng <code>developers:</code>, lấy trường thứ 4, rồi đổi dấu phẩy thành xuống dòng: <code>... | tr ',' '\n'</code>.</details>

### Nhiệm vụ 4: UID của chính bạn

Ghi **UID dạng số** của tài khoản bạn đang dùng vào `q4.txt`.

<details><summary>💡 Gợi ý</summary><code>id -u</code></details>

### Nhiệm vụ 5: Nhóm chính của bạn

Ghi **tên nhóm chính** của bạn vào `q5.txt`.

<details><summary>💡 Gợi ý</summary><code>id -gn</code></details>

### Nhiệm vụ 6: Tạo tài khoản dịch vụ `labuser1` (cần sudo)

Tạo một user thật tên `labuser1`.

<details><summary>💡 Gợi ý</summary><code>sudo useradd -m -s /bin/bash labuser1</code></details>

### Nhiệm vụ 7: Tạo nhóm `labteam` và thêm labuser1 (cần sudo)

Tạo nhóm `labteam` rồi thêm `labuser1` vào đó.

<details><summary>💡 Gợi ý 1</summary><code>sudo groupadd labteam</code></details>
<details><summary>💡 Gợi ý 2</summary><code>sudo usermod -aG labteam labuser1</code> — nhớ chữ <code>a</code>. Kiểm tra bằng <code>id -nG labuser1</code>.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Liệt kê mọi tài khoản có UID ≥ 1000 trong `passwd.audit` (người dùng thật).
2. Trong `passwd.audit` có tài khoản dịch vụ nào bị gán shell `/bin/bash` không? Dịch vụ lẽ ra nên dùng `nologin`.
3. Dùng `getent group sudo` xem ai trên máy bạn được chạy `sudo`.

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc gợi ý, sửa rồi chấm lại.

## Dọn dẹp

```bash
bash lab.sh reset
```

Lệnh này xoá thư mục lab **và** xoá user `labuser1` cùng nhóm `labteam` (sẽ hỏi mật khẩu sudo).

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c2-b1`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó. AI dựa vào đây để đánh giá sau course.
