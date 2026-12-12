# Lab c7-b4 · Giám sát host: auditd và kiểm tra toàn vẹn file

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-07-phong-thu-linux-security-plus/bai-04-auditd-toan-ven-file/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c7-b4`

> Tình huống: máy chủ web của `cua-hang-abc` có dấu hiệu bị xâm nhập. May là tháng trước admin đã chụp **baseline hash** cho thư mục web. Việc của bạn: (A) tìm file nào bị sửa, bị xoá, bị thả thêm, rồi lập baseline cho thư mục cấu hình để lần sau so sánh; (B) đặt "camera" auditd lên file bí mật `secret.conf` để biết **ai đang đọc nó**.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c7-b4
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c7-b4`:

```text
~/lab/c7-b4/
├── web/              thư mục web, đã bị "kẻ tấn công" động vào
├── baseline.sha256   baseline hash chụp lúc web/ còn sạch (chỉ đọc)
├── etc-mau/          thư mục cấu hình mẫu, bạn sẽ lập baseline cho nó
├── secret.conf       file bí mật của ứng dụng (giả lập)
└── answers/          nơi ghi câu trả lời q1.txt ... q6.txt
```

- Setup cũng bật **một tiến trình chạy nền**. Nó là một phần của bài điều tra ở Phần B. Đừng tắt nó; `reset` sẽ tự dọn.
- Mỗi câu trả lời ghi vào **một file**, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c7-b4/answers/q1.txt
```

- 🔐 **Phần A không cần sudo.** **Phần B cần sudo** vì: cài gói `auditd` (apt), thêm rule (`auditctl` cấu hình trực tiếp hệ thống audit trong kernel), và đọc log (`/var/log/audit/audit.log` chỉ root đọc được). `lab.sh check` hỏi sudo để đọc rule và log (chỉ khi máy đã có auditd). `lab.sh reset` dùng sudo để gỡ rule của lab.
- 🏷️ **Quy ước của lab**: mọi rule auditd bạn thêm phải có key **`-k lab-c7b4`**. Nhờ key này, `reset` gỡ đúng rule của lab mà không đụng rule khác của máy.

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

Làm trong thư mục lab: `cd ~/lab/c7-b4`. Đường dẫn trong câu trả lời ghi giống trong baseline, dạng `web/...`.

### Phần A: Kiểm tra toàn vẹn file (không cần sudo)

#### Nhiệm vụ 1: File bị sửa và file bị xoá

So thư mục `web/` với `baseline.sha256`. Ghi đường dẫn file **bị sửa nội dung** vào `q1.txt`, file **bị xoá** vào `q2.txt`.

Trước khi làm, thử `ls -l --time-style=full-iso web web/config`. Thời gian sửa đổi của các file có giúp bạn phát hiện gì không? Vì sao?

<details><summary>💡 Gợi ý 1</summary><code>sha256sum -c baseline.sha256</code>. Đường dẫn trong baseline là tương đối, nên phải đứng trong <code>~/lab/c7-b4</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Thêm <code>--quiet</code> để chỉ in dòng có vấn đề. Dòng chỉ ghi <code>FAILED</code> là file bị sửa; dòng <code>FAILED open or read</code> là file không còn nữa.</details>

#### Nhiệm vụ 2: File mới xuất hiện

Kẻ tấn công còn **thả thêm một file** vào `web/`. `sha256sum -c` không hề báo nó. Tìm file đó, ghi đường dẫn vào `q3.txt`. Mở file ra xem: vì sao vị trí và tên của nó đáng ngờ?

<details><summary>💡 Gợi ý 1</summary><code>sha256sum -c</code> chỉ kiểm tra những file có trong baseline. Hãy so <b>danh sách file</b> trong baseline với danh sách file hiện có. Nhớ rằng <code>ls</code> thường không hiện file ẩn, còn <code>find</code> thì có.</details>
<details><summary>💡 Gợi ý 2</summary><code>comm -13 &lt;(cut -c67- baseline.sha256 | sort) &lt;(find web -type f | sort)</code>. Đường dẫn trong baseline bắt đầu ở cột 67 (sau 64 ký tự hash và 2 ký tự ngăn cách).</details>

#### Nhiệm vụ 3: Lập baseline cho `etc-mau/`

Tạo file **`~/lab/c7-b4/etc-mau.sha256`** chứa hash của **mọi** file trong `etc-mau/`, kể cả file ẩn và file trong thư mục con. Kiểm tra lại: `sha256sum -c etc-mau.sha256` phải báo `OK` cho từng file.

<details><summary>💡 Gợi ý 1</summary>Xem mục 2 bài học: <code>find ... -type f -exec sha256sum {} +</code>, chạy từ <code>~/lab/c7-b4</code>, chuyển output vào file bằng <code>&gt;</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Đừng dùng <code>sha256sum etc-mau/*</code>: dấu <code>*</code> không vào thư mục con và bỏ qua file ẩn. Cũng đừng lưu file baseline <b>bên trong</b> <code>etc-mau/</code>, nếu không nó sẽ tự băm chính mình.</details>

### Phần B: Theo dõi file bí mật bằng auditd (cần sudo)

#### Nhiệm vụ 4: Cài auditd và đặt rule

Cài và kiểm tra auditd:

```bash
sudo apt update && sudo apt install -y auditd
systemctl status auditd --no-pager
sudo auditctl -s
```

Thêm rule theo dõi `~/lab/c7-b4/secret.conf` với các quyền **đọc, ghi, đổi thuộc tính**, key **`lab-c7b4`**. Kiểm tra bằng `sudo auditctl -l`.

<details><summary>💡 Gợi ý 1</summary>Cấu trúc: <code>sudo auditctl -w ĐƯỜNG-DẪN -p QUYỀN -k KEY</code>. Phải có <code>r</code>, vì ta muốn biết ai <b>đọc</b> file.</details>
<details><summary>💡 Gợi ý 2</summary><code>sudo auditctl -w ~/lab/c7-b4/secret.conf -p rwa -k lab-c7b4</code>. Shell của bạn đổi <code>~</code> thành đường dẫn đầy đủ trước khi chạy sudo, nên rule ghi đúng file của bạn.</details>

#### Nhiệm vụ 5: Bắt quả tang chính mình

**Sau khi** đã có rule, đọc `secret.conf` bằng một lệnh bất kỳ (ví dụ `cat`). Tìm sự kiện đó trong audit log, ghi giá trị **`comm`** của lệnh bạn đã dùng vào `q4.txt` (chỉ ghi tên, ví dụ `abc`).

<details><summary>💡 Gợi ý 1</summary><code>sudo ausearch -k lab-c7b4 -i</code>. Mỗi sự kiện bắt đầu bằng <code>----</code>. Nhìn dòng <code>type=SYSCALL</code>, tìm trường <code>comm=</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Đếm xem mỗi <code>comm</code> chạm vào file bao nhiêu lần: <code>sudo ausearch -k lab-c7b4 -i | grep 'type=SYSCALL' | grep 'key=lab-c7b4' | grep -o 'comm=[^ ]*' | sort | uniq -c</code>. Lọc theo <code>key=</code> để bỏ sự kiện của chính <code>auditctl</code> lúc bạn thêm rule (sự kiện đó có <code>key=(null)</code> trên dòng SYSCALL).</details>

#### Nhiệm vụ 6: Ai đang lén đọc file?

Ngoài bạn, còn **một tiến trình khác** đọc `secret.conf` vài giây một lần. Dùng audit log để tìm nó:

- Ghi **`comm`** của tiến trình lạ vào `q5.txt`.
- Ghi **`exe`** (đường dẫn đầy đủ của chương trình thật) của nó vào `q6.txt`.

<details><summary>💡 Gợi ý 1</summary>Chạy lại lệnh đếm ở gợi ý 2 của nhiệm vụ 5 sau vài chục giây. Một <code>comm</code> không phải của bạn có số lần tăng dần. Tên của nó cố tình giống tiến trình hệ thống.</details>
<details><summary>💡 Gợi ý 2</summary><code>sudo ausearch -k lab-c7b4 -i | grep 'comm=TÊN-Ở-Q5' | tail -n 1</code>, rồi đọc trường <code>exe=</code> trên cùng dòng. Đối chiếu thêm: <code>ps -ef | grep TÊN-Ở-Q5</code>. Vì sao <code>comm</code> và <code>exe</code> lại khác nhau?</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Gõ sai mật khẩu sudo một lần (`sudo -k; sudo true`, nhập sai, rồi nhập đúng), sau đó tìm lại sự kiện: `sudo ausearch -m USER_AUTH --success no -i -ts recent`. Trường `auid` và `exe` cho biết gì?
2. Chạy `sudo aureport -k` và `sudo aureport -f -i`. Báo cáo theo key và theo file trông thế nào?
3. **Sau khi đã chấm điểm**, thêm rule `sudo auditctl -w ~/lab/c7-b4/etc-mau/ -p wa -k lab-c7b4`, sửa `etc-mau/hosts` bằng `nano`, rồi tìm sự kiện bằng `ausearch`. Sau đó chạy lại `sha256sum -c etc-mau.sha256`. Hai công cụ trả lời hai câu hỏi khác nhau thế nào?
4. Đọc `/etc/audit/rules.d/audit.rules`. Vì sao file rule thường mở đầu bằng dòng `-D`?
5. Nếu kẻ tấn công đã có root, họ có thể làm gì để qua mặt FIM và auditd? (gợi ý: sửa baseline, `auditctl -D`, xoá `audit.log`). Vì sao doanh nghiệp gửi log về một máy khác (SIEM) và cất baseline ở nơi chỉ đọc?

## Chấm điểm

```bash
bash lab.sh check
```

Lab có 8 mục chấm: 4 mục Phần A, 4 mục Phần B. Nếu máy đã có auditd, lệnh sẽ hỏi mật khẩu sudo để đọc rule và audit log. Chưa cài auditd thì 4 mục Phần B sẽ ✗ kèm lệnh cài. Mục nào ✗ thì đọc gợi ý, sửa rồi chấm lại, bao nhiêu lần cũng được.

## Dọn dẹp

```bash
bash lab.sh reset
```

Lệnh này (cần sudo nếu máy có auditd) gỡ **mọi** rule auditd có key `lab-c7b4`, tắt tiến trình nền của lab và xoá `~/lab/c7-b4`. Kiểm tra lại: `sudo auditctl -l | grep lab-c7b4` không còn gì. Rule từ `auditctl` vốn cũng mất khi khởi động lại; lab không ghi file nào vào `/etc/audit/`. Gói `auditd` nên giữ lại vì rất hữu ích; muốn gỡ: `sudo apt remove auditd`.

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c7-b4`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.
