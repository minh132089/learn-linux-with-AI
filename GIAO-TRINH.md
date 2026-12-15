# Giáo trình: Linux cho Cybersecurity trên Kali

7 course · 40 bài + 7 bài kiểm tra tổng hợp + 7 bài tình huống · 54 lab tự chấm điểm · khoảng **98,5 giờ**

Giáo trình đi từ "chưa biết gì về terminal" tới "tự viết được script audit bảo mật". Mỗi bài trả lời hai câu hỏi: *lệnh này dùng thế nào* và *người làm bảo mật dùng nó để làm gì*. Thứ tự bài tham khảo lộ trình Linux, Kali Linux và Cybersecurity trên LabEx.

## Lộ trình

```text
C1 Nền tảng ──► C2 Quyền & người dùng ──► C3 Xử lý văn bản & log
                                                   │
C6 Bash & hardening ◄── C5 Mạng ◄── C4 Tiến trình & dịch vụ
        │
        ▼
C7 Phòng thủ Linux theo Security+
```

| Course | Bạn sẽ làm được | Giờ |
|---|---|---|
| [C1 · Nền tảng Kali & Terminal](course-01-nen-tang-kali/README.md) | Đi lại trong hệ thống tệp, thao tác file, đọc và tìm mọi thứ bằng dòng lệnh, sửa file bằng nano/vim | 12 |
| [C2 · Người dùng, quyền & kiểm soát truy cập](course-02-nguoi-dung-va-quyen/README.md) | Đọc và sửa quyền, phát hiện SUID và cấu hình sudo nguy hiểm, hiểu hash mật khẩu, nhận diện PATH hijacking | 13 |
| [C3 · Xử lý văn bản & phân tích log](course-03-xu-ly-van-ban-log/README.md) | Lọc output công cụ, thống kê log, điều tra một vụ brute-force SSH | 11,5 |
| [C4 · Tiến trình, dịch vụ, lịch chạy & nhật ký](course-04-tien-trinh-dich-vu/README.md) | Quản lý tiến trình và dịch vụ, đọc journal, tìm dấu hiệu persistence trong cron, sao lưu và khôi phục | 13 |
| [C5 · Mạng trên Linux cho pentest](course-05-mang-tren-linux/README.md) | Kiểm tra mạng, cổng, dịch vụ web bằng curl, netcat, nmap, tcpdump (trên localhost) | 11,5 |
| [C6 · Bash scripting & hardening](course-06-bash-va-hardening/README.md) | Tự động hoá bằng Bash, cấu hình SSH và tường lửa, mã hoá file, dự án script audit | 15,5 |
| [C7 · Phòng thủ Linux theo Security+](course-07-phong-thu-linux-security-plus/README.md) | Hardening theo baseline, vá lỗi, chính sách mật khẩu, auditd, PKI/TLS, ứng phó sự cố (bám theo slide Security+ của trung tâm) | 15 |

