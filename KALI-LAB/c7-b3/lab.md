# Lab c7-b3 · Chính sách mật khẩu và khoá tài khoản (PAM)

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-07-phong-thu-linux-security-plus/bai-03-chinh-sach-mat-khau-pam/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c7-b3`

> Tình huống: bạn được giao audit máy chủ `web-01` của một công ty nhỏ. Admin cũ đã nghỉ việc, để lại ghi chú "chuẩn bảo mật từ năm 2015, cấm sửa". Bạn có bản sao cấu hình mật khẩu và danh sách tài khoản của máy đó. Việc của bạn: đối chiếu với NIST SP 800-63B-4, viết cấu hình mới, thử độ mạnh mật khẩu bằng `pwscore`, tìm tài khoản rủi ro, rồi thực hành khoá một tài khoản nhà thầu ngay trên Kali của bạn.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c7-b3
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c7-b3`:

```text
~/lab/c7-b3/
├── web01/                  BẢN SAO từ máy chủ web-01: pwquality.conf, login.defs, passwd, dang-nhap-cuoi.txt
├── nhan-su.csv             danh sách nhân viên đang làm việc (phòng nhân sự gửi)
├── tai-khoan-dac-biet.txt  tài khoản đặc biệt đã được duyệt, kèm chủ sở hữu
├── mat-khau-mau.txt        7 mật khẩu mẫu để thử bằng pwscore (đều là mật khẩu giả lập)
└── answers/                nơi ghi câu trả lời q1.txt ... q6.txt
```

