# Lab c7-kt · Kiểm tra tổng hợp Course 7

> 📖 Ôn tập trước khi làm: [bai-hoc.md](../../course-07-phong-thu-linux-security-plus/kiem-tra-tong-hop/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c7-kt`

> Tình huống: bạn là chuyên viên SOC của công ty **Sao Mai**. Đêm qua máy chủ `api03` bật cảnh báo: có người sửa cấu hình SSH và sudo, và một tiến trình lạ đang nghe trên máy. Trưởng ca giao bạn xử lý trọn gói: đọc báo cáo hardening, ưu tiên bản vá, sửa chính sách mật khẩu, đọc log audit, kiểm tra toàn vẹn file, kiểm tra chứng chỉ TLS, rồi thu chứng cứ và ngăn chặn tiến trình lạ. Bản sao hiện vật của `api03` nằm ở `~/lab/c7-kt`. Tiến trình lạ chạy ngay trên Kali của bạn (vô hại, do lab tạo).

## Luật chơi

- Làm bài này **sau khi** đã xong cả 6 bài của Course 7.
- Thời gian gợi ý: **60–90 phút**.
- Lần làm đầu tiên **không mở lại bài học**. Chỉ được dùng `man <lệnh>` và `<lệnh> --help`.
- Đạt từ **80%** trở lên là qua Course 7.
- Mỗi mục ✗ khi chấm có ghi **mã bài** cần ôn, ví dụ `[c7-b3]`.
- Mỗi câu chỉ có **một gợi ý**. Nếu mở gợi ý, hãy tự trừ một chút điểm "Tự tin" khi ghi vào Excel.
- Bài này **không cần sudo**. Mọi file nằm trong `~/lab/c7-kt`. Hai dịch vụ của lab là `openssl s_server`, chỉ nghe trên `127.0.0.1` (cổng `18780` và `18781`).

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c7-kt
bash lab.sh setup
cd ~/lab/c7-kt
```

```text
~/lab/c7-kt/
├── hien-vat/      lynis-report.dat, vuln-scan.csv, doc/ (changelog), etc/security/ (bản sao để sửa),
│                  chage-l.txt, audit/audit.log
├── may-chu/       bản sao thư mục etc/ hiện tại của api03
├── baseline/      ban-A.sha256, ban-B.sha256, baseline-chinh-thuc.sig, soc-lead.pub, GHI-CHU.txt
├── pki/           saomai-root-ca.crt (Root CA của công ty)
├── evidence/      nơi bạn lưu chứng cứ
└── answers/       nơi ghi câu trả lời q1.txt ... q14.txt
```

- Câu nào cần **nhiều giá trị** thì ghi **mỗi giá trị một dòng**, đúng thứ tự đề yêu cầu, ví dụ:

```bash
printf '%s\n' "giá trị dòng 1" "giá trị dòng 2" > ~/lab/c7-kt/answers/q1.txt
```

- Mã CVE trong lab là **hư cấu** (năm 2099).

> ⚠️ Đừng mở `lab.sh` để xem đáp án. **Không dừng tiến trình nào** trước câu 13. Dịch vụ TLS cổng `18780` là dịch vụ thật của công ty: không được dừng nó.

## Nhiệm vụ

### Câu 1 · Đọc báo cáo Lynis · `[c7-b1]`

Lynis đã audit `api03`, báo cáo ở `hien-vat/lynis-report.dat`. Ghi vào `q1.txt`:

- Dòng 1: **hardening index** (chỉ số).
- Dòng 2: **số cảnh báo (warning)** trong báo cáo.

<details><summary>💡 Gợi ý</summary>Báo cáo có dạng <code>khoá=giá trị</code>. Chữ "warning" còn xuất hiện ở vài dòng không phải cảnh báo. Chỉ đếm những dòng <b>bắt đầu</b> bằng khoá của cảnh báo.</details>

### Câu 2 · Cảnh báo về khoá tài khoản · `[c7-b1 + c7-b3]`

Một warning nói máy chưa khoá tài khoản sau nhiều lần đăng nhập sai.

1. Ghi **mã test** của warning đó (dạng `ABCD-1234`) vào `q2.txt`.
2. Sửa bản sao `hien-vat/etc/security/faillock.conf` theo chính sách của công ty:
   - Sai **5** lần thì khoá.
   - Chỉ đếm các lần sai trong **900** giây.
   - Khoá trong **900** giây.
   - Khoá **cả root**.

<details><summary>💡 Gợi ý</summary>Mã test nằm ngay sau dấu <code>=</code>, trước dấu <code>|</code> đầu tiên. Trong file faillock, các dòng mẫu đang bị chú thích bằng <code>#</code>, nên chưa có tác dụng. Một thiết lập là cờ, đứng một mình trên dòng.</details>

### Câu 3 · Chính sách độ mạnh mật khẩu · `[c7-b3]`

Sửa bản sao `hien-vat/etc/security/pwquality.conf` theo chính sách mới (dựa trên NIST SP 800-63B-4):

- Mật khẩu dài **ít nhất 15** ký tự.
- **Không** ép thành phần ký tự (chữ HOA, số, ký hiệu): không được còn thiết lập nào ép thành phần.
- Bật kiểm tra từ điển và kiểm tra tên user.
- Cấm từ riêng của công ty: có `saomai` trong danh sách từ cấm.
- Áp dụng cả khi root đặt mật khẩu.

Không có file trả lời: lab đọc thẳng file cấu hình.

<details><summary>💡 Gợi ý</summary>Đối chiếu từng dòng của file cũ với bảng NIST trong bài c7-b3. Có <b>hai</b> loại thiết lập ép thành phần: một cái đếm số loại ký tự, các cái còn lại có giá trị âm.</details>

### Câu 4 · Tài khoản nhà thầu · `[c7-b3]`

`hien-vat/chage-l.txt` là kết quả `chage -l` của 4 tài khoản. Với tài khoản nhà thầu **`ctv.hai`**, ghi vào `q4.txt`:

- Dòng 1: ngày **cả tài khoản** hết hạn, dạng `YYYY-MM-DD`.
- Dòng 2: số ngày **cảnh báo** trước khi mật khẩu hết hạn.

<details><summary>💡 Gợi ý</summary>Có hai dòng "expires" dễ nhầm: một dòng nói về mật khẩu, một dòng nói về tài khoản. <code>date -d "&lt;ngày&gt;" +%F</code> đổi ngày sang dạng YYYY-MM-DD.</details>

### Câu 5 · Finding báo nhầm · `[c7-b2]`

Scanner gửi `hien-vat/vuln-scan.csv`. Thư mục `hien-vat/doc/<gói>/` có changelog **mới nhất trên kho** của ba gói (có thể chứa phiên bản mới hơn bản đang cài). Đúng **một** finding là false positive do Debian đã backport bản vá vào bản đang cài. Ghi vào `q5.txt`:

- Dòng 1: **mã finding** đó (dạng `F0x`).
- Dòng 2: **phiên bản gói Debian** đầu tiên chứa bản vá (bằng chứng).

<details><summary>💡 Gợi ý</summary>Changelog có nhắc CVE chưa đủ: phải so phiên bản chứa bản vá (dòng tiêu đề ngay trên CVE) với cột <code>installed</code>. Bản vá nằm ở bản <b>mới hơn</b> bản đang cài thì máy vẫn còn lỗ hổng. <code>dpkg --compare-versions</code> giúp so cho chắc.</details>

### Câu 6 · Thứ tự xử lý · `[c7-b2]`

Theo quy tắc của nhóm: bỏ finding báo nhầm; `kev = yes` đứng trước mọi `kev = no`; cùng nhóm thì **EPSS** cao trước; EPSS bằng nhau thì **CVSS** cao trước. Ghi **4 mã finding** cần xử lý trước, đúng thứ tự, mỗi mã một dòng, vào `q6.txt`.

<details><summary>💡 Gợi ý</summary><code>sort</code> với <code>-t,</code> và nhiều khoá <code>-k</code> làm được cả ba tiêu chí một lúc. Cột EPSS và CVSS là số thập phân.</details>

### Câu 7 · Baseline nào đáng tin? · `[c7-b5]`

Thư mục `baseline/` có **hai** bản baseline A và B. Chỉ một bản là bản chính thức do trưởng nhóm SOC ký (`baseline-chinh-thuc.sig`, khoá công khai `soc-lead.pub`). Bản còn lại do kẻ xâm nhập dựng lại để che dấu vết. Ghi **một chữ cái** `A` hoặc `B` của bản đáng tin vào `q7.txt`.

<details><summary>💡 Gợi ý</summary>Xác minh chữ ký với từng bản. Chữ ký số dùng khoá công khai để xác minh, không phải khoá riêng.</details>

### Câu 8 · File bị động chạm · `[c7-b4 + c7-b5]`

Dùng **bản baseline đáng tin** ở câu 7 để kiểm tra `may-chu/`. Ghi vào `q8.txt` **mọi** file bị sửa nội dung **và** mọi file mới xuất hiện sau baseline, mỗi file một dòng, dạng đường dẫn tính từ `may-chu/` (ví dụ `etc/hosts`).

<details><summary>💡 Gợi ý</summary>Đường dẫn trong baseline là tương đối, nên phải đứng đúng thư mục trước khi kiểm tra. Kiểm tra hash không bao giờ thấy file <b>mới</b>: phải so thêm danh sách file. Đừng tin thời gian sửa file.</details>

### Câu 9 · Ai đã sửa sudoers? · `[c7-b4]`

`hien-vat/audit/audit.log` là log auditd thô của `api03`. Baseline chính thức chụp lúc **2026-12-05 01:00 UTC**. Tìm sự kiện **ghi thành công** vào `/etc/sudoers.d/90-ops` **sau** mốc đó. Ghi vào `q9.txt`:

- Dòng 1: **key** của rule đã bắt sự kiện.
- Dòng 2: **tên user** đã đăng nhập ban đầu (người đứng sau, không phải `root`).
- Dòng 3: **đường dẫn đầy đủ** của chương trình đã ghi file.

Lưu ý: log thô chỉ ghi **số** UID. Tra tên trong `may-chu/etc/passwd` của `api03`, không phải `/etc/passwd` của Kali. Nếu Kali có `auditd`, `ausearch -if <file>` đọc được file này; nhưng `-i` dịch UID theo máy **của bạn**, nên tên có thể sai.

<details><summary>💡 Gợi ý</summary>Bản ghi <code>type=SYSCALL</code> có đủ <code>success</code>, <code>auid</code>, <code>exe</code>, <code>key</code>. Có một lần thử thất bại và một lần ghi từ trước mốc baseline: loại cả hai. Số trong <code>msg=audit(...)</code> là giây Unix, <code>date -u -d @&lt;số&gt;</code> đổi ra ngày giờ.</details>

### Câu 10 · Chứng chỉ của dịch vụ nội bộ · `[c7-b5]`

Dịch vụ TLS của `api03.saomai.lab` chạy ở `127.0.0.1:18780`. Kết nối tới nó bằng `openssl`, tin Root CA `pki/saomai-root-ca.crt`, gửi đúng tên máy chủ (SNI). Ghi vào `q10.txt`:

- Dòng 1: **CN của bên phát hành** (Issuer) chứng chỉ máy chủ (chỉ phần sau `CN=`).
- Dòng 2: **ngày hết hạn** của chứng chỉ, dạng `YYYY-MM-DD`.
- Dòng 3: số trong **`Verify return code`**.

Tự nghĩ thêm: vì sao mã không phải `0` dù Root CA là thật? Máy chủ cần sửa gì?

<details><summary>💡 Gợi ý</summary>Nhớ thêm <code>&lt;/dev/null</code> để lệnh không chờ nhập. Chứng chỉ máy chủ có thể lấy từ output rồi đưa qua <code>openssl x509</code> để đọc issuer và ngày.</details>

### Câu 11 · Ai đang nghe cổng lạ? · `[c7-b6]`

Trên Kali của bạn có một tiến trình nghe cổng **`18781`**. Tên hiển thị của nó trông như luồng kernel. Ghi vào `q11.txt`:

- Dòng 1: **PID** của nó.
- Dòng 2: **đường dẫn tuyệt đối** của file chương trình thật mà nó đang chạy.

<details><summary>💡 Gợi ý</summary>Lệnh liệt kê cổng đang nghe in cả PID (cho tiến trình của chính bạn). Tên hiển thị có thể giả; symlink trong <code>/proc/&lt;PID&gt;/</code> thì không.</details>

### Câu 12 · Chứng chỉ của tiến trình lạ · `[c7-b5 + c7-b6]`

Tiến trình ở câu 11 cũng nói TLS. Kết nối tới `127.0.0.1:18781`, vẫn tin Root CA của công ty. Ghi vào `q12.txt`:

- Dòng 1: **CN của Subject** trong chứng chỉ nó đưa ra.
- Dòng 2: số trong **`Verify return code`**.

Tự nghĩ thêm: mã đó cho biết gì về chứng chỉ này?

<details><summary>💡 Gợi ý</summary>Cùng kiểu lệnh như câu 10. So Subject với Issuer của chứng chỉ này, rồi tra mã lỗi trong bảng ở bài c7-b5.</details>

### Câu 13 · Thu chứng cứ rồi mới ngăn chặn · `[c7-b6]`

Làm **đúng thứ tự** sau, mọi file nằm trong `evidence/`:

1. Lưu danh sách **kết nối mạng** (cả cổng đang nghe, kèm tiến trình) vào `evidence/01-ket-noi.txt`.
2. **Sau đó** lưu danh sách **mọi tiến trình** với dòng lệnh đầy đủ vào `evidence/02-tien-trinh.txt`.
3. Giữ một bản sao **file chương trình** của tiến trình lạ vào `evidence/mau.bin`.
4. Tạo `evidence/SHA256SUMS` chứa hash SHA-256 của **ba** file trên (chạy lệnh trong thư mục `evidence/`).
5. Cuối cùng mới **dừng** tiến trình lạ. Dịch vụ cổng `18780` phải **vẫn chạy**.

Không có file trả lời: lab kiểm tra các file chứng cứ và trạng thái tiến trình.

<details><summary>💡 Gợi ý</summary>Thứ tự theo order of volatility: kết nối mạng mất trước, rồi tới tiến trình. Bản sao mẫu lấy qua <code>/proc</code> trước khi <code>kill</code>. Dừng đúng PID của câu 11, rồi kiểm tra lại cổng.</details>

### Câu 14 · Order of volatility · `[c7-b6]`

Ở một sự cố khác, bạn cần thu các nguồn dữ liệu sau:

- **A.** Ảnh toàn bộ ổ đĩa
- **B.** Danh sách kết nối mạng đang mở
- **C.** Bản sao lưu (backup) của tuần trước
- **D.** Nội dung RAM
- **E.** Log đã gửi về SIEM ở máy khác
- **F.** Danh sách tiến trình đang chạy

Ghi các **chữ cái** theo thứ tự nên thu (dễ mất nhất trước), **mỗi chữ một dòng**, vào `q14.txt`.

<details><summary>💡 Gợi ý</summary>Hỏi với từng nguồn: nó mất khi nào? Khi kết nối đóng, khi tắt máy, khi tiến trình bị dừng, hay gần như không bao giờ?</details>

## Chấm điểm

```bash
cd ~/learn-linux/c7-kt
bash lab.sh check
```

Mục ✗ có ghi mã bài cần ôn. Sửa rồi chấm lại bao nhiêu lần cũng được. Lỡ dừng tiến trình lạ trước khi thu chứng cứ, hoặc lỡ dừng dịch vụ cổng `18780`, thì chạy lại `bash lab.sh setup` (câu trả lời cũ sẽ bị xoá).

## Dọn dẹp

```bash
bash lab.sh reset
```

Reset dừng cả hai dịch vụ `openssl s_server` của lab và xoá `~/lab/c7-kt`. Lab không thay đổi gì ngoài thư mục đó.

## Sau khi xong

- Mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, ghi điểm vào dòng `c7-kt` (Điểm lab, Độ khó, Tự tin, Giờ thực tế, ghi chú chỗ vướng).
- **Dưới 80%**: ôn lại các bài có nhãn ở mục ✗, rồi `bash lab.sh setup` và làm lại từ đầu.
- **Từ 80% trở lên**: mở Claude Code tại `D:\learn linux` và chạy `/danh-gia-course 7`.

🎉 Chúc mừng bạn đã hoàn thành toàn bộ giáo trình Linux cho Cybersecurity trên Kali! Từ đây, hãy luyện tiếp trên các nền tảng hợp pháp và giữ thói quen phòng thủ mỗi ngày.

🎭 Muốn thử sức thêm: [c7-th · Tình huống Course 7](../c7-th/lab.md), 3 sự cố chỉ có triệu chứng, bạn tự xoay xở.
