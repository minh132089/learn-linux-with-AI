# Lab c2-b2 · Quyền file cơ bản

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-02-nguoi-dung-va-quyen/bai-02-quyen-file-co-ban/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c2-b2`

> Tình huống: bạn dọn dẹp một thư mục triển khai bừa bộn. Mọi file đang để quyền lung tung. Nhiệm vụ: đặt lại quyền đúng chuẩn *least privilege* cho từng loại file.

## Chuẩn bị

```bash
cd ~/learn-linux/c2-b2
bash lab.sh setup
```

- Môi trường lab ở `~/lab/c2-b2`. Vào thư mục đó: `cd ~/lab/c2-b2`.
- Bên trong có sẵn các file/thư mục cần sửa quyền.
- Riêng câu hỏi lý thuyết thì ghi vào `~/lab/c2-b2/answers/`.

> ℹ️ Lab này **không cần sudo** — bạn chỉ sửa quyền trên file của chính mình.

## Nhiệm vụ

> Làm trong thư mục `~/lab/c2-b2`. Kiểm tra quyền bất cứ lúc nào bằng `ls -l` hoặc `stat -c '%a %n' *`.

### Nhiệm vụ 1: umask (lý thuyết)

Với `umask 022`, một **file** mới tạo sẽ có quyền số là bao nhiêu? Ghi **số** vào `answers/q1.txt`.

<details><summary>💡 Gợi ý</summary>File mới = 666 − umask.</details>

### Nhiệm vụ 2: Khoá riêng `id_rsa` → 600

Đặt quyền file `id_rsa` sao cho **chỉ chủ** đọc/ghi.

<details><summary>💡 Gợi ý</summary><code>chmod 600 id_rsa</code></details>

### Nhiệm vụ 3: File công khai `public.txt` → 644

Chủ đọc/ghi, nhóm và mọi người chỉ đọc.

<details><summary>💡 Gợi ý</summary><code>chmod 644 public.txt</code></details>

### Nhiệm vụ 4: Script `deploy.sh` → 750

Chủ toàn quyền, nhóm đọc + chạy, others không gì cả.

<details><summary>💡 Gợi ý</summary><code>chmod 750 deploy.sh</code></details>

### Nhiệm vụ 5: Thư mục riêng `private_dir/` → 700

Chỉ mình chủ vào và dùng được.

<details><summary>💡 Gợi ý</summary><code>chmod 700 private_dir</code></details>

### Nhiệm vụ 6: Thư mục nhóm `team_dir/` → 770

Chủ và nhóm toàn quyền, others không gì cả.

<details><summary>💡 Gợi ý</summary><code>chmod 770 team_dir</code></details>

### Nhiệm vụ 7: Dùng **chmod ký hiệu** cho `report.csv` → 660

Lần này **hãy dùng cách ký hiệu** (không dùng số): cho nhóm quyền đọc + ghi, và **xoá sạch** mọi quyền của others. Kết quả cuối cùng phải là `660`.

<details><summary>💡 Gợi ý 1</summary>File đang là 640. Bạn cần thêm <code>w</code> cho group và bỏ hết của others.</details>
<details><summary>💡 Gợi ý 2</summary><code>chmod g+w,o-rwx report.csv</code></details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Đặt `private_dir` thành `600` (bỏ bit x), rồi thử `cd private_dir`. Quan sát lỗi. Trả lại `700`.
2. Chạy `umask 077`, tạo file `touch test_new`, xem quyền của nó bằng `ls -l`. So với `umask 022`.
3. Tìm mọi file trong `~/lab/c2-b2` mà **others ghi được** (nguy hiểm): `find . -perm -o=w`.

## Chấm điểm

```bash
bash lab.sh check
```

## Dọn dẹp

```bash
bash lab.sh reset
```

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c2-b2`: đánh dấu ✅ Xong, điền điểm lab, độ khó, tự tin, giờ thực tế và ghi chú chỗ vướng.
