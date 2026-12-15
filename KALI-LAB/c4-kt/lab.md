# Lab c4-kt · Kiểm tra tổng hợp Course 4

> 📖 Ôn tập trước khi làm: [bai-hoc.md](../../course-04-tien-trinh-dich-vu/kiem-tra-tong-hop/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c4-kt`

> Tình huống: đêm nay bạn trực ca cho máy chủ **billing** (hệ thống hoá đơn) của công ty Hải Âu. Bản giả lập của máy chủ nằm ở `~/lab/c4-kt`. Ca trước để lại ghi chú: "Có tiến trình ghi log debug quên tắt, ổ log sắp đầy. Cần thêm một dịch vụ báo cáo, sửa lịch chạy, kiểm kê gói và sao lưu web trước khi bảo trì." Bạn có 60–90 phút để xử lý gọn mọi việc.

## Luật chơi

- Làm bài này **sau khi** đã xong cả 6 bài của Course 4.
- Thời gian gợi ý: **60–90 phút**.
- Lần làm đầu tiên **không mở lại bài học**. Chỉ được dùng `man <lệnh>` và `<lệnh> --help`.
- Đạt từ **80%** trở lên là qua Course 4.
- Mỗi mục ✗ khi chấm có ghi **mã bài** cần ôn, ví dụ `[c4-b3]`.
- Mỗi câu chỉ có **một gợi ý**. Nếu mở gợi ý, hãy tự trừ một chút điểm "Tự tin" khi ghi vào Excel.
- Bài này **không cần sudo**. Mọi thứ nằm trong `~/lab/c4-kt`, trừ vài câu chỉ **tra cứu** trên máy thật (`journalctl`, `systemctl`, `dpkg`).

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c4-kt
bash lab.sh setup
cd ~/lab/c4-kt
```

- Setup chạy nền vài tiến trình giả lập (chỉ là `bash` và `sleep`, vô hại) và ghi vài dòng log vào journal với tag `lab-c4kt-billing`.
- Các thư mục chính: `opt/billing/bin/` (chương trình), `var/log/` (log), `etc/cron.d/` (bản sao cron hệ thống), `srv/www/` (web), `backup/` (bản sao lưu), `units/` (nơi đặt unit file của bạn).
- Câu trả lời ghi vào `~/lab/c4-kt/answers/qX.txt`. Câu nào cần **nhiều giá trị** thì ghi **mỗi giá trị một dòng**, đúng thứ tự đề yêu cầu, ví dụ:

```bash
printf '%s\n' "giá trị dòng 1" "giá trị dòng 2" > ~/lab/c4-kt/answers/q1.txt
```

> ⚠️ Đừng mở `lab.sh` để xem đáp án. Làm theo **đúng thứ tự** câu: vài câu sau sẽ thay đổi dữ liệu mà câu trước cần.

## Nhiệm vụ

### Câu 1 · Tiến trình tên lạ · `[c4-b1]`

Trong danh sách tiến trình có một cái hiển thị tên `ops-agent`. Đây là agent giám sát, **không được dừng** nó. Hãy lập hồ sơ cho nó trong `q1.txt`:

- Dòng 1: **PID** của nó.
- Dòng 2: **đường dẫn đầy đủ** của file chương trình mà nó thật sự đang chạy.

<details><summary>💡 Gợi ý</summary>Tên hiển thị không phải tên chương trình, nên tìm theo cả dòng lệnh. Thư mục <code>/proc/&lt;PID&gt;/</code> có một symlink chỉ tới file thật.</details>

### Câu 2 · Ai sinh ra tiến trình ghi log? · `[c4-b1]`

Có một tiến trình đang chạy script `debug-writer.sh`. Ghi vào `q2.txt`:

- Dòng 1: **PPID** của nó.
- Dòng 2: **tên file script** mà tiến trình cha đang chạy (ví dụ `abc.sh`).

<details><summary>💡 Gợi ý</summary>Có PID rồi thì PPID nằm trong <code>ps -o</code> hoặc file <code>status</code> trong <code>/proc</code>. Sau đó xem dòng lệnh đầy đủ của tiến trình cha.</details>

### Câu 3 · Ổ log sắp đầy vì ai? · `[c4-b6 + c4-b1]`

Làm câu này **trước** câu 4 và 5. Ghi vào `q3.txt`:

- Dòng 1: **tên** thư mục con của `var/log/` đang chiếm nhiều dung lượng nhất (chỉ tên, ví dụ `abc`).
- Dòng 2: **PID** của tiến trình đang ghi log vào thư mục đó.

<details><summary>💡 Gợi ý</summary>Đo dung lượng từng thư mục con rồi sắp xếp. Đường dẫn file log mà tiến trình ghi vào nằm ngay trong dòng lệnh của nó.</details>

### Câu 4 · Dừng đúng tiến trình, đúng cách · `[c4-b1]`

Dừng tiến trình `debug-writer.sh` theo cách **lịch sự** để nó kịp ghi dòng kết thúc vào log. Yêu cầu:

- Chỉ dừng đúng tiến trình đó. `ops-agent` phải **vẫn đang chạy**.
- Không dùng tín hiệu không bắt được.

Không có file trả lời: lab kiểm tra trạng thái tiến trình và dòng cuối của log.

<details><summary>💡 Gợi ý</summary>Tín hiệu mặc định của <code>kill</code> là tín hiệu "xin dừng". Dừng xong, xem vài dòng cuối của file log để chắc chắn nó đã dọn dẹp.</details>

### Câu 5 · Nén log sau khi dừng · `[c4-b1 + c4-b6]`

Nén file `var/log/billing/debug-trace.log` bằng **gzip** thành `debug-trace.log.gz` ngay trong thư mục đó. File gốc không còn, chỉ còn bản `.gz`. Bản nén phải chứa cả dòng kết thúc mà tiến trình ghi ở câu 4.

<details><summary>💡 Gợi ý</summary>Nén khi tiến trình còn chạy thì nó sẽ tạo lại file log ngay. Lệnh <code>gzip</code> mặc định xoá file gốc; kiểm tra bản nén bằng <code>gzip -t</code> và <code>zcat ... | tail</code>.</details>

### Câu 6 · Viết unit file cho dịch vụ báo cáo · `[c4-b2]`

Tạo file `~/lab/c4-kt/units/billing-report.service` (chỉ viết file, **không** cài vào hệ thống) với yêu cầu:

- Phần `[Unit]`: có `Description=` (nội dung tuỳ bạn), khởi động sau `network.target`.
- Phần `[Service]`: chạy dưới user `billing`; lệnh chạy là script `report-api.sh` trong `~/lab/c4-kt/opt/billing/bin/`; tự khởi động lại **khi bị lỗi**.
- Phần `[Install]`: gắn vào `multi-user.target` khi enable.

<details><summary>💡 Gợi ý</summary>Mỗi yêu cầu là một dòng <code>Khoá=giá trị</code> trong đúng phần của nó. <code>ExecStart=</code> không hiểu dấu <code>~</code>: phải viết đường dẫn tuyệt đối (xem <code>echo $HOME</code>).</details>

### Câu 7 · Lỗi nào thật sự ở mức err? · `[c4-b3]`

Journal có vài thông điệp với tag `lab-c4kt-billing`, mỗi cái kèm một mã dạng `BIL-X-000`. Ghi vào `q7.txt` **mã** của thông điệp có mức **đúng bằng `err`** (không lấy mức nghiêm trọng hơn).

<details><summary>💡 Gợi ý</summary>Lọc theo tag, rồi lọc theo mức độ. Nhớ rằng lọc một mức đơn lẻ sẽ lấy luôn các mức nghiêm trọng hơn; hãy dùng dạng khoảng.</details>

### Câu 8 · Đọc log đã xoay vòng · `[c4-b3 + c4-b6]`

File `var/log/archive/messages.1.gz` là log dạng syslog đã được nén. Đếm số dòng thoả **cả ba** điều kiện:

- Ngày **Dec 12**, giờ từ `02:00:00` đến `02:59:59`.
- Do chương trình **đúng tên** `billing-api` ghi (không tính chương trình tên khác).
- Mức của dòng là `ERROR` (chữ ngay sau `billing-api[PID]:`).

Ghi con số vào `q8.txt`.

<details><summary>💡 Gợi ý</summary>Đọc thẳng file nén không cần giải nén, rồi lọc nhiều lần bằng pipe. Cẩn thận với dòng có chữ <code>ERROR</code> nằm giữa câu và chương trình có tên bắt đầu giống <code>billing-api</code>.</details>

### Câu 9 · Ba lịch cron · `[c4-b4]`

Ghi vào `q9.txt` **5 trường thời gian** cho mỗi lịch sau, mỗi lịch một dòng, đúng thứ tự:

1. 23 giờ 45 phút, từ **thứ 2 đến thứ 6**.
2. Mỗi **10 phút**, chỉ trong khung từ 8:00 đến 17:50, mọi ngày.
3. 2 giờ 30 sáng **ngày 1 và ngày 15** hằng tháng.

<details><summary>💡 Gợi ý</summary>Thứ tự 5 trường là phút, giờ, ngày, tháng, thứ. Dùng <code>*/n</code>, <code>a-b</code>, <code>a,b</code>. Ghi bằng ngoặc đơn để shell không bung dấu <code>*</code>.</details>

### Câu 10 · Lịch chạy không an toàn · `[c4-b4]`

`etc/cron.d/` là bản sao các file cron hệ thống. Một mục trong đó chạy (bằng root) một script nằm trong thư mục mà **ai cũng ghi được**: bất kỳ user nào cũng có thể thay script đó.

1. Ghi **tên file** trong `etc/cron.d/` chứa mục đó vào `q10.txt`.
2. Sửa quyền **thư mục** chứa script để user khác không ghi được nữa. Không xoá, không đổi tên script.

<details><summary>💡 Gợi ý</summary>Đọc từng file để lấy đường dẫn script (cột thứ 7, vì có trường user), bỏ qua dòng ghi chú. Rồi kiểm tra quyền thư mục chứa script bằng <code>ls -ld</code> hoặc <code>find -perm</code>.</details>

### Câu 11 · Lệnh logger đến từ đâu? · `[c4-b5]`

Trên máy Kali **thật** của bạn, ghi vào `q11.txt`:

- Dòng 1: tên **gói** sở hữu file chương trình `logger`.
- Dòng 2: **phiên bản gói** đó đang cài, đúng như dpkg báo.

<details><summary>💡 Gợi ý</summary>Trước tiên tìm đường dẫn đầy đủ của lệnh, rồi hỏi dpkg xem file đó thuộc gói nào. Phiên bản gói lấy từ <code>dpkg-query</code>, không phải từ <code>logger --version</code>.</details>

### Câu 12 · Hồ sơ dịch vụ journald · `[c4-b2 + c4-b5]`

Dịch vụ `systemd-journald` ghi mọi log bạn đọc ở câu 7. Trên máy thật, ghi vào `q12.txt`:

- Dòng 1: đúng chữ mà lệnh kiểm tra "tự chạy khi khởi động" của systemctl in ra cho dịch vụ này.
- Dòng 2: **đường dẫn đầy đủ** của unit file của nó.
- Dòng 3: tên **gói** sở hữu unit file đó.

<details><summary>💡 Gợi ý</summary>Dòng <code>Loaded:</code> của <code>systemctl status</code> (hoặc dòng đầu của <code>systemctl cat</code>) cho biết unit file nằm đâu. Có đường dẫn rồi thì tra gói như câu 11.</details>

### Câu 13 · Sao lưu web trước bảo trì · `[c4-b6]`

Tạo bản sao lưu gzip `~/lab/c4-kt/backup/www-full.tar.gz` của thư mục `srv/www/`:

- Đường dẫn bên trong file nén bắt đầu bằng `www/` (không phải `srv/www/`).
- **Bỏ qua** thư mục `www/cache/` (dữ liệu tạm, tạo lại được).

Kiểm tra lại: `gzip -t` không báo lỗi, `tar -tzf` thấy `www/index.html` và không thấy `cache`.

<details><summary>💡 Gợi ý</summary>Chuyển vào thư mục cha trước khi đóng gói (hoặc dùng <code>-C</code>) và thêm tuỳ chọn loại trừ của <code>tar</code>.</details>

### Câu 14 · Khôi phục bảng thuế · `[c4-b6]`

File `srv/www/config/tax-rates.csv` đã bị xoá nhầm. Bản sao lưu cũ `backup/www-2026-12-01.tar.gz` có nó, nhưng được tạo từ cấu trúc thư mục **khác** hiện tại. Khôi phục **đúng một file** đó về `srv/www/config/tax-rates.csv`. Không được làm trang `promo-2025.html` (đã gỡ có chủ đích) xuất hiện lại trong `srv/www/`.

<details><summary>💡 Gợi ý</summary>Luôn liệt kê file nén trước để biết đường dẫn bên trong. <code>tar</code> có thể in một file ra màn hình, và bạn có thể chuyển hướng nó vào đúng chỗ.</details>

## Chấm điểm

```bash
cd ~/learn-linux/c4-kt
bash lab.sh check
```

Mục ✗ có ghi mã bài cần ôn. Sửa rồi chấm lại bao nhiêu lần cũng được. Lỡ dừng sai tiến trình hay dùng sai tín hiệu ở câu 4 thì chạy lại `bash lab.sh setup` (câu trả lời cũ sẽ bị xoá).

## Dọn dẹp

```bash
bash lab.sh reset
```

Reset dừng mọi tiến trình giả lập còn sót và xoá `~/lab/c4-kt`. Các dòng log đã ghi vẫn nằm trong journal; chúng vô hại và tự bị dọn theo chính sách của journald.

## Sau khi xong

- Mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, ghi điểm vào dòng `c4-kt` (Điểm lab, Độ khó, Tự tin, Giờ thực tế, ghi chú chỗ vướng).
- **Dưới 80%**: ôn lại các bài có nhãn ở mục ✗, rồi `bash lab.sh setup` và làm lại từ đầu.
- **Từ 80% trở lên**: mở Claude Code tại `D:\learn linux` và chạy `/danh-gia-course 4`.

🎭 Muốn thử sức thêm: [c4-th · Tình huống Course 4](../c4-th/lab.md), 3 sự cố chỉ có triệu chứng, bạn tự xoay xở.

➡️ Course tiếp theo: [Course 5 · Mạng trên Linux](../../course-05-mang-tren-linux/README.md)