> 🐧 **Chỉ muốn học Linux, không học cybersecurity?** Bạn chỉ cần 28 bài: xem [lộ trình chỉ học Linux](README.md#-chỉ-muốn-học-linux-không-học-cybersecurity).

## Chi tiết từng bài

| Mã | Bài | Kỹ năng chính |
|---|---|---|
| c1-b1 | Làm quen Kali và terminal | shell, prompt, man, history, Tab |
| c1-b2 | Điều hướng hệ thống tệp | FHS, cd, ls -la, file ẩn |
| c1-b3 | Thao tác file và thư mục | mkdir, cp, mv, rm, ln, wildcard |
| c1-b4 | Đọc và so sánh nội dung file | cat, less, diff, file, strings, sha256sum |
| c1-b5 | Tìm kiếm file và nội dung | find, locate, which, grep -r |
| c1-b6 | Trình soạn thảo nano và vim | nano, vim, :%s, :q!, EDITOR |
| c1-kt | 🧪 Kiểm tra tổng hợp Course 1 | lab tổng hợp c1-b1 → c1-b6, đạt từ 80% |
| c1-th | 🎭 Tình huống Course 1 | đầy ổ đĩa, file bị lưu đè, ảnh giả |
| c2-b1 | Người dùng và nhóm | /etc/passwd, /etc/group, id, useradd |
| c2-b2 | Quyền file cơ bản | rwx, chmod, umask |
| c2-b3 | Chủ sở hữu và quyền đặc biệt | chown, SUID, SGID, sticky bit |
| c2-b4 | sudo và đặc quyền | su, sudo -l, sudoers, least privilege |
| c2-b5 | Mật khẩu và hash | /etc/shadow, openssl passwd, John |
| c2-b6 | Biến môi trường và PATH | env, export, ~/.zshrc, PATH hijacking, /proc/&lt;pid&gt;/environ |
| c2-kt | 🧪 Kiểm tra tổng hợp Course 2 | lab tổng hợp c2-b1 → c2-b6, đạt từ 80% |
| c2-th | 🎭 Tình huống Course 2 | lộ bảng lương, người đã nghỉ, lệnh lạ |
| c3-b1 | Chuyển hướng và pipe | stdout/stderr, >, 2>, \|, tee, xargs |
| c3-b2 | grep và biểu thức chính quy | grep -E/-o/-v, regex |
| c3-b3 | cut, sort, uniq: thống kê dữ liệu | cut, sort, uniq -c, tr, wc |
| c3-b4 | awk và sed | awk theo cột, sed thay thế |
| c3-b5 | Dự án: điều tra auth.log bị brute-force | phân tích log, báo cáo |
| c3-kt | 🧪 Kiểm tra tổng hợp Course 3 | lab tổng hợp c3-b1 → c3-b5, đạt từ 80% |
| c3-th | 🎭 Tình huống Course 3 | lỗi thanh toán, che log, lệch doanh thu |
| c4-b1 | Tiến trình và tín hiệu | ps, /proc, kill, jobs |
| c4-b2 | systemd và dịch vụ | systemctl, unit file |
| c4-b3 | Nhật ký hệ thống | journalctl, logger |
| c4-b4 | Cron và dấu hiệu persistence | crontab, /etc/cron.*, timer |
| c4-b5 | Quản lý gói và công cụ Kali | apt, dpkg, metapackage |
| c4-b6 | Nén, sao lưu và dung lượng đĩa | tar, gzip, zip, df, du, backup bị lộ |
| c4-kt | 🧪 Kiểm tra tổng hợp Course 4 | lab tổng hợp c4-b1 → c4-b6, đạt từ 80% |
| c4-th | 🎭 Tình huống Course 4 | file mọc lại, sao lưu rỗng, dịch vụ chết |
| c5-b1 | Cấu hình mạng và DNS | ip, route, /etc/hosts, dig |
| c5-b2 | Cổng và kết nối mạng | ss -tulpn, lsof -i |
| c5-b3 | curl và wget với dịch vụ web | curl -I/-d/-H, cookie |
| c5-b4 | Netcat: con dao đa năng | banner, chuyển file |
| c5-b5 | Nmap và tcpdump trên localhost | nmap -sV, tcpdump, pcap |
| c5-kt | 🧪 Kiểm tra tổng hợp Course 5 | lab tổng hợp c5-b1 → c5-b5, đạt từ 80% |
| c5-th | 🎭 Tình huống Course 5 | trỏ sai tên miền, cổng lạ, hết phiên |
| c6-b1 | Bash cơ bản | biến, if, tham số, exit code |
| c6-b2 | Vòng lặp, hàm và tự động hoá recon | for/while, hàm, /dev/tcp |
| c6-b3 | SSH và xác thực bằng khoá | ssh-keygen, sshd_config |
| c6-b4 | Tường lửa với iptables | chain, rule, policy |
| c6-b5 | Mã hoá dữ liệu: encoding, openssl, gpg | base64, xxd, sha256sum, openssl enc, gpg -c |
| c6-b6 | Dự án cuối: script audit bảo mật | tổng hợp toàn khoá |
| c6-kt | 🧪 Kiểm tra tổng hợp Course 6 | lab tổng hợp c6-b1 → c6-b6, đạt từ 80% |
| c6-th | 🎭 Tình huống Course 6 | script xoá nhầm, 50 máy, tự khoá mình |
| c7-b1 | Hardening theo baseline với Lynis | baseline, CIS, lynis, configuration drift |
| c7-b2 | Vá lỗi và quản lý lỗ hổng trên Linux | apt list --upgradable, CVE, CVSS/KEV/EPSS |
| c7-b3 | Chính sách mật khẩu và khoá tài khoản (PAM) | pwquality, faillock, chage, NIST SP 800-63B |
| c7-b4 | Giám sát host: auditd và kiểm tra toàn vẹn file | auditctl, ausearch, baseline sha256 |
| c7-b5 | Chữ ký số, chứng chỉ và TLS với openssl | openssl req/x509/s_client/dgst |
| c7-b6 | Dự án: ứng phó sự cố trên máy Linux | order of volatility, IoC, chain of custody |
| c7-kt | 🧪 Kiểm tra tổng hợp Course 7 | lab tổng hợp c7-b1 → c7-b6, đạt từ 80% |
| c7-th | 🎭 Tình huống Course 7 | chọn bản vá, web bị sửa, chứng chỉ giả |

## 🧪 Kiểm tra tổng hợp cuối course

Mỗi course kết thúc bằng một bài **kiểm tra tổng hợp** (mã `cN-kt`): một trang ôn tập (`kiem-tra-tong-hop/bai-hoc.md` trong thư mục course) và một lab 10–14 câu trộn kiến thức của mọi bài trong course, xoay quanh một tình huống chung.

- Làm sau khi xong mọi bài của course, lần đầu đừng mở lại bài học.
- Đạt từ **80%** là qua course. Mỗi câu ghi mã bài, ví dụ `Câu 3 [c1-b5]`: câu nào ✗ thì ôn lại đúng bài đó.
- Qua rồi thì chạy `/danh-gia-course N` để AI đánh giá cả course.

## 🎭 Bài tình huống

Qua bài kiểm tra rồi thì làm bài **tình huống** (mã `cN-th`, khoảng 1 giờ). Bạn nhận 3 tin nhắn kêu cứu, chỉ có triệu chứng: tự tìm nguyên nhân, tự chọn lệnh, tự sửa. Đề không nói dùng lệnh gì. Đạt từ **80%** (8/9 câu). Câu nào ✗ thì lúc chấm mới hiện mã bài cần ôn.

## Nhịp học gợi ý

- **Đều đặn:** 1 bài mỗi buổi, 4–5 buổi mỗi tuần, xong trong khoảng 9–10 tuần.
- **Thong thả:** 3 buổi mỗi tuần, khoảng 13–14 tuần.
- Học đều mỗi ngày một ít nhớ lâu hơn dồn cả ngày cuối tuần.

## Học kết hợp với LabEx

Mỗi bài đều có tên lab LabEx tương ứng để luyện thêm (cột *Tham khảo LabEx* trong file Excel). Bảng đối chiếu đầy đủ và các chủ đề còn thiếu: [THAM-KHAO-LABEX.md](THAM-KHAO-LABEX.md).

## Học kết hợp với slide Security+ ở trung tâm

Mỗi bài có dòng *🎓 Slide Security+ ở trung tâm* cho biết nên đọc kèm slide nào, file Excel cũng có cột tương ứng. Bảng đối chiếu 16 bài Security+ với bài Linux: [DOI-CHIEU-SECURITY-PLUS.md](DOI-CHIEU-SECURITY-PLUS.md).

## Sau giáo trình này

Bạn đã đủ nền để học các khoá chuyên sâu trên LabEx: *Nmap for Beginners*, *Wireshark for Beginners*, *Hydra for Beginners*, *Cryptography for Beginners*, *CTF for Beginners*, *Penetration Testing for Beginners* và *Linux Security for DevSecOps*.
