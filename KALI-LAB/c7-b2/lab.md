# Lab c7-b2 · Vá lỗi và quản lý lỗ hổng trên Linux

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-07-phong-thu-linux-security-plus/bai-02-va-loi-quan-ly-lo-hong/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c7-b2`

> Tình huống: scanner lỗ hổng của công ty vừa gửi báo cáo cho máy chủ `web01` (Debian 12): 8 finding. Tuần này quản trị viên chỉ kịp vá vài gói. Trưởng nhóm giao bạn ba việc: loại finding báo nhầm **có bằng chứng**, xếp hạng theo rủi ro thật, chọn đúng cách xử lý. Sau đó, kiểm tra tình trạng vá trên chính máy Kali của bạn.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c7-b2
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c7-b2`:

```text
~/lab/c7-b2/
├── README-LAB.txt          giải thích từng cột của báo cáo
├── scan-report.csv         8 finding của scanner
├── doc/<gói>/changelog.Debian.gz   changelog chép từ web01, dùng làm bằng chứng
└── answers/                nơi ghi câu trả lời q1.txt ... q8.txt
```

- Mã CVE trong lab là **hư cấu** (năm 2099) để không nhầm với lỗ hổng thật.
- Mỗi câu trả lời ghi vào **một file**, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c7-b2/answers/q1.txt
```

- 🔐 Lab **không bắt buộc** sudo. Chỉ có một bước tuỳ chọn ở nhiệm vụ 5: `sudo apt update` để tải danh sách gói mới nhất. Bước này cần quyền root vì nó ghi vào `/var/lib/apt/lists/`, và cần Internet. Nó chỉ làm mới danh sách, không cài gì.
- Đừng chạy `apt full-upgrade` trong lúc làm lab, vì số liệu ở nhiệm vụ 5 và 7 sẽ đổi. Muốn nâng cấp máy thì làm sau khi chấm xong.

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

Làm trong thư mục lab cho gọn: `cd ~/lab/c7-b2`. Xem báo cáo dạng bảng:

```bash
column -s, -t < scan-report.csv
```

### Nhiệm vụ 1: Tìm false positive

Scanner kết luận dựa trên số phiên bản. Nhưng Debian thường **backport**: vá ngay trên phiên bản cũ thay vì nâng lên phiên bản upstream mới. Thư mục `doc/` có changelog của ba gói bị báo. Với từng finding có changelog, kiểm tra xem **chính CVE của finding đó** đã được vá trong gói chưa.

Ghi **mã finding** (dạng `F0x`) bị báo nhầm vào `q1.txt`.

<details><summary>💡 Gợi ý 1</summary>Changelog được nén gzip. <code>zgrep</code> là <code>grep</code> cho file <code>.gz</code>. Ví dụ: <code>zgrep CVE-2099-31003 doc/sudo/changelog.Debian.gz</code>. Không in gì nghĩa là CVE đó không được nhắc tới.</details>
<details><summary>💡 Gợi ý 2</summary>Changelog có nhắc CVE <b>khác</b> không chứng minh được gì. Chỉ đúng CVE của finding mới tính. Thêm một manh mối: nhìn cột <code>fixed</code>, dòng nào ghi phiên bản <b>upstream</b> (không có phần <code>-bản-đóng-gói</code> của Debian) thay vì phiên bản Debian?</details>

### Nhiệm vụ 2: Ghi bằng chứng

Không đóng finding chỉ vì ai đó nói "đã vá rồi". Bằng chứng ở đây là **phiên bản gói Debian đã đưa bản vá vào**: phiên bản nằm trong ngoặc ở dòng tiêu đề của mục changelog chứa CVE đó. Ghi phiên bản này (ví dụ dạng `1:2.3p4-5+deb12u6`) vào `q2.txt`.

Sau đó tự so với cột `installed`: bản đang cài có mới hơn hoặc bằng bản này không?

<details><summary>💡 Gợi ý 1</summary><code>zcat doc/&lt;gói&gt;/changelog.Debian.gz | less</code>, gõ <code>/</code> rồi mã CVE để tìm. Nhìn lên trên tới dòng có dạng <code>tên (phiên bản) nhánh; urgency=...</code>.</details>
<details><summary>💡 Gợi ý 2</summary><code>zgrep -B 4 '&lt;mã CVE&gt;' doc/&lt;gói&gt;/changelog.Debian.gz</code> in thêm 4 dòng phía trên. Cẩn thận: mục đầu tiên của file là bản <b>mới nhất</b>, chưa chắc là bản chứa bản vá.</details>

### Nhiệm vụ 3: Xếp hạng theo rủi ro thật

> 📏 **Quy tắc ưu tiên của nhóm** (theo Lesson 8: không xếp hạng chỉ bằng CVSS):
>
> 1. Bỏ finding đã xác minh là **false positive** (nhiệm vụ 1).
> 2. `kev = yes` (đã bị khai thác thật) đứng trước **mọi** finding `kev = no`.
> 3. Trong cùng nhóm KEV: **EPSS** cao hơn đứng trước.
> 4. EPSS bằng nhau thì **CVSS** cao hơn đứng trước.
>
> Không nhân CVSS với EPSS: hai con số đo hai thứ khác nhau.

Ghi **3 mã finding** cần xử lý trước, theo đúng thứ tự, mỗi mã một dòng, vào `q3.txt`.

<details><summary>💡 Gợi ý 1</summary>Làm bằng mắt trên bảng <code>column</code> cũng được: gạch finding false positive, lấy các dòng <code>yes</code> trước và xếp theo EPSS, rồi mới tới các dòng <code>no</code>. Để ý: finding có CVSS cao nhất chưa chắc lọt vào top 3.</details>
<details><summary>💡 Gợi ý 2</summary><code>grep -v '^&lt;mã ở Q1&gt;,' scan-report.csv | tail -n +2 | LC_ALL=C sort -t, -k4,4r -k5,5gr -k3,3gr | cut -d, -f1 | head -n 3</code>. Giải thích: <code>-t,</code> tách cột theo dấu phẩy; <code>-k4,4r</code> cột kev đảo ngược (yes trước no); <code>-k5,5gr</code> cột EPSS theo số thập phân, giảm dần; <code>-k3,3gr</code> cột CVSS. <code>LC_ALL=C</code> để dấu chấm thập phân được hiểu đúng.</details>

### Nhiệm vụ 4: Remediation hay mitigation?

Finding **F05** (nginx, có trong KEV) đã có bản vá. Nhưng web01 chỉ được dừng để cài bản vá trong cửa sổ bảo trì tối thứ Bảy. Trong lúc chờ, quản trị viên làm hai việc: tắt tính năng bị lỗi trong cấu hình nginx, và thêm rule tường lửa chỉ cho reverse proxy nội bộ kết nối tới web01. Hai việc này thuộc loại nào?

- **A.** Remediation: lỗ hổng đã được loại bỏ, có thể đóng finding ngay.
- **B.** Mitigation (kiểm soát bù trừ): giảm khả năng bị khai thác, lỗ hổng vẫn còn, vẫn phải vá vào thứ Bảy.
- **C.** Risk acceptance: chấp nhận rủi ro, không cần vá nữa.
- **D.** False positive: lỗ hổng không tồn tại vì tính năng đã bị tắt.

Ghi **chữ cái** bạn chọn vào `q4.txt`.

<details><summary>💡 Gợi ý</summary>Tự hỏi: nếu ai đó bật lại tính năng hoặc sửa rule tường lửa, lỗ hổng có quay lại không? Xem bảng ở mục 9 bài học.</details>

### Nhiệm vụ 5: Gói chờ vá trên Kali thật

Giờ quay về máy của bạn. (Tuỳ chọn, cần sudo và Internet) làm mới danh sách gói trước:

```bash
sudo apt update
```

Đếm số gói mà `apt list --upgradable` liệt kê, ghi **số** vào `q5.txt`. Số này có thể là `0` nếu máy vừa được nâng cấp.

<details><summary>💡 Gợi ý 1</summary>Dòng đầu <code>Listing... Done</code> không phải là gói. Mỗi gói là một dòng có chữ <code>[upgradable from: ...]</code>.</details>
<details><summary>💡 Gợi ý 2</summary><code>apt list --upgradable 2&gt;/dev/null | grep -c upgradable</code>. Nếu sau đó bạn lại chạy <code>sudo apt update</code>, con số có thể đổi: đếm lại trước khi chấm.</details>

### Nhiệm vụ 6: CVE trong changelog thật

Đếm số **mã CVE khác nhau** được nhắc trong `/usr/share/doc/openssh-client/changelog.Debian.gz`, ghi **số** vào `q6.txt`. Mỗi mã là một lỗ hổng mà người đóng gói đã ghi lại khi vá.

<details><summary>💡 Gợi ý 1</summary><code>zgrep -o</code> chỉ in phần khớp mẫu. Mẫu của mã CVE: <code>CVE-[0-9]{4}-[0-9]+</code> (cần <code>-E</code>). Một CVE có thể được nhắc nhiều lần.</details>
<details><summary>💡 Gợi ý 2</summary><code>zgrep -oE 'CVE-[0-9]{4}-[0-9]+' /usr/share/doc/openssh-client/changelog.Debian.gz | sort -u | wc -l</code></details>

### Nhiệm vụ 7: Kernel đang chạy và kernel đã cài

- Ghi **phiên bản kernel đang chạy** vào `q7.txt`.
- Kernel **mới nhất đã cài** trong `/boot` có khác kernel đang chạy không? Nếu khác thì bản vá kernel chưa có hiệu lực, cần khởi động lại. Ghi đúng một từ `có` (cần khởi động lại) hoặc `không` vào `q8.txt`.

<details><summary>💡 Gợi ý 1</summary><code>uname -r</code> cho kernel đang chạy. <code>ls -1 /boot/vmlinuz-*</code> liệt kê các kernel đã cài.</details>
<details><summary>💡 Gợi ý 2</summary><code>ls -1 /boot/vmlinuz-* | sort -V | tail -n 1</code> cho kernel mới nhất. <code>sort -V</code> so theo phiên bản (6.9 &lt; 6.12), còn <code>sort</code> thường thì không.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Chạy `apt-cache policy openssh-client`. `Installed` và `Candidate` có giống nhau không? Nếu khác, gói đó có nằm trong danh sách ở nhiệm vụ 5 không?
2. F07 là lỗ hổng kernel. Sau khi web01 chạy `apt full-upgrade` và cài kernel `6.1.129-1`, finding đã hết chưa? Cần làm thêm gì, và kiểm tra lại bằng lệnh nào?
3. Viết vài dòng kế hoạch vá F03 (sudo) cho 50 server theo kiểu **Lab → Pilot → Production**: thử ở đâu, pilot mấy máy, theo dõi bao lâu, quét lại thế nào, rút lui (rollback) ra sao.
4. Thử `dpkg --compare-versions 1:9.2p1-2+deb12u3 lt 9.3p2 && echo "nhỏ hơn" || echo "không nhỏ hơn"`. Vì sao `dpkg` nói bản `1:9.2p1...` **không** nhỏ hơn `9.3p2`? Điều này cho thấy so phiên bản giữa hai cách đặt tên khác nhau dễ sai thế nào?
5. Vì sao quét không xác thực (chỉ đọc banner SSH từ bên ngoài) dễ ra false positive hơn quét có xác thực? Liên hệ với nhiệm vụ 1.

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc gợi ý, sửa file câu trả lời rồi chấm lại, bao nhiêu lần cũng được.

## Dọn dẹp

```bash
bash lab.sh reset
```

Lệnh này xoá `~/lab/c7-b2`. Lab không thay đổi gì ngoài thư mục đó. `sudo apt update` (nếu bạn đã chạy) chỉ làm mới danh sách gói, không cần hoàn tác.

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c7-b2`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.
