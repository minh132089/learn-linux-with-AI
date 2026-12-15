# Lab c6-kt · Kiểm tra tổng hợp Course 6

> 📖 Ôn tập trước khi làm: [bai-hoc.md](../../course-06-bash-va-hardening/kiem-tra-tong-hop/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c6-kt`

> Tình huống: bạn vừa nhận quản trị máy chủ **app01** của công ty Sông Hồng. Bản giả lập của máy nằm ở `~/lab/c6-kt`. Trưởng nhóm giao việc: "Viết vài script để kiểm tra máy tự động. Chuyển đăng nhập SSH sang khoá, khoá chặt cấu hình SSH. Soạn bộ rule tường lửa mới chỉ mở đúng các cổng đang dùng." Mọi script phải trả **mã thoát** rõ ràng để hệ thống giám sát gọi lại được.

## Luật chơi

- Làm bài này **sau khi** đã xong mọi bài của Course 6.
- Thời gian gợi ý: **60–90 phút**.
- Lần làm đầu tiên **không mở lại bài học**. Chỉ được dùng `man <lệnh>` và `<lệnh> --help`.
- Đạt từ **80%** trở lên là qua Course 6.
- Mỗi mục ✗ khi chấm có ghi **mã bài** cần ôn, ví dụ `[c6-b3]`.
- Mỗi câu chỉ có **một gợi ý**. Nếu mở gợi ý, hãy tự trừ một chút điểm "Tự tin" khi ghi vào Excel.
- Chỉ câu 11 cần **sudo**, và chỉ để **kiểm tra cú pháp** bộ rule (`iptables-restore --test`). Không rule nào được áp dụng vào máy. Không có sudo thì câu đó trượt, các câu khác vẫn chấm bình thường.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c6-kt
bash lab.sh setup
cd ~/lab/c6-kt
```

- Setup bật một dịch vụ giả lập nhỏ (Python) chỉ lắng nghe trên `127.0.0.1`, ở vài cổng trong khoảng `18680–18699`.
- Các thư mục chính:
  - `scripts/`: nơi đặt **mọi script** bạn viết.
  - `cau-hinh/`: `app.env` (cấu hình ứng dụng) và `sshd_config` (bản sao để chỉnh).
  - `dich-vu.txt`: danh sách dịch vụ dạng `host:cổng`.
  - `keys/`, `ssh-gia-lap/`: khoá SSH và thư mục `.ssh` giả lập của user deploy.
  - `firewall/`: bộ rule đang chạy, danh sách gói tin, và bộ rule mới bạn soạn.
<!-- PHAN-B:BAT-DAU -->
  - `bao-mat/`: dữ liệu cho Phần B (bản sao lưu mã hoá, gói phát hành, cây thư mục để audit).
<!-- PHAN-B:KET-THUC -->
- Câu trả lời ghi vào `~/lab/c6-kt/answers/qX.txt`. Câu nào cần **nhiều giá trị** thì ghi **mỗi giá trị một dòng**, đúng thứ tự đề yêu cầu.
- Script phải có **shebang** ở dòng 1 và **quyền thực thi**. Lab chấm bằng cách **chạy script của bạn** trên cả dữ liệu thử mà bạn không biết trước, nên đừng ghi cứng tên file hay kết quả.

> ⚠️ Đừng mở `lab.sh` để xem đáp án. Làm theo **đúng thứ tự** câu: vài câu sau dùng kết quả của câu trước.

## Nhiệm vụ

### Câu 1 · Đọc cấu hình: xử lý lỗi · `[c6-b1]`

Viết `scripts/doc-cau-hinh.sh` nhận **hai** đối số: đường dẫn file cấu hình và tên **khoá**. File cấu hình có dạng `KHOÁ=giá trị`, dòng bắt đầu bằng `#` là chú thích. Ở câu này, script phải trả đúng **mã thoát** khi có lỗi:

| Tình huống | Mã thoát |
|---|---|
| Không đủ 2 đối số | `2` (in dòng hướng dẫn cách dùng) |
| File không tồn tại, hoặc không phải file thường | `1` |
| Không có dòng nào đúng khoá đó | `3` |

"Đúng khoá" nghĩa là **tên khoá khớp trọn vẹn**. Ví dụ hỏi `HOST` thì dòng `DB_HOST=...` **không** tính. Dòng chú thích `#PORT=...` cũng không tính.

<details><summary>💡 Gợi ý</summary>Kiểm tra số đối số bằng <code>$#</code> trước tiên. Để khớp trọn tên khoá, hãy so <b>đầu dòng</b> với chuỗi "khoá + dấu =", chứ đừng chỉ tìm chữ khoá ở bất kỳ đâu trong dòng.</details>

### Câu 2 · Đọc cấu hình: in giá trị · `[c6-b1]`

Khi tìm thấy khoá, `doc-cau-hinh.sh` in ra **đúng giá trị** (mọi thứ sau dấu `=` **đầu tiên**, không thêm chữ nào khác) rồi thoát mã `0`. Thử:

```bash
cd ~/lab/c6-kt
./scripts/doc-cau-hinh.sh cau-hinh/app.env PORT        # 18681
./scripts/doc-cau-hinh.sh cau-hinh/app.env DB_URL      # giá trị có cả dấu = và ?
./scripts/doc-cau-hinh.sh cau-hinh/app.env LOG_DIR     # giá trị có dấu cách
```

Lab còn chạy script trên một file có **dấu cách trong tên**.

<details><summary>💡 Gợi ý</summary>Đọc từng dòng bằng <code>while IFS= read -r</code>, rồi dùng phép cắt chuỗi của Bash (hoặc <code>cut</code> với tuỳ chọn lấy "từ trường 2 trở đi"). Nhớ đặt mọi biến trong ngoặc kép.</details>

### Câu 3 · Quét cổng các dịch vụ · `[c6-b2]`

Viết `scripts/quet-cong.sh` nhận **một** đối số là file danh sách (như `dich-vu.txt`). Yêu cầu:

- Bỏ qua dòng trống và dòng bắt đầu bằng `#`. Dòng có thể có dấu cách thừa ở đầu.
- Mỗi dòng `host:cổng` in đúng một dòng kết quả: `host:cổng open` hoặc `host:cổng closed`. Ví dụ: `127.0.0.1:18681 open`.
- Việc kiểm tra một cổng phải nằm trong **một hàm** của bạn.
- Không treo lâu ở cổng đóng.

<details><summary>💡 Gợi ý</summary>Tách <code>host</code> và <code>cổng</code> bằng phép cắt chuỗi quanh dấu <code>:</code>. Kiểm tra cổng bằng <code>/dev/tcp</code> của Bash, bọc trong <code>timeout</code>.</details>

### Câu 4 · Mã thoát cho hệ thống giám sát · `[c6-b1 + c6-b2]`

Bổ sung cho `quet-cong.sh`:

| Tình huống | Mã thoát |
|---|---|
| Mọi cổng trong danh sách đều `open` | `0` |
| Có ít nhất một cổng `closed` | `1` |
| Thiếu đối số, hoặc file danh sách không tồn tại | `2` |

<details><summary>💡 Gợi ý</summary>Dùng một biến đếm số cổng đóng, tăng nó trong vòng lặp dựa vào mã trả về của hàm. Cuối script mới quyết định <code>exit</code> bao nhiêu.</details>

### Câu 5 · Khoá cho tài khoản deploy · `[c6-b3]`

Tạo cặp khoá **ED25519** tại `keys/deploy_ed25519` (và `keys/deploy_ed25519.pub`):

- Comment của khoá là `deploy@app01`.
- **Không** đặt passphrase (khoá này cho script tự động chạy, không có người gõ).
- Khoá private có quyền đúng như SSH đòi hỏi.

Ghi **fingerprint SHA256** của khoá (dạng `SHA256:...`, chỉ phần đó) vào `q5.txt`.

<details><summary>💡 Gợi ý</summary><code>ssh-keygen</code> có tuỳ chọn chọn loại khoá, đặt comment, đặt file đầu ra và đặt passphrase rỗng. Fingerprint là cột thứ 2 khi bạn xem khoá ở chế độ liệt kê.</details>

### Câu 6 · Sửa authorized_keys · `[c6-b3]`

Thư mục `ssh-gia-lap/` đóng vai `~/.ssh` của user deploy trên app01. Hãy:

- Gỡ khoá của **laptop cũ đã bị mất** (comment `cu@laptop-hong`). Khoá `minh@may-tram` phải **giữ nguyên**.
- Thêm khoá public deploy của câu 5, kèm **tuỳ chọn hạn chế**: chỉ được dùng từ IP `10.0.5.10` và không được chuyển tiếp cổng (`no-port-forwarding`).
- Đặt quyền đúng: thư mục `700`, `authorized_keys` `600`.

<details><summary>💡 Gợi ý</summary>Tuỳ chọn đứng <b>trước</b> loại khoá trên cùng một dòng, cách nhau bằng dấu phẩy, ví dụ <code>tuỳ-chọn-1,tuỳ-chọn-2 ssh-ed25519 AAAA... comment</code>. Giá trị IP của tuỳ chọn nguồn phải nằm trong ngoặc kép.</details>

### Câu 7 · Script kiểm tra quyền .ssh · `[c6-b1 + c6-b3]`

Viết `scripts/kiem-tra-ssh.sh` nhận **một** đối số là đường dẫn một thư mục `.ssh`:

| Tình huống | In ra | Mã thoát |
|---|---|---|
| Thiếu đối số, hoặc đường dẫn không phải thư mục | hướng dẫn cách dùng | `2` |
| Thư mục không đúng `700`, hoặc có `authorized_keys` mà không đúng `600` | một dòng cho **mỗi** lỗi | `1` |
| Mọi thứ đúng (thư mục `700`, `authorized_keys` `600` hoặc không có file này) | `OK` | `0` |

Thử: `./scripts/kiem-tra-ssh.sh ssh-gia-lap; echo $?` phải ra `0` sau câu 6.

<details><summary>💡 Gợi ý</summary>Lấy quyền dạng số bằng <code>stat</code> với định dạng in quyền. Dùng một biến <code>loi=0</code>, gặp lỗi thì in và đặt <code>loi=1</code>, cuối cùng <code>exit "$loi"</code>.</details>

### Câu 8 · Khoá chặt SSH · `[c6-b3]`

Sửa `cau-hinh/sshd_config` (bản sao, **không** đụng `/etc/ssh`) để **giá trị có hiệu lực** là:

- SSH nghe **chỉ** ở cổng `2222`.
- Cấm root đăng nhập: `PermitRootLogin no`.
- **Không user nào** được đăng nhập bằng mật khẩu, kể cả trong các khối `Match`.
- `MaxAuthTries 3`, `X11Forwarding no`.
- Vẫn giữ đăng nhập bằng khoá và dòng `Subsystem sftp`.

<details><summary>💡 Gợi ý</summary>Với sshd, <b>giá trị xuất hiện đầu tiên</b> của một khoá là giá trị thắng. Nhiều dòng <code>Port</code> nghĩa là nghe ở nhiều cổng. Đọc kỹ cả phần cuối file.</details>

### Câu 9 · Đọc bộ rule đang chạy · `[c6-b4]`

`firewall/hien-tai.rules` là bộ rule đang chạy trên app01 (dạng `iptables-save`). `firewall/goi-tin.txt` liệt kê 5 gói tin TCP **mở kết nối mới**, đi vào qua card `eth0`. Với từng gói, theo **đúng thứ tự** trong file, ghi vào `q9.txt` một dòng là kết quả: `ACCEPT`, `DROP` hoặc `REJECT`.

<details><summary>💡 Gợi ý</summary>Xét rule từ trên xuống, rule <b>khớp đầu tiên</b> quyết định. Gói không khớp rule nào thì theo <b>policy</b> của chuỗi. Rule cho <code>lo</code> và rule <code>ESTABLISHED</code> không khớp gói mới đi vào từ <code>eth0</code>.</details>

### Câu 10 · Soạn bộ rule mới · `[c6-b2 + c6-b3 + c6-b4]`

Viết `firewall/app01-moi.rules` theo **định dạng iptables-save** (bảng `*filter`, kết thúc bằng `COMMIT`):

- Policy: `INPUT DROP`, `FORWARD DROP`, `OUTPUT ACCEPT`.
- Cho phép mọi gói trên card `lo`, và gói thuộc kết nối đã có (`RELATED,ESTABLISHED`).
- Cho phép SSH ở **cổng mới của câu 8**, chỉ từ mạng `10.0.5.0/24`.
- Cho phép TCP từ mọi nơi tới **đúng những cổng đang `open`** trong `dich-vu.txt` (theo kết quả câu 3). Không thừa, không thiếu.
- Không có rule `ACCEPT` nào mở toang (không ghi cổng).

<details><summary>💡 Gợi ý</summary>Xem lại "bộ rule máy chủ điển hình" trong bài c6-b4 và mở thử một file <code>iptables-save</code> mẫu (như <code>hien-tai.rules</code>) để chép đúng cú pháp. Danh sách cổng lấy từ output script câu 3.</details>

### Câu 11 · Kiểm tra cú pháp bộ rule · `[c6-b4]`

Bộ rule ở câu 10 phải được `iptables-restore` chấp nhận ở chế độ **chỉ kiểm tra** (không áp dụng). Tự kiểm tra trước khi chấm. Lúc chấm, lab sẽ hỏi mật khẩu sudo cho đúng bước này.

<details><summary>💡 Gợi ý</summary><code>iptables-restore</code> có tuỳ chọn <code>--test</code> và đọc bộ rule từ stdin. Lỗi thường gặp: thiếu <code>COMMIT</code>, dùng <code>--dport</code> mà quên <code>-p tcp</code>.</details>

<!-- PHAN-B:BAT-DAU -->
## Phần B · Bảo vệ dữ liệu và audit máy `[c6-b5 + c6-b6]`

> Trưởng nhóm giao thêm: "Kiểm tra lại bản sao lưu đã mã hoá, xác minh gói phát hành trước khi cài, và viết một script audit nhỏ để chạy định kỳ trên máy của mình." Dữ liệu nằm trong `bao-mat/`.

### Câu 12 · Khôi phục bản sao lưu DB · `[c6-b5]`

`bao-mat/db-2026-12-01.sql.enc` được mã hoá bằng `openssl enc` với tham số `-aes-256-cbc -pbkdf2 -iter 200000`. Mật khẩu được cất trong `bao-mat/khoa-sao-luu.hex` dưới dạng **hex**.

- Giải mã ra đúng file `bao-mat/khoi-phuc/db-2026-12-01.sql`.
- Ghi **mã lô** (giá trị sau `ma-lo:` trong file đã giải mã) vào `q12.txt`.

<details><summary>💡 Gợi ý</summary>Đổi hex về chữ trước. Khi giải mã phải dùng <b>đúng</b> mọi tham số lúc mã hoá, kể cả số vòng lặp. <code>openssl</code> đọc được mật khẩu từ tuỳ chọn <code>-pass</code>.</details>

### Câu 13 · Gói phát hành nào là thật? · `[c6-b5]`

Trong `bao-mat/phat-hanh/` có 3 gói `agent-1.4.2-*.pkg`. Biên bản bàn giao `bao-mat/ban-giao.txt.gpg` (mã hoá bằng `gpg -c`) ghi mã SHA256 của gói hợp lệ. Mật khẩu mở biên bản nằm trong `bao-mat/ghi-chu.txt` dưới dạng **base64**.

Ghi **tên file** (chỉ tên, ví dụ `agent-1.4.2-x.pkg`) của gói khớp hash vào `q13.txt`.

<details><summary>💡 Gợi ý</summary>Ba bước: giải base64 để có mật khẩu, giải mã biên bản bằng <code>gpg</code>, rồi tính hash của cả 3 gói và so với hash trong biên bản.</details>

### Câu 14 · Script audit mini · `[c6-b6]`

Viết `scripts/audit-mini.sh` nhận **một** đối số là thư mục cần quét. Mỗi phát hiện in **một dòng** theo đúng mẫu:

```text
SUID /đường/dẫn/file                ← file thường có bit SUID
WORLD-WRITABLE /đường/dẫn/file      ← file thường mà ai cũng ghi được
PASSWORD /đường/dẫn/file            ← file chứa chuỗi password= (không phân biệt hoa thường)
```

- Đường dẫn bắt đầu bằng đúng thư mục bạn truyền vào (như `find` in ra). Một file có thể nằm ở nhiều mục.
- Chỉ xét **file**, bỏ qua thư mục. Nhớ cả file ẩn.
- Mã thoát: `1` nếu có ít nhất một phát hiện, `0` nếu sạch, `2` nếu thiếu đối số hoặc đối số không phải thư mục.

Thử: `./scripts/audit-mini.sh ~/lab/c6-kt/bao-mat/kho; echo $?`. Lab còn chạy script trên các cây thư mục khác.

<details><summary>💡 Gợi ý</summary>Hai mục đầu dùng <code>find</code> với <code>-type f</code> và <code>-perm</code>. Mục cuối dùng <code>grep</code> đệ quy, chỉ in tên file, không phân biệt hoa thường. Gom output lại để biết có phát hiện nào không trước khi <code>exit</code>.</details>
<!-- PHAN-B:KET-THUC -->

## Chấm điểm

```bash
cd ~/learn-linux/c6-kt
bash lab.sh check
```

Mục ✗ có ghi mã bài cần ôn. Sửa rồi chấm lại bao nhiêu lần cũng được. Lab chấm script bằng cách **chạy** chúng, nên hãy tự thử với nhiều đầu vào trước khi chấm.

## Dọn dẹp

```bash
bash lab.sh reset
```

Reset tắt dịch vụ giả lập và xoá `~/lab/c6-kt`. Muốn giữ script làm "thư viện" riêng thì chép `~/lab/c6-kt/scripts/` ra chỗ khác trước.

## Sau khi xong

- Mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, ghi điểm vào dòng `c6-kt` (Điểm lab, Độ khó, Tự tin, Giờ thực tế, ghi chú chỗ vướng).
- **Dưới 80%**: ôn lại các bài có nhãn ở mục ✗, rồi `bash lab.sh setup` và làm lại từ đầu.
- **Từ 80% trở lên**: mở Claude Code tại `D:\learn linux` và chạy `/danh-gia-course 6`.

🎉 Xong Course 6 là bạn đã đi hết phần Linux cốt lõi của giáo trình: từ dòng lệnh đầu tiên tới tự động hoá và khoá chặt một máy chủ.
<!-- PHAN-B:BAT-DAU -->

🎭 Muốn thử sức thêm: [c6-th · Tình huống Course 6](../c6-th/lab.md), 3 sự cố chỉ có triệu chứng, bạn tự xoay xở.

➡️ Course tiếp theo: [Course 7 · Phòng thủ Linux theo Security+](../../course-07-phong-thu-linux-security-plus/README.md)
<!-- PHAN-B:KET-THUC -->
