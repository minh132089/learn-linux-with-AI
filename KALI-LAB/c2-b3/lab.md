# Lab c2-b3 · Chủ sở hữu và quyền đặc biệt

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-02-nguoi-dung-va-quyen/bai-03-chu-so-huu-quyen-dac-biet/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c2-b3`

> Tình huống: trong một đợt rà soát định kỳ, bạn được giao thư mục `/opt/tools` của một máy chủ. Có người báo rằng ai đó đã cài thêm một binary SUID lạ. Nhiệm vụ: tìm ra nó và siết lại quyền thư mục dùng chung.

## Chuẩn bị

```bash
cd ~/learn-linux/c2-b3
bash lab.sh setup
cd ~/lab/c2-b3
```

- Trong `~/lab/c2-b3/bin/` có vài binary mô phỏng, một số mang bit SUID/SGID.
- File `baseline.txt` liệt kê những file SUID/SGID **được coi là bình thường**.
- Câu trả lời lý thuyết ghi vào `~/lab/c2-b3/answers/`.

> ℹ️ Lab này **không cần sudo**. Bạn bật SUID/SGID trên file của chính mình nên không cần quyền root.

## Nhiệm vụ

### Nhiệm vụ 1: Tìm binary SUID lạ

Liệt kê mọi file có SUID **hoặc** SGID trong `~/lab/c2-b3/bin/`, đối chiếu với `baseline.txt`, và ghi **tên** (basename) của file **không có trong baseline** vào `answers/q1.txt`.

<details><summary>💡 Gợi ý 1</summary><code>find ~/lab/c2-b3/bin -perm /6000 -type f</code> liệt kê file có SUID hoặc SGID.</details>
<details><summary>💡 Gợi ý 2</summary>So sánh danh sách đó với <code>baseline.txt</code>. File nào xuất hiện mà baseline không có chính là kẻ lạ.</details>

### Nhiệm vụ 2: Lệnh săn SUID toàn hệ thống (lý thuyết)

Ghi vào `answers/q2.txt` một **lệnh `find`** để liệt kê mọi file SUID trên **toàn máy**. Lệnh phải dùng `find`, có mẫu quyền `4000`, và lọc file thường.

<details><summary>💡 Gợi ý</summary><code>find / -perm -4000 -type f 2>/dev/null</code></details>

### Nhiệm vụ 3: Bật sticky bit cho thư mục dùng chung

Đặt **sticky bit** cho thư mục `~/lab/c2-b3/shared` (kết quả phải là `1777`).

<details><summary>💡 Gợi ý</summary><code>chmod 1777 shared</code> hoặc <code>chmod +t shared</code> sau khi đã để 777.</details>

### Nhiệm vụ 4: Bật SGID cho thư mục nhóm

Đặt **SGID** cho thư mục `~/lab/c2-b3/team` (kết quả phải là `2770`).

<details><summary>💡 Gợi ý</summary><code>chmod 2770 team</code> hoặc <code>chmod g+s team</code> sau khi để 770.</details>

### Nhiệm vụ 5: Đổi nhóm của một file

Đổi **nhóm** của file `~/lab/c2-b3/data.bin` sang **nhóm chính của bạn** (không cần sudo).

<details><summary>💡 Gợi ý</summary>Nhóm chính của bạn: <code>id -gn</code>. Rồi <code>chgrp "$(id -gn)" data.bin</code>.</details>

### Nhiệm vụ 6: Vì sao SUID-root nguy hiểm (lý thuyết)

Viết **một câu** giải thích vì sao một binary SUID thuộc root lại đáng chú ý khi audit leo thang đặc quyền. Ghi vào `answers/q6.txt`. Câu trả lời cần nhắc tới việc chạy với quyền **root**.

<details><summary>💡 Gợi ý</summary>Nghĩ về việc binary chạy với quyền của <i>chủ file</i> (root) thay vì của người gọi.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Chạy lệnh ở Nhiệm vụ 2 trên máy Kali thật. Bao nhiêu file SUID? `passwd`, `sudo`, `mount` có trong đó không?
2. Mở GTFOBins và tra thử `find` — nếu `find` có SUID thì nó bị lạm dụng thế nào? (chỉ đọc hiểu khái niệm)
3. Tạo file trong `team/` (đã SGID) và xem nhóm của nó có kế thừa nhóm thư mục không.

## Chấm điểm

```bash
bash lab.sh check
```

## Dọn dẹp

```bash
bash lab.sh reset
```

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c2-b3`: đánh dấu ✅ Xong và điền điểm, độ khó, tự tin, giờ, ghi chú.
