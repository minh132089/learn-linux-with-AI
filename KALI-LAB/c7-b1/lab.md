# Lab c7-b1 · Hardening theo baseline với Lynis

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-07-phong-thu-linux-security-plus/bai-01-hardening-baseline-lynis/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c7-b1`

> Tình huống: bạn vừa tiếp quản máy chủ web `web01`. Ba tháng trước, nhóm đã phê duyệt **baseline v1.0** cho máy này. Đêm qua, script kiểm kê chụp lại trạng thái hiện tại. Trưởng nhóm nghi có **configuration drift** sau vài lần "sửa nhanh" không ai ghi lại. Việc của bạn: tìm từng điểm lệch, rồi tự audit chính máy Kali của mình bằng Lynis.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c7-b1
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c7-b1`:

```text
~/lab/c7-b1/
├── baseline/   trạng thái đã duyệt: APPROVED.txt, services.txt, ports.txt, suid.txt, passwd.txt
├── current/    snapshot đêm qua: SNAPSHOT-INFO.txt và 4 file cùng tên
└── answers/    nơi ghi câu trả lời q1.txt ... q8.txt
```

- Đọc `baseline/APPROVED.txt` và `current/SNAPSHOT-INFO.txt` trước. File thứ hai cho biết mỗi snapshot được tạo bằng lệnh nào.
- Mỗi câu trả lời ghi vào **một file**, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c7-b1/answers/q1.txt
```

- 🔐 Chỉ **nhiệm vụ 7** cần sudo, vì Lynis phải đọc những file chỉ root mới xem được (`/etc/shadow`, cấu hình sudo, tham số kernel...). Chạy không có sudo, Lynis bỏ qua rất nhiều kiểm tra. Lynis chỉ **đọc và báo cáo**, không sửa gì trên máy. Nhiệm vụ 1–6 chạy bằng user thường.
- Chưa có Lynis thì cài trước: `sudo apt update && sudo apt install -y lynis` (cần Internet).

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

Làm trong thư mục lab cho gọn: `cd ~/lab/c7-b1`.

### Nhiệm vụ 1: Dịch vụ được bật thêm

So danh sách dịch vụ enabled của baseline với current. Ghi **tên unit** được bật thêm (ví dụ `abc.service`) vào `q1.txt`.

<details><summary>💡 Gợi ý 1</summary>Hai file đều do <code>systemctl</code> in ra nên đã cùng thứ tự. Dùng thẳng <code>diff baseline/services.txt current/services.txt</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Trong output của <code>diff</code>, dòng bắt đầu bằng <code>&gt;</code> chỉ có ở file thứ hai (current), dòng bắt đầu bằng <code>&lt;</code> chỉ có ở file thứ nhất (baseline).</details>

### Nhiệm vụ 2: Kiểm soát bảo mật bị tắt

Một dịch vụ **có trong baseline** nhưng không còn enabled nữa. Đó lại là một kiểm soát bảo mật mà `APPROVED.txt` ghi là bắt buộc. Ghi tên unit đó vào `q2.txt`.

<details><summary>💡 Gợi ý</summary>Vẫn là lệnh <code>diff</code> ở nhiệm vụ 1, lần này nhìn dòng bắt đầu bằng <code>&lt;</code>. Đọc lại dòng "bắt buộc bật" trong <code>baseline/APPROVED.txt</code>.</details>

### Nhiệm vụ 3: Cổng mới đang lắng nghe

So `ports.txt` của hai bên. Ghi **số cổng** mới xuất hiện (chỉ số, ví dụ `1234`) vào `q3.txt`.

<details><summary>💡 Gợi ý 1</summary>Thử <code>diff</code> trước: gần như dòng nào cũng khác! Lý do: thứ tự dòng của <code>ss</code> không cố định, và PID đổi sau mỗi lần khởi động lại. Bạn chỉ cần so <b>cột 4</b> (địa chỉ:cổng), và phải <code>sort</code> trước khi so.</details>
<details><summary>💡 Gợi ý 2</summary><code>comm -13 &lt;(awk '{print $4}' baseline/ports.txt | sort) &lt;(awk '{print $4}' current/ports.txt | sort)</code> in những dòng chỉ có ở current.</details>

### Nhiệm vụ 4: File SUID mới

Ghi **đường dẫn đầy đủ** của file SUID mới xuất hiện vào `q4.txt`.

<details><summary>💡 Gợi ý 1</summary><code>find</code> in file theo thứ tự trên đĩa, không theo bảng chữ cái, nên hai lần chụp có thứ tự khác nhau. Sắp xếp cả hai rồi mới so.</details>
<details><summary>💡 Gợi ý 2</summary><code>comm -13 &lt;(sort baseline/suid.txt) &lt;(sort current/suid.txt)</code>. Nhớ lại c2-b3 và GTFOBins: vì sao chương trình này có SUID là rất nguy hiểm?</details>

### Nhiệm vụ 5: Tài khoản mới

Ghi **tên** tài khoản có trong current nhưng chưa có trong baseline vào `q5.txt` (chỉ một tên).

<details><summary>💡 Gợi ý 1</summary><code>diff</code> trên cả dòng sẽ hiện thêm một dòng khác bị sửa (để dành cho phần Thử thách thêm). Muốn biết tài khoản nào <b>mới</b>, chỉ so cột tên (cột 1).</details>
<details><summary>💡 Gợi ý 2</summary><code>comm -13 &lt;(cut -d: -f1 baseline/passwd.txt | sort) &lt;(cut -d: -f1 current/passwd.txt | sort)</code></details>

### Nhiệm vụ 6: Kiểm kê dịch vụ trên Kali thật

Giờ quay về máy của bạn. Đếm số unit **`.service`** đang ở trạng thái `enabled` (tự bật khi khởi động) trên Kali, ghi **số** vào `q6.txt`.

<details><summary>💡 Gợi ý 1</summary>Xem mục 3 bài học. Nhớ thêm <code>--type=service</code>, nếu không sẽ đếm lẫn cả socket và timer.</details>
<details><summary>💡 Gợi ý 2</summary><code>systemctl list-unit-files --type=service --state=enabled --no-legend | wc -l</code>. Có <code>--no-legend</code> thì không bị đếm dòng tiêu đề và dòng tổng kết.</details>

### Nhiệm vụ 7: Audit Kali bằng Lynis (cần sudo)

Chạy Lynis và lưu báo cáo dạng máy đọc được vào thư mục lab. Lệnh mất khoảng 1–3 phút. Có `--quiet` nên màn hình gần như im lặng, cứ chờ đến khi hiện lại dấu nhắc lệnh:

```bash
sudo lynis audit system --quiet --report-file ~/lab/c7-b1/lynis-report.dat
sudo chown "$USER": ~/lab/c7-b1/lynis-report.dat
```

Lệnh thứ hai trả file báo cáo về cho bạn. Lynis chạy bằng root nên file đó đang thuộc root.

Từ file báo cáo, ghi:

- **Hardening index** (chỉ số, ví dụ `63`) vào `q7.txt`.
- **Số cảnh báo** (số dòng `warning[]=`) vào `q8.txt`.

<details><summary>💡 Gợi ý 1</summary>File báo cáo là văn bản dạng <code>khoá=giá trị</code>. Xem nhanh bằng <code>less ~/lab/c7-b1/lynis-report.dat</code>, gõ <code>/hardening</code> để tìm.</details>
<details><summary>💡 Gợi ý 2</summary><code>grep '^hardening_index=' ~/lab/c7-b1/lynis-report.dat</code> và <code>grep -c '^warning\[\]=' ~/lab/c7-b1/lynis-report.dat</code>. Dấu <code>\[\]</code> là để <code>grep</code> hiểu <code>[]</code> theo nghĩa đen.</details>

> 💡 Muốn xem kết quả đầy đủ trên màn hình (như ảnh mẫu trong bài học) thì chạy lại lệnh **không có** `--quiet`. Mỗi lần chạy sẽ ghi đè file báo cáo, nên chạy lại `chown` và cập nhật `q7.txt`, `q8.txt` nếu số đổi.

## 🏆 Thử thách thêm (không chấm điểm)

1. Trong `passwd.txt`, ngoài tài khoản mới còn **một tài khoản cũ bị sửa**. Đó là tài khoản nào, bị sửa gì, và vì sao nguy hiểm? (Gợi ý: cột 7.)
2. Dòng cổng mới ở nhiệm vụ 3 do tiến trình nào mở, nghe trên địa chỉ nào? Trả lời 8 câu hỏi về dịch vụ (mục 3 bài học) cho nó. Bạn sẽ xử lý theo hướng remediation nào?
3. Với một cảnh báo trong báo cáo Lynis, chạy `sudo lynis show details <MÃ-TEST>` (mã dạng `FIRE-4512`). Lynis khuyên gì? Bạn có nên làm theo **trên Kali** không, hay chỉ nên làm trên một server thật?
4. Tạo baseline cho chính Kali của bạn: chạy 4 lệnh trong `current/SNAPSHOT-INFO.txt` (bằng user thường, thêm `sudo` cho `ss -tlnpH`), lưu vào `~/kali-baseline/` (ngoài thư mục lab, để `reset` không xoá). Vài tuần sau chụp lại và so bằng `comm`.

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc gợi ý, sửa file câu trả lời rồi chấm lại, bao nhiêu lần cũng được. Nếu chưa có file báo cáo Lynis, Q7 và Q8 sẽ **chưa được chấm** (lab báo `[!]`). Làm xong nhiệm vụ 7 rồi chấm lại để có điểm đầy đủ.

## Dọn dẹp

```bash
bash lab.sh reset
```

Lệnh này xoá toàn bộ `~/lab/c7-b1`, kể cả file báo cáo Lynis. Lab không thay đổi gì ngoài thư mục đó. Gói `lynis` được giữ lại vì bạn sẽ còn dùng. Log riêng của Lynis ở `/var/log/lynis.log` là log bình thường của công cụ, không cần xoá.

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c7-b1`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.
