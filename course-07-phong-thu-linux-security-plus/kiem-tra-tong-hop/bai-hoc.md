# Course 7 · Ôn tập và kiểm tra tổng hợp

Trang này giúp bạn nhìn lại cả Course 7 trên một trang trước khi làm bài lab kiểm tra. Đọc lướt bản đồ kiến thức, tự trả lời các câu hỏi, chỗ nào chưa chắc thì mở lại đúng bài đó. Bài kiểm tra gộp cả 6 bài vào một ca trực SOC: một máy chủ vừa có cảnh báo, bạn đánh giá, ưu tiên, điều tra rồi ngăn chặn.

## 🗺️ Bản đồ kiến thức

### c7-b1 · Hardening theo baseline với Lynis

| Lệnh | Dùng để làm gì |
|---|---|
| `sudo lynis audit system --quiet --report-file <file>` | Audit hardening, lưu báo cáo dạng `khoá=giá trị` |
| `grep '^hardening_index=' <báo cáo>` | Lấy hardening index |
| `grep -c '^warning\[\]=' <báo cáo>` | Đếm warning (có `^` để không đếm nhầm dòng khác) |
| `sudo lynis show details <MÃ-TEST>` | Giải thích một mã test |
| `comm -13 <(sort a) <(sort b)` | Dòng chỉ có ở snapshot mới (drift) |
| `systemctl list-unit-files --type=service --state=enabled` | Dịch vụ tự bật khi khởi động |

⚠️ Lỗi hay gặp: làm theo **mọi** suggestion của Lynis. Ví dụ AUTH-9286 khuyên ép tuổi mật khẩu, trái với NIST. Đối chiếu với baseline của bạn trước.

### c7-b2 · Vá lỗi và quản lý lỗ hổng

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| KEV → EPSS → CVSS | Thứ tự ưu tiên: đã bị khai thác thật, rồi xác suất bị khai thác, rồi mức nghiêm trọng |
| `zgrep -B4 'CVE-...' changelog.Debian.gz` | Tìm CVE và dòng tiêu đề phiên bản phía trên |
| `dpkg --compare-versions A ge B` | So phiên bản Debian cho chắc, không so bằng mắt |
| `apt list --upgradable` | Gói đang chờ nâng cấp |
| `sort -t, -k4,4r -k5,5gr -k3,3gr` | Xếp CSV theo nhiều tiêu chí |
| Remediation / mitigation | Loại bỏ lỗ hổng / chỉ giảm khả năng bị khai thác |

⚠️ Lỗi hay gặp: thấy CVE trong changelog là kết luận "đã vá". Phải xem bản vá nằm ở phiên bản nào, và bản đang cài có **mới hơn hoặc bằng** phiên bản đó không.

### c7-b3 · Chính sách mật khẩu và PAM

| Lệnh / thiết lập | Dùng để làm gì |
|---|---|
| `minlen = 15`, `minclass = 0`, `*credit = 0` | Dài là chính, không ép thành phần (NIST) |
| `dictcheck = 1`, `usercheck = 1`, `badwords = ...` | Chặn mật khẩu dễ đoán, chứa tên user, từ riêng |
| `enforce_for_root` | Cờ: áp dụng cả với root (đứng một mình trên dòng) |
| `deny`, `fail_interval`, `unlock_time`, `even_deny_root` | Khoá tạm sau nhiều lần sai (`faillock.conf`) |
| `chage -l <user>` | Xem tuổi mật khẩu và hạn tài khoản |
| `chage -E YYYY-MM-DD <user>` | Đặt ngày **cả tài khoản** hết hạn |

⚠️ Lỗi hay gặp: nhầm `Password expires` (mật khẩu hết hạn) với `Account expires` (tài khoản hết hạn). Quên rằng dòng có `#` đứng đầu là chú thích, chưa có tác dụng.

### c7-b4 · auditd và kiểm tra toàn vẹn file

| Lệnh | Dùng để làm gì |
|---|---|
| `find dir -type f -exec sha256sum {} + > base.sha256` | Chụp baseline (thấy cả file ẩn) |
| `sha256sum -c --quiet base.sha256` | Chỉ in file bị sửa (`FAILED`) hoặc mất (`FAILED open or read`) |
| `comm -13 <(cut -c67- base.sha256 \| sort) <(find dir -type f \| sort)` | Tìm file **mới** |
| `sudo auditctl -w <file> -p wa -k <key>` | Theo dõi ghi và đổi thuộc tính một file |
| `ausearch -k <key> -i` / `ausearch -if <file>` | Đọc sự kiện theo key / từ một file log |
| `auid`, `uid`, `comm`, `exe`, `success` | Ai đăng nhập ban đầu, ai đang chạy, tên tiến trình, chương trình thật, thành công hay không |

⚠️ Lỗi hay gặp: tin `comm` (có thể giả) thay vì `exe`. Lấy `uid=0` làm "thủ phạm", trong khi người đứng sau nằm ở `auid`.

### c7-b5 · Chữ ký số, chứng chỉ và TLS

| Lệnh | Dùng để làm gì |
|---|---|
| `openssl dgst -sha256 -verify pub.pem -signature f.sig f` | Xác minh chữ ký số |
| `openssl x509 -in c.crt -noout -subject -issuer -enddate` | Đọc thông tin chứng chỉ |
| `openssl x509 -noout -ext subjectAltName` | Các tên mà chứng chỉ hợp lệ |
| `openssl s_client -connect h:p -servername <tên> -CAfile ca.crt </dev/null` | Kiểm tra dịch vụ TLS |
| `Verify return code` | `0` ok, `18` tự ký, `20`/`21` thiếu CA trung gian, `10` hết hạn |
| `openssl dgst -sha256 -hmac <khoá> f` | HMAC với khoá chung |

