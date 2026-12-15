# Lab c1-kt · Kiểm tra tổng hợp Course 1

> 📖 Ôn tập trước khi làm: [bai-hoc.md](../../course-01-nen-tang-kali/kiem-tra-tong-hop/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c1-kt`

> Tình huống: bạn vừa nhận bàn giao thư mục dữ liệu `~/lab/c1-kt/kho/` từ người quản trị cũ. Trong đó có cấu hình, log, bản sao lưu, tài liệu và vài script vận hành. Máy chủ cũ `10.20.30.40` sắp bị tắt, máy mới là `10.20.30.41`. Việc của bạn: kiểm kê, xác minh, sắp xếp lại và sửa file cấu hình chính. Mọi thứ đã sắp xếp đưa vào `~/lab/c1-kt/da-sap-xep/`.

## Luật chơi

- Làm sau khi đã xong cả 6 bài `c1-b1` → `c1-b6`.
- Thời gian gợi ý: **60–90 phút**.
- Lần đầu làm, **không mở lại bài học**. Chỉ dùng `man`, `--help` và những gì bạn nhớ.
- Đạt từ **80%** (12/14 câu) là qua Course 1.
- Mỗi mục ✗ khi chấm có ghi mã bài, ví dụ `[c1-b5]`. Đó là bài bạn cần ôn.
- Mỗi câu chỉ có **một gợi ý**. Mở gợi ý thì khi ghi Excel, tự trừ bớt một chút ở cột "Tự tin".

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c1-kt
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c1-kt`. Dữ liệu bàn giao ở `~/lab/c1-kt/kho/`.
- Câu trả lời dạng chữ ghi vào `~/lab/c1-kt/answers/qX.txt`. Câu nào hỏi danh sách thì ghi **mỗi giá trị một dòng** (thứ tự không quan trọng).
- Nhiều câu chấm theo **trạng thái** (thư mục, file đã chuyển, file đã sửa). Làm theo thứ tự câu sẽ dễ hơn.

> ⚠️ Đừng mở `lab.sh` để xem đáp án.

## Nhiệm vụ

### Câu 1 · Tra cứu tuỳ chọn · `[c1-b1]`

Bạn sắp so sánh các file cấu hình. Tuỳ chọn ngắn nào của `diff` giúp **bỏ qua khác biệt chữ hoa/chữ thường**? Ghi tuỳ chọn đó (ví dụ dạng `-x`) vào `q1.txt`.

<details><summary>💡 Gợi ý</summary>Mở tài liệu của <code>diff</code>, tìm từ "case".</details>

### Câu 2 · Lệnh nào nằm sẵn trong shell? · `[c1-b1]`

Trong 8 lệnh sau: `cd`, `find`, `pwd`, `sha256sum`, `echo`, `strings`, `type`, `grep`, lệnh nào là **builtin** của shell (không phải file chương trình riêng)? Ghi tên các lệnh đó vào `q2.txt`, mỗi tên một dòng.

<details><summary>💡 Gợi ý</summary>Có một lệnh trả lời được "X là builtin, alias hay file chương trình". Chạy nó cho từng lệnh.</details>

### Câu 3 · Thư mục bàn giao · `[c1-b2]`

Người quản trị cũ để ghi chú trong một **thư mục ẩn** nằm ngay trong `kho/`. Đếm số mục (file và thư mục, **kể cả mục ẩn**, không tính `.` và `..`) nằm trực tiếp trong thư mục đó, không đệ quy. Ghi con số vào `q3.txt`.

<details><summary>💡 Gợi ý</summary><code>ls</code> thường không cho thấy thư mục này. Có một tuỳ chọn của <code>ls</code> hiện file ẩn nhưng bỏ <code>.</code> và <code>..</code>.</details>

### Câu 4 · Đường dẫn tương đối · `[c1-b2]`

Bạn đang đứng ở `kho/log/web/`. Ghi **đường dẫn tương đối** từ đó tới file `sha256-ban-chuan.txt` trong thư mục bàn giao ở Câu 3 vào `q4.txt`. Không dùng `/` ở đầu, không dùng `~`.

<details><summary>💡 Gợi ý</summary>Đếm xem cần lên mấy cấp để về tới <code>kho/</code>. Thử lại bằng <code>cat</code> với đúng đường dẫn đó khi đang đứng trong <code>kho/log/web/</code>.</details>

### Câu 5 · Dựng chỗ chứa mới · `[c1-b3]`

Tạo trong `~/lab/c1-kt/da-sap-xep/` đủ 4 thư mục sau (nên dùng **một** lệnh):

- `log-cu/2023`
- `log-cu/2024`
- `can-sua`
- `sao-luu-chuan`

<details><summary>💡 Gợi ý</summary><code>mkdir</code> với tuỳ chọn tạo luôn thư mục cha, kết hợp dấu <code>{ , }</code> lồng nhau.</details>

### Câu 6 · Dọn log cũ · `[c1-b3]`

Trong `kho/log/` có log theo tháng, tên dạng `app-NĂM-THÁNG.log` (tháng có **2 chữ số**), và hai file tổng hợp năm `app-2023-tong-hop.log`, `app-2024-tong-hop.log`.

- Chuyển mọi log **theo tháng** của năm 2023 vào `da-sap-xep/log-cu/2023/`.
- Chuyển mọi log **theo tháng** của năm 2024 vào `da-sap-xep/log-cu/2024/`.
- Hai file tổng hợp năm và log năm 2025 phải **ở lại** `kho/log/`.

<details><summary>💡 Gợi ý</summary>Dấu <code>*</code> sẽ bắt luôn file tổng hợp. Có một ký tự wildcard khớp đúng một ký tự. Chạy <code>ls</code> với mẫu trước khi <code>mv</code>.</details>

### Câu 7 · Lối tắt tới cấu hình chính · `[c1-b3]`

Tạo symlink `~/lab/c1-kt/cau-hinh-chinh` trỏ tới file `kho/cau-hinh/app.conf`.

<details><summary>💡 Gợi ý</summary>Nhớ thứ tự tham số: đích trước, tên link sau. Dùng đường dẫn tuyệt đối cho đích để khỏi bị link gãy.</details>

### Câu 8 · File tạm của vim · `[c1-b5 + c1-b3]`

vim bị tắt ngang để lại vài file `.swp` (file ẩn) rải rác trong `kho/`. Xoá **mọi** file có đuôi `.swp` trong `kho/` (đệ quy). Không xoá bất kỳ file nào khác, kể cả file có chữ `swp` ở giữa tên.

<details><summary>💡 Gợi ý</summary>Liệt kê trước bằng lệnh tìm theo tên (nó thấy cả file ẩn và thư mục con), xem đúng rồi mới xoá.</details>

### Câu 9 · Tài liệu mang đuôi giả · `[c1-b4]`

Trong `kho/tai-lieu/` có vài file mà **loại thật** không khớp với **đuôi** của nó (ví dụ đuôi `.pdf` nhưng nội dung không phải PDF). Ghi tên các file đó vào `q9.txt`, mỗi tên một dòng.

<details><summary>💡 Gợi ý</summary>Đừng tin đuôi. Có một lệnh đọc magic bytes và cho biết loại thật của từng file.</details>

### Câu 10 · Bản sao lưu chuẩn · `[c1-b4 + c1-b5 + c1-b3]`

File `sha256-ban-chuan.txt` (Câu 4) chứa hash SHA-256 của bản sao lưu CSDL **chuẩn**. Các bản `*.tar.gz` nằm rải rác trong `kho/sao-luu/` và thư mục con, kể cả thư mục ẩn.

1. Tìm bản có hash khớp. Ghi **tên file** (không kèm đường dẫn) vào `q10.txt`.
2. Sao chép bản đó vào `da-sap-xep/sao-luu-chuan/`, **giữ nguyên thời gian sửa** của bản gốc. Bản gốc phải còn nguyên chỗ cũ.

<details><summary>💡 Gợi ý</summary>Tìm mọi file <code>*.tar.gz</code> đệ quy, tính hash cho tất cả, rồi lọc theo hash chuẩn. Khi sao chép, nhớ tuỳ chọn giữ thời gian.</details>

### Câu 11 · Kết nối không mã hoá · `[c1-b4 + c1-b5]`

`kho/cong-cu/dong-bo.bin` là chương trình đồng bộ dữ liệu (file nhị phân). Bên trong có vài địa chỉ web. Một địa chỉ dùng `http://` (không mã hoá). Ghi **nguyên địa chỉ đó** vào `q11.txt`.

<details><summary>💡 Gợi ý</summary>Đừng <code>cat</code> file nhị phân. Rút các chuỗi đọc được ra trước, rồi lọc chuỗi bắt đầu bằng <code>http://</code>.</details>

### Câu 12 · Ai sửa cấu hình sau bàn giao? · `[c1-b5 + c1-b4]`

File `.moc-ban-giao` trong thư mục bàn giao mang đúng thời điểm bàn giao. Sau thời điểm đó, có **một** file `.conf` trong `kho/cau-hinh/` bị sửa (không tính `app.conf` nếu bạn đã sửa nó ở Câu 14). Bản gốc của mọi file cấu hình nằm ở `kho/sao-luu/cau-hinh-goc/` (cùng tên).

So file bị sửa với bản gốc của nó. Ghi **dòng hiện tại** (dòng mới, trong file đang dùng) vào `q12.txt`.

<details><summary>💡 Gợi ý</summary>Tìm file sửa sau một file mốc, rồi so hai phiên bản. Dòng của file thứ hai trong lệnh so sánh có dấu riêng ở đầu.</details>

### Câu 13 · Script còn trỏ máy chủ cũ · `[c1-b5 + c1-b3]`

Một số script trong `kho/cong-cu/` (có cả script ẩn) vẫn ghi địa chỉ máy chủ cũ `10.20.30.40`. Chuyển **đúng các script đó** vào `da-sap-xep/can-sua/`. Các file khác ở lại `kho/cong-cu/`.

<details><summary>💡 Gợi ý</summary>Tìm theo nội dung, đệ quy, chỉ in tên file. Wildcard <code>*</code> của shell không bắt file ẩn, còn lệnh tìm nội dung đệ quy thì có.</details>

### Câu 14 · Sửa cấu hình chính · `[c1-b6]`

Mở `kho/cau-hinh/app.conf` bằng **vim** hoặc **nano** và làm đủ 3 việc:

1. Đổi **mọi** chỗ `10.20.30.40` thành `10.20.30.41`.
2. Xoá hẳn dòng `debug=true`.
3. Thêm một dòng **ở cuối file**: `nguoi_phu_trach=<tên user của bạn>` (tên user là kết quả lệnh `whoami`, ví dụ `nguoi_phu_trach=kali`).

Giữ nguyên các dòng khác. Không xoá hay thay `app.conf` bằng file khác.

<details><summary>💡 Gợi ý</summary>vim: lệnh thay thế trên mọi dòng dùng <code>%</code> và cờ <code>g</code>; xoá dòng ở Normal; <code>G</code> rồi <code>o</code> để thêm dòng cuối. nano: tìm và thay thế rồi chọn thay tất cả.</details>

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì xem mã bài trong ngoặc vuông, sửa rồi chấm lại.

## Dọn dẹp

```bash
bash lab.sh reset
```

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c1-kt`:

- Ghi điểm (%), độ khó, mức tự tin (trừ bớt nếu đã mở gợi ý) và ghi chú chỗ vướng.
- **Dưới 80%**: ôn lại các bài có mã trong mục ✗, rồi `bash lab.sh setup` và làm lại từ đầu.
- **Từ 80% trở lên**: bạn đã qua Course 1. Mở Claude Code tại `D:\learn linux` và gõ `/danh-gia-course 1`.

🎭 Muốn thử sức thêm: [c1-th · Tình huống Course 1](../c1-th/lab.md), 3 sự cố chỉ có triệu chứng, bạn tự xoay xở.

➡️ Course tiếp theo: [Course 2 · Người dùng, quyền & kiểm soát truy cập](../../course-02-nguoi-dung-va-quyen/README.md).
