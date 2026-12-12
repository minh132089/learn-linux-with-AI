# Lab c4-b5 · Quản lý gói và công cụ Kali

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-04-tien-trinh-dich-vu/bai-05-quan-ly-goi-cong-cu/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c4-b5`

> Tình huống: trước đợt pentest, trưởng nhóm muốn một bản kiểm kê nhanh của máy Kali: nmap đang ở phiên bản nào, cài những gì, máy lấy phần mềm từ kho nào. Bạn cũng cần cài thêm một công cụ nhỏ theo đúng quy trình và biết nó nằm ở đâu.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c4-b5
bash lab.sh setup
```

- Thư mục lab nằm ở `~/lab/c4-b5`. Setup không thay đổi gì trên hệ thống, chỉ ghi nhớ gói `sl` đã có sẵn hay chưa.
- Mỗi câu trả lời ghi vào **một file** trong `~/lab/c4-b5/answers/`, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c4-b5/answers/q1.txt
```

- 🔐 Chỉ **nhiệm vụ 6** cần sudo (và Internet), vì cài phần mềm là thay đổi **toàn hệ thống**. Mọi lệnh tra cứu (`dpkg -l/-L/-S/-s`, `apt show`, `apt search`, `apt-cache policy`) đều chạy được bằng user thường.

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

### Nhiệm vụ 1: File này của ai?

File `/usr/bin/nmap` thuộc **gói** nào? Ghi tên gói vào `q1.txt`.

<details><summary>💡 Gợi ý</summary><code>dpkg -S /usr/bin/nmap</code>. Tên gói là phần đứng trước dấu <code>:</code>.</details>

### Nhiệm vụ 2: Phiên bản chính xác

Ghi **phiên bản gói** nmap đang cài, đúng như `dpkg` báo (ví dụ dạng `7.xx+dfsg-...`), vào `q2.txt`.

<details><summary>💡 Gợi ý 1</summary><code>nmap --version</code> in phiên bản <i>chương trình</i>, chưa phải phiên bản <i>gói</i>. Xem cột Version của <code>dpkg -l nmap</code> hoặc dòng Version của <code>dpkg -s nmap</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Cách gọn nhất: <code>dpkg-query -W -f '${Version}\n' nmap &gt; ~/lab/c4-b5/answers/q2.txt</code></details>

### Nhiệm vụ 3: Gói cài những gì?

Gói nmap đã cài bao nhiêu file và thư mục lên máy? Ghi **số dòng** mà `dpkg -L nmap` in ra vào `q3.txt`.

<details><summary>💡 Gợi ý</summary>Đếm dòng bằng pipe sang <code>wc -l</code>.</details>

### Nhiệm vụ 4: Phần mềm đến từ đâu?

Máy Kali của bạn đang lấy gói từ **nhánh kho** (suite) nào? Ghi tên nhánh (dạng `kali-...`) vào `q4.txt`.

<details><summary>💡 Gợi ý 1</summary>Danh sách kho nằm ở <code>/etc/apt/sources.list</code>. Bỏ qua những dòng bắt đầu bằng <code>#</code>, đó là ghi chú.</details>
<details><summary>💡 Gợi ý 2</summary>Nếu file đó trống, xem trong <code>/etc/apt/sources.list.d/</code>. Hoặc nhìn cột kho trong <code>apt-cache policy nmap</code>.</details>

### Nhiệm vụ 5: Metapackage

- Ghi tên metapackage chứa **bộ công cụ mặc định** khi cài Kali vào `q5.txt`.
- Ghi tên metapackage **nhóm công cụ mật khẩu** (dạng `kali-tools-...`) vào `q6.txt`.

<details><summary>💡 Gợi ý 1</summary>Xem bảng metapackage trong mục 4 bài học.</details>
<details><summary>💡 Gợi ý 2</summary><code>apt-cache search kali-tools | grep -i password</code>, rồi <code>apt show &lt;tên&gt;</code> để xem nó kéo theo những công cụ nào (dòng <code>Depends</code>).</details>

### Nhiệm vụ 6: Cài một công cụ đúng quy trình

Cài gói **`sl`** (Steam Locomotive: một "đoàn tàu" chạy qua màn hình mỗi khi bạn gõ nhầm `ls` thành `sl`) theo đúng thứ tự: cập nhật danh sách gói, xem thông tin gói, rồi mới cài.

```bash
sudo apt update
apt show sl
sudo apt install -y sl
```

Kiểm tra lại bằng `dpkg -s sl`.

<details><summary>💡 Gợi ý</summary>Báo <code>Unable to locate package</code>? Bạn đã quên <code>sudo apt update</code>, hoặc máy chưa có Internet.</details>

### Nhiệm vụ 7: Nó nằm ở đâu?

Thử gõ `sl`. Rồi tìm **đường dẫn đầy đủ** của file chạy mà gói `sl` cài ra, ghi vào `q7.txt`.

<details><summary>💡 Gợi ý 1</summary><code>dpkg -L sl</code> liệt kê mọi file của gói. Lọc lấy dòng kết thúc bằng <code>/sl</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Nó không nằm trong <code>/usr/bin</code>. Nếu gõ <code>sl</code> báo <code>command not found</code>, hãy xem thư mục đó có trong <code>echo $PATH</code> không.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Chọn một file bất kỳ trong `/usr/local/bin/` (nếu có) và chạy `dpkg -S` với nó. Kết quả nói lên điều gì?
2. Xem 20 dòng cuối của `/var/log/apt/history.log`: bạn thấy lần cài `sl` vừa rồi không? Nó ghi lại những thông tin gì?
3. `apt show kali-tools-passwords | grep Depends`: bạn đã nghe tên những công cụ nào? (Course 2 bài 5 sẽ dùng `john`.)
4. Đếm số gói đã cài bằng hai cách, `dpkg -l | grep -c '^ii'` và `apt list --installed 2>/dev/null | wc -l`. Vì sao hai con số có thể lệch nhau một chút?

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc gợi ý, sửa file câu trả lời rồi chấm lại, bao nhiêu lần cũng được.

## Dọn dẹp

```bash
bash lab.sh reset
```

Nếu `sl` **chưa có** trước khi bạn setup lab, reset sẽ hỏi mật khẩu sudo để gỡ nó, trả máy về như cũ. Muốn giữ `sl` thì cài lại sau khi reset.

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c4-b5`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.
