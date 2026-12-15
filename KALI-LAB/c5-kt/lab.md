# Lab c5-kt · Kiểm tra tổng hợp Course 5

> 📖 Ôn tập trước khi làm: [bai-hoc.md](../../course-05-mang-tren-linux/kiem-tra-tong-hop/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c5-kt`

> Tình huống: công ty Sao Mai sắp đưa máy chủ ứng dụng **srv-saomai** vào hoạt động. Bạn là quản trị viên được giao kiểm tra lần cuối. Bản giả lập của máy chủ chạy ngay trên máy bạn, chỉ ở `127.0.0.1`, dải cổng **18580–18599**. Bạn cần nắm cấu hình mạng, đọc bản ghi DNS, kiểm kê cổng đang mở, tắt dịch vụ không được duyệt và kiểm tra ứng dụng web trả lời đúng hay chưa.

## Luật chơi

- Làm bài này **sau khi** đã xong cả 5 bài của Course 5.
- Thời gian gợi ý: **60–90 phút**.
- Lần làm đầu tiên **không mở lại bài học**. Chỉ được dùng `man <lệnh>` và `<lệnh> --help`.
- Đạt từ **80%** trở lên là qua Course 5.
- Mỗi mục ✗ khi chấm có ghi **mã bài** cần ôn, ví dụ `[c5-b3]`.
- Mỗi câu chỉ có **một gợi ý**. Nếu mở gợi ý, hãy tự trừ một chút điểm "Tự tin" khi ghi vào Excel.
- Bài này **không cần sudo**. Không sửa `/etc/hosts` thật của máy.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c5-kt
bash lab.sh setup
cd ~/lab/c5-kt
```

Setup chạy nền vài dịch vụ giả lập viết bằng `python3`, tất cả chỉ nghe trên `127.0.0.1`. Các file chính:

- `etc/hosts`: bản sao file hosts của srv-saomai.
- `dns/dig-www.txt`: kết quả `dig` mà đồng nghiệp đã chạy trong mạng công ty.
- `dich-vu-duoc-duyet.txt`: danh sách chương trình **được phép** chạy trên máy chủ.
- `srv/`: dữ liệu của máy chủ.
<!-- PHAN-B:BAT-DAU -->
- `bang-chung/phien-trien-khai.pcap`: gói tin đã bắt sẵn của công cụ triển khai (dùng cho Phần B).
- `nhan/`: thư mục để lưu file nhận được ở Phần B.
<!-- PHAN-B:KET-THUC -->

Câu trả lời ghi vào `~/lab/c5-kt/answers/qX.txt`. Câu nào cần **nhiều giá trị** thì ghi **mỗi giá trị một dòng**, đúng thứ tự đề yêu cầu, ví dụ:

```bash
printf '%s\n' "giá trị dòng 1" "giá trị dòng 2" > ~/lab/c5-kt/answers/q1.txt
```

> ⚠️ Đừng mở `lab.sh` hay thư mục ẩn `.srv/` để xem đáp án. Làm theo **đúng thứ tự** câu: câu 4 thay đổi trạng thái máy chủ.

## Nhiệm vụ

### Câu 1 · Máy của bạn đứng ở đâu trong mạng? · `[c5-b1]`

Câu này hỏi về máy Kali **thật** của bạn (máy cần có mạng). Ghi vào `q1.txt`:

- Dòng 1: tên **interface** mà default route đi ra.
- Dòng 2: địa chỉ **IPv4** của interface đó (không ghi phần `/số`).

<details><summary>💡 Gợi ý</summary>Bảng định tuyến có một dòng bắt đầu bằng <code>default</code>; tên interface đứng sau chữ <code>dev</code>. Rồi xem địa chỉ IPv4 của riêng interface đó.</details>

### Câu 2 · Đọc kết quả dig · `[c5-b1]`

Mở `dns/dig-www.txt`. Đồng nghiệp đã hỏi DNS về `www.saomai.lab`. Ghi vào `q2.txt`:

- Dòng 1: **tên thật** mà `www.saomai.lab` là bí danh của nó.
- Dòng 2: địa chỉ **IPv4** cuối cùng nhận được.
- Dòng 3: **TTL** (số giây) của bản ghi chứa địa chỉ IPv4 đó.

<details><summary>💡 Gợi ý</summary>Chỉ đọc phần <code>ANSWER SECTION</code>. Mỗi dòng có 5 cột: tên, TTL, lớp, loại bản ghi, giá trị. Bí danh là loại bản ghi nào?</details>

### Câu 3 · Dịch vụ không có trong danh sách duyệt · `[c5-b2]`

Trong dải cổng của ứng dụng, **18580–18589**, có một cổng đang lắng nghe nhưng chương trình đứng sau nó **không có** trong `dich-vu-duoc-duyet.txt`. Ghi vào `q3.txt`:

- Dòng 1: **cổng** đó.
- Dòng 2: **PID** của tiến trình giữ cổng.
- Dòng 3: **đường dẫn đầy đủ** của thư mục mà dịch vụ này đang chia sẻ ra ngoài.

<details><summary>💡 Gợi ý</summary>Lấy PID của từng cổng, rồi xem dòng lệnh đầy đủ để so với danh sách duyệt. Dòng lệnh của dịch vụ lạ không ghi thư mục nào, nhưng mỗi tiến trình đều có "thư mục làm việc" nằm trong <code>/proc</code>.</details>

### Câu 4 · Tắt dịch vụ thừa · `[c5-b2]`

Dừng dịch vụ tìm được ở câu 3 bằng cách **lịch sự** (không dùng tín hiệu buộc dừng). Yêu cầu:

- Cổng của nó phải đóng.
- Ba dịch vụ được duyệt phải **vẫn đang chạy**.

Không có file trả lời: lab kiểm tra trạng thái cổng và tiến trình.

<details><summary>💡 Gợi ý</summary>Tín hiệu mặc định của <code>kill</code> là đủ. Đối chiếu PID với cổng hai lần trước khi Enter, rồi xem lại danh sách cổng đang nghe.</details>

### Câu 5 · Ứng dụng web chính · `[c5-b2 + c5-b3]`

Ghi vào `q5.txt`:

- Dòng 1: **cổng** mà chương trình `saomai-web.py` đang nghe.
- Dòng 2: giá trị của header **`X-App-Version`** mà ứng dụng đó trả về (chỉ ghi giá trị).

<details><summary>💡 Gợi ý</summary>Mọi dịch vụ đều hiện tên <code>python3</code>, nên phải xem dòng lệnh của từng PID. Có cổng rồi thì chỉ cần xem header của response.</details>

### Câu 6 · Trang nội bộ theo tên miền · `[c5-b1 + c5-b3]`

Trong `etc/hosts` có **một** tên miền dạng `*.saomai.lab`, khác `portal.saomai.lab`, đang **có hiệu lực** và trỏ về chính máy này. Ứng dụng web ở câu 5 chọn trang để trả về **theo tên miền ghi trong request**. Ghi vào `q6.txt`:

- Dòng 1: tên miền đó.
- Dòng 2: **mã trang** (dạng `NB-...`) hiện trên trang của tên miền đó.

<details><summary>💡 Gợi ý</summary>Dòng bắt đầu bằng <code>#</code> không có hiệu lực. Bạn không cần sửa <code>/etc/hosts</code> thật: cứ gửi request tới <code>127.0.0.1</code> và tự khai tên miền bằng header mà trình duyệt vẫn gửi.</details>

### Câu 7 · Báo cáo cần đăng nhập · `[c5-b3]`

Trang ở câu 6 hướng dẫn cách đăng nhập và chỉ tới trang báo cáo. Đăng nhập bằng tài khoản kiểm thử, rồi mở trang báo cáo **với phiên đăng nhập đó**. Ghi **mã báo cáo** (dạng `BC-...`) vào `q7.txt`.

<details><summary>💡 Gợi ý</summary>Gửi form bằng POST và lưu cookie server trả về vào một file. Request sau gửi lại cookie đó. Mọi request đều phải mang đúng tên miền như câu 6.</details>

### Câu 8 · robots.txt dẫn đi đâu? · `[c5-b3 + c5-b2]`

Với tên miền mặc định (không khai tên miền nào), ứng dụng web có file `robots.txt`. Mở đường dẫn mà nó "cấm" và đi theo tới **trang cuối cùng**. Ghi vào `q8.txt`:

- Dòng 1: **mã trạng thái** (dạng `MT-...`) trên trang cuối.
- Dòng 2: **tên file script** của tiến trình đang phục vụ trang cuối đó (ví dụ `abc.py`).

<details><summary>💡 Gợi ý</summary>Trang có thể chuyển hướng nhiều lần. Xem header <code>Location</code> của từng bước (hoặc để curl tự đi theo) để biết trang cuối nằm ở cổng nào, rồi lần từ cổng ra tiến trình như câu 3.</details>

<!-- PHAN-B:BAT-DAU -->
## Phần B · Kiểm kê dịch vụ bằng nc, nmap và đọc gói tin `[c5-b4 + c5-b5]`

> Đội vận hành còn cài thêm một agent kiểm kê và một API triển khai trong dải **18590–18599**. Bạn kiểm kê toàn bộ dịch vụ đang mở trên chính máy này và đọc lại gói tin đã bắt sẵn của công cụ triển khai. Phạm vi được phép: **chỉ `127.0.0.1`, cổng 18580–18599**.

### Câu 9 · Agent kiểm kê ở cổng 18590 · `[c5-b4]`

Dịch vụ ở cổng **18590** là giao thức dạng dòng chữ: nó chào bằng một banner, rồi **chỉ trả lời khi nhận đúng lệnh**. Ghi vào `q9.txt`:

- Dòng 1: **tên phần mềm và phiên bản** in trong banner (dạng `TÊN/x.y`).
- Dòng 2: **mã kiểm kê** (dạng `INV-...`) mà dịch vụ cho biết.

<details><summary>💡 Gợi ý</summary>Kết nối thô tới cổng, đọc banner: nó nói lệnh nào cho biết danh sách lệnh. Gõ từng lệnh rồi Enter.</details>

### Câu 10 · Nhận file kiểm kê · `[c5-b4]`

Một lệnh của agent ở câu 9 cho biết file kiểm kê được phát ở đâu. Nhận file đó **nguyên vẹn** và lưu vào `~/lab/c5-kt/nhan/kiem-ke.csv`.

<details><summary>💡 Gợi ý</summary>Bên phát gửi file ngay khi có kết nối rồi đóng. Phía bạn chỉ cần kết nối và chuyển hướng dữ liệu nhận được vào file. Xem lại bằng <code>cat</code>: không được lẫn banner hay dòng chữ nào khác.</details>

### Câu 11 · Quét kiểm kê dải cổng · `[c5-b5]`

Làm câu này **sau** câu 4. Quét TCP kiểu connect (không cần root) **và dò phiên bản dịch vụ** trên `127.0.0.1`, cổng **18580–18599**. Lưu kết quả dạng normal vào đúng file `~/lab/c5-kt/quet.txt`. Ghi **các cổng đang mở** vào `q11.txt`, mỗi cổng một dòng.

<details><summary>💡 Gợi ý</summary>Một lệnh <code>nmap</code> với tuỳ chọn kiểu quét, dò phiên bản, dải cổng và lưu file. Dò phiên bản mất vài chục giây. Lab so cả file quét lẫn câu trả lời với các cổng đang mở lúc chấm.</details>

### Câu 12 · Đọc gói tin của công cụ triển khai · `[c5-b5]`

File `bang-chung/phien-trien-khai.pcap` ghi lại hai lần công cụ `deploy-bot` gửi request tới API triển khai ở cổng 18592. Mỗi lần nó gửi một token trong header `X-Deploy-Token`. Ghi vào `q12.txt`:

- Dòng 1: token được server **chấp nhận**.
- Dòng 2: **mã trạng thái HTTP** (3 chữ số) mà server trả về cho request đó.

<details><summary>💡 Gợi ý</summary>Đọc file pcap không cần sudo. In nội dung gói dạng chữ, rồi xem mỗi request được trả lời bằng mã gì ở gói ngay sau nó. Mã 401 nghĩa là bị từ chối.</details>

### Câu 13 · Hỏi API triển khai · `[c5-b5 + c5-b3]`

Dùng token ở câu 12 để gọi `GET http://127.0.0.1:18592/api/trien-khai/trang-thai`. Ghi **mã triển khai** (dạng `DK-...`) vào `q13.txt`.

<details><summary>💡 Gợi ý</summary>Gửi token giống hệt cách <code>deploy-bot</code> đã gửi trong gói tin: cùng tên header, cùng giá trị.</details>

<!-- PHAN-B:KET-THUC -->
## Chấm điểm

```bash
cd ~/learn-linux/c5-kt
bash lab.sh check
```

Mục ✗ có ghi mã bài cần ôn. Sửa rồi chấm lại bao nhiêu lần cũng được. Lỡ tắt nhầm dịch vụ ở câu 4 thì chạy lại `bash lab.sh setup` (câu trả lời cũ sẽ bị xoá).

## Dọn dẹp

```bash
bash lab.sh reset
```

Reset tắt mọi dịch vụ giả lập của lab và xoá `~/lab/c5-kt`.

## Sau khi xong

- Mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, ghi điểm vào dòng `c5-kt` (Điểm lab, Độ khó, Tự tin, Giờ thực tế, ghi chú chỗ vướng).
- **Dưới 80%**: ôn lại các bài có nhãn ở mục ✗, rồi `bash lab.sh setup` và làm lại từ đầu.
- **Từ 80% trở lên**: mở Claude Code tại `D:\learn linux` và chạy `/danh-gia-course 5`.

🎭 Muốn thử sức thêm: [c5-th · Tình huống Course 5](../c5-th/lab.md), 3 sự cố chỉ có triệu chứng, bạn tự xoay xở.

➡️ Course tiếp theo: [Course 6 · Bash scripting & hardening](../../course-06-bash-va-hardening/README.md)