⚠️ Lỗi hay gặp: quên `</dev/null` nên `s_client` ngồi chờ. Nghĩ Root CA đúng là xong: máy chủ còn phải gửi kèm CA trung gian.

### c7-b6 · Ứng phó sự cố

| Lệnh | Dùng để làm gì |
|---|---|
| `ss -tunap` / `ss -tlnp` | Kết nối và cổng đang nghe, kèm PID |
| `ps auxww`, `ps -o pid,comm,args -p <PID>` | Tiến trình, so tên `comm` với tên hiển thị |
| `ls -l /proc/<PID>/exe` | File chương trình thật (có thể `(deleted)`) |
| `cp /proc/<PID>/exe evidence/mau.bin` | Giữ mẫu **trước khi** `kill` |
| `sha256sum f > SHA256SUMS`, `sha256sum -c SHA256SUMS` | Bảo quản chứng cứ, chain of custody |
| Order of volatility | Mạng → RAM → tiến trình → đĩa → log ở máy khác → backup |

⚠️ Lỗi hay gặp: `kill` ngay khi thấy tiến trình lạ. Mất luôn kết nối, dòng lệnh và mẫu chương trình.

## ✅ Tự hỏi mình trước khi làm

1. Vì sao `grep -c warning lynis-report.dat` có thể ra số sai?
   <details><summary>Đáp án</summary>Chữ "warning" còn nằm trong suggestion và các dòng khác. Phải neo đầu dòng: <code>grep -c '^warning\[\]='</code>.</details>
2. Finding A: CVSS 9.1, EPSS 0.80, không trong KEV. Finding B: CVSS 6.5, EPSS 0.20, có trong KEV. Theo quy tắc của bài, cái nào trước?
   <details><summary>Đáp án</summary>B. Mọi finding có trong KEV đứng trước finding không có trong KEV.</details>
3. Changelog trên kho ghi CVE được vá ở `1.2-3+deb12u2`, máy đang cài `1.2-3+deb12u1`. False positive không?
   <details><summary>Đáp án</summary>Không. Bản vá ở phiên bản mới hơn bản đang cài, máy vẫn còn lỗ hổng. Cần nâng cấp.</details>
4. Trong `pwquality.conf`, những thiết lập nào ép thành phần ký tự?
   <details><summary>Đáp án</summary><code>minclass</code> và các <code>dcredit</code>, <code>ucredit</code>, <code>lcredit</code>, <code>ocredit</code> khi có giá trị âm.</details>
5. `faillock.conf` có dòng `# deny = 3`. Máy đang khoá sau 3 lần sai chưa?
   <details><summary>Đáp án</summary>File chỉ là chú thích, giá trị mặc định là 3, nhưng <code>pam_faillock</code> còn phải được bật trong <code>/etc/pam.d</code> mới có tác dụng. Trên Kali nó chưa được bật.</details>
6. `sha256sum -c` báo mọi file OK. Máy sạch chưa?
   <details><summary>Đáp án</summary>Chưa chắc. Nó không thấy file mới, và baseline nằm trên máy có thể đã bị sửa. Cần so danh sách file và kiểm tra baseline có chữ ký hoặc cất ở nơi khác.</details>
7. Trong audit log có `auid=1002 uid=0 comm="tee"`. Ai đứng sau?
   <details><summary>Đáp án</summary>User có UID 1002 (tra trong <code>/etc/passwd</code> của đúng máy đó). Họ đã dùng sudo để thành root.</details>
8. Xác minh chữ ký số dùng khoá nào?
   <details><summary>Đáp án</summary>Khoá công khai của người ký. Khoá riêng chỉ dùng để ký.</details>
9. `s_client` với `-CAfile` đúng Root CA nhưng báo mã 21. Lỗi ở đâu?
   <details><summary>Đáp án</summary>Máy chủ không gửi kèm CA trung gian, client không dựng được chuỗi tới Root. Sửa cấu hình máy chủ để gửi full chain.</details>
10. Chứng chỉ có Subject giống hệt Issuer, `s_client` báo mã 18. Nghĩa là gì?
    <details><summary>Đáp án</summary>Chứng chỉ tự ký, không có CA nào bảo lãnh. Trên một tiến trình lạ, đây là dấu hiệu đáng ngờ.</details>
11. Tên trong `ps` là `[kworker/u8:3]` nhưng tiến trình thuộc user thường. Kiểm tra gì tiếp?
    <details><summary>Đáp án</summary><code>ls -l /proc/&lt;PID&gt;/exe</code>. Luồng kernel thật không có file exe và chạy bằng root.</details>
12. Vì sao phải hash chứng cứ ngay sau khi thu?
    <details><summary>Đáp án</summary>Để chứng minh về sau chứng cứ không bị thay đổi (chain of custody). Hash không chứng minh nội dung đúng sự thật, chỉ chứng minh nó còn nguyên.</details>

## 🧪 Bài lab kiểm tra

👉 [Lab c7-kt · Kiểm tra tổng hợp Course 7](../../KALI-LAB/c7-kt/lab.md)

- 14 câu, gợi ý 60–90 phút, làm trên Kali, không cần sudo.
- Đạt từ **80%** là qua Course 7, cũng là course cuối của giáo trình. Dưới mức đó, ôn lại các bài có nhãn ở mục ✗ rồi làm lại.