- Mỗi câu trả lời ghi vào **một file**, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c7-b3/answers/q1.txt
```

- Cài công cụ cho nhiệm vụ 3 (cần Internet): `sudo apt update && sudo apt install -y libpwquality-tools cracklib-runtime`. Gói này chỉ thêm lệnh `pwscore` và từ điển, **không** đổi cấu hình PAM của máy.
- 🔐 **Cần sudo**: cài gói ở trên, và **nhiệm vụ 6** (tạo user thật, đặt mật khẩu, đổi hạn, khoá đều phải ghi vào `/etc/passwd` và `/etc/shadow` của root). `lab.sh check` hỏi sudo để đọc dòng của `labuser7` trong `/etc/shadow` (chỉ khi user này đã tồn tại). `lab.sh reset` dùng sudo để xoá `labuser7`. Nhiệm vụ 1–5 chạy bằng user thường.

> 🚫 **KHÔNG sửa bất kỳ file thật nào trong `/etc/pam.d/` hay `/etc/security/`** trong lab này, kể cả `/etc/security/pwquality.conf`. Sai một dòng có thể khiến bạn không đăng nhập được, không dùng được `sudo`. Mọi chỗ cần sửa đều là **bản sao** trong `~/lab/c7-b3`.

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

Làm trong thư mục lab cho gọn: `cd ~/lab/c7-b3`.

### Nhiệm vụ 1: Cấu hình cũ trái NIST ở đâu?

Đọc `web01/pwquality.conf` và `web01/login.defs`. Ghi **tên các thiết lập trái với NIST SP 800-63B-4** vào `q1.txt`, mỗi dòng một tên, chỉ ghi phần tên trước dấu `=` (không cần giá trị).

<details><summary>💡 Gợi ý 1</summary>Mở bảng ở mục 4 bài học, cột "Cấu hình cũ hay gặp (trái NIST)". Lần lượt so từng dòng của hai file với bảng đó.</details>
<details><summary>💡 Gợi ý 2</summary>Có đúng 5 thiết lập sai: 4 trong <code>pwquality.conf</code>, 1 trong <code>login.defs</code>. <code>retry</code>, <code>enforce_for_root</code>, <code>ENCRYPT_METHOD YESCRYPT</code> và <code>UID_MIN</code> là thiết lập tốt hoặc không liên quan.</details>

### Nhiệm vụ 2: Viết `pwquality.conf` mới

Viết cấu hình mới vào **`~/lab/c7-b3/pwquality.conf`** (bản sao trong lab, không phải file thật trong `/etc`). Yêu cầu:

- `minlen` từ **15** trở lên.
- Không ép thành phần: `minclass = 0` hoặc bỏ hẳn dòng đó; nếu có `dcredit`, `ucredit`, `lcredit`, `ocredit` thì phải bằng `0`.
- `dictcheck = 1` và `usercheck = 1`, ghi rõ ra.
- Có dòng `enforce_for_root`.

<details><summary>💡 Gợi ý 1</summary>Bắt đầu từ bản cũ: <code>cp web01/pwquality.conf pwquality.conf</code>, rồi <code>nano pwquality.conf</code> sửa từng dòng theo bảng NIST.</details>
<details><summary>💡 Gợi ý 2</summary><code>enforce_for_root</code> là một cờ: đứng một mình trên một dòng, không có dấu <code>=</code>. Chạy <code>bash lab.sh check</code>, gợi ý của mục này sẽ liệt kê chính xác yêu cầu nào còn thiếu.</details>

### Nhiệm vụ 3: Chấm điểm mật khẩu bằng `pwscore`

`pwscore` chấm theo file `/etc/security/pwquality.conf` **thật** của Kali. Bạn chỉ **đọc** nó, không sửa. Thử từng mật khẩu trong `mat-khau-mau.txt`:

- Ghi các mật khẩu **bị từ chối** vào `q3.txt`, mỗi dòng một mật khẩu, ghi nguyên văn.
- Trong các mật khẩu **được chấp nhận**, ghi mật khẩu có **điểm thấp nhất** vào `q4.txt`.

Kết quả phụ thuộc cấu hình và từ điển trên máy bạn. `lab.sh` chấm bằng chính `pwscore` trên máy bạn, nên không có đáp án "cứng".

<details><summary>💡 Gợi ý 1</summary>Thử một mật khẩu: <code>echo 'password' | pwscore</code>. Bị từ chối thì in <code>Password quality check failed</code>; được chấp nhận thì in một con số. Nhớ dùng <b>nháy đơn</b> vì có mật khẩu chứa <code>!</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Thử cả file một lúc:<br><code>while IFS= read -r p; do printf '%s  =&gt;  ' "$p"; printf '%s\n' "$p" | pwscore 2&gt;&amp;1 | tr '\n' ' '; echo; done &lt; mat-khau-mau.txt</code></details>

Để ý mật khẩu điểm thấp nhất: nó đáp ứng đúng quy tắc cũ "8 ký tự, đủ 4 loại". Điều đó nói gì về quy tắc cũ?

### Nhiệm vụ 4: Tài khoản mồ côi

Trong `web01/passwd` có một tài khoản người thật **không còn chủ hợp lệ**: không có trong `nhan-su.csv`, cũng không có trong `tai-khoan-dac-biet.txt`. Ghi tên tài khoản đó vào `q5.txt`. Xem thêm `web01/dang-nhap-cuoi.txt`: lần cuối nó đăng nhập là khi nào?

<details><summary>💡 Gợi ý 1</summary>Tài khoản người thật: UID từ 1000 và shell không phải <code>nologin</code>/<code>false</code>. <code>awk -F: '$3 &gt;= 1000 &amp;&amp; $7 !~ /(nologin|false)$/ {print $1}' web01/passwd</code></details>
<details><summary>💡 Gợi ý 2</summary>Gộp hai danh sách hợp lệ rồi so bằng <code>comm</code>:<br><code>comm -23 &lt;(awk -F: '$3 &gt;= 1000 &amp;&amp; $7 !~ /(nologin|false)$/ {print $1}' web01/passwd | sort) &lt;( { cut -d, -f3 nhan-su.csv | tail -n +2; grep -v '^#' tai-khoan-dac-biet.txt | awk '{print $1}'; } | sort -u)</code></details>

### Nhiệm vụ 5: Tài khoản dịch vụ bị cấu hình sai

Một tài khoản dịch vụ (UID dưới 1000, không phải `root`) lại có **shell đăng nhập thật**. Ghi tên nó vào `q6.txt`. Sau đó tìm nó trong `web01/dang-nhap-cuoi.txt`: có gì bất thường?

<details><summary>💡 Gợi ý 1</summary>Cột 3 của <code>passwd</code> là UID, cột 7 là shell. Xem mục 7 bài học.</details>
<details><summary>💡 Gợi ý 2</summary><code>awk -F: '$3 &lt; 1000 &amp;&amp; $1 != "root" &amp;&amp; $7 !~ /(nologin|false|sync)$/ {print $1, $7}' web01/passwd</code></details>

### Nhiệm vụ 6: Khoá tài khoản nhà thầu trên Kali (cần sudo)

Bây giờ làm trên **máy thật**. Một nhà thầu cần tài khoản tới hết hợp đồng. Hãy:

1. Tạo user **`labuser7`** có thư mục home và shell `/bin/bash`.
2. Đặt cho nó một mật khẩu tạm bất kỳ (**đừng** dùng mật khẩu thật của bạn).
3. Cho **tài khoản** hết hạn ngày **`2027-06-30`**.
4. Hợp đồng bị tạm dừng: **khoá** mật khẩu của `labuser7`.
5. Kiểm chứng: `sudo passwd -S labuser7` phải có cột 2 là `L`; `sudo chage -l labuser7` phải có dòng `Account expires` đúng ngày trên.

<details><summary>💡 Gợi ý 1</summary>Bốn lệnh theo thứ tự: <code>useradd -m -s /bin/bash</code>, <code>passwd</code>, <code>chage -E</code>, <code>usermod -L</code>, đều chạy với <code>sudo</code>. Xem mục 6 bài học.</details>
<details><summary>💡 Gợi ý 2</summary>Thứ tự rất quan trọng: đặt mật khẩu <b>trước</b>, khoá <b>sau</b>. Nếu khoá trước, lệnh <code>passwd</code> ghi hash mới và xoá luôn dấu <code>!</code>, tài khoản hết bị khoá. Lỡ rồi thì chỉ cần chạy lại <code>sudo usermod -L labuser7</code>.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Vì sao `correct horse battery staple` được `pwscore` cho điểm cao nhưng vẫn không nên dùng? NIST yêu cầu gì mà `dictcheck` không làm được?
2. Chạy `sudo passwd -S -a` trên Kali. Những tài khoản nào có trạng thái `P`? Có tài khoản nào `NP` (không mật khẩu) không?
3. Chạy lệnh `awk` ở mục 7 bài học trên `/etc/passwd` **thật** của Kali. Có tài khoản dịch vụ nào có shell thật không? (Lưu ý: `postgres` có shell `/bin/bash` là mặc định của gói PostgreSQL trên Debian, đó là một ngoại lệ đã biết.)
4. Trước khi reset: `sudo chage -d 0 labuser7` rồi `sudo chage -l labuser7`. Dòng nào thay đổi? Khi nào bạn dùng lệnh này ngoài đời?
5. Đọc `man pam_faillock`, phần EXAMPLES. Giải thích vì sao dòng `authfail` dùng `[default=die]`.
6. Trong `web01/dang-nhap-cuoi.txt`, tài khoản dịch vụ ở nhiệm vụ 5 đăng nhập lúc mấy giờ, từ địa chỉ nào? Nếu bạn là SOC, bạn viết luật phát hiện (detection rule) thế nào cho trường hợp này?

## Chấm điểm

```bash
bash lab.sh check
```

Lab có 8 mục chấm. Nếu `labuser7` đã tồn tại, lệnh sẽ hỏi mật khẩu sudo để đọc `/etc/shadow`. Nếu chưa cài `pwscore`, Q3 và Q4 sẽ ✗ kèm lệnh cài. Mục nào ✗ thì đọc gợi ý, sửa rồi chấm lại, bao nhiêu lần cũng được.

## Dọn dẹp

```bash
bash lab.sh reset
```

Lệnh này (cần sudo) xoá user `labuser7` cùng thư mục home của nó, rồi xoá `~/lab/c7-b3`. Kiểm tra lại: `getent passwd labuser7` không in gì. Lab không sửa file nào trong `/etc/pam.d` hay `/etc/security`. Gói `libpwquality-tools` giữ lại cũng được; muốn gỡ: `sudo apt remove libpwquality-tools`.

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c7-b3`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.
