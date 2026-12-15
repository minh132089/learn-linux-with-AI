# Giáo trình: Học Linux trên Kali

6 course · 28 bài + 6 bài kiểm tra tổng hợp + 6 bài tình huống · 40 lab tự chấm điểm · khoảng **68 giờ**

Giáo trình đi từ "chưa biết gì về terminal" tới "tự viết được script Bash và cấu hình SSH, tường lửa".

## Lộ trình

| Course | Bạn sẽ làm được | Giờ |
|---|---|---|
| [C1 · Nền tảng Kali & Terminal](course-01-nen-tang-kali/README.md) | Đi lại trong hệ thống tệp, thao tác file, đọc và tìm mọi thứ, sửa file bằng nano/vim | 12 |
| [C2 · Người dùng & quyền](course-02-nguoi-dung-va-quyen/README.md) | Quản lý user, nhóm, quyền file, sudo, biến môi trường | 11 |
| [C3 · Xử lý văn bản](course-03-xu-ly-van-ban-log/README.md) | Pipe, grep, cut/sort/uniq, awk, sed | 9 |
| [C4 · Tiến trình, dịch vụ & sao lưu](course-04-tien-trinh-dich-vu/README.md) | Tiến trình, systemd, journal, cron, apt, nén và sao lưu | 13 |
| [C5 · Mạng](course-05-mang-tren-linux/README.md) | Cấu hình mạng, cổng, curl và wget | 7 |
| [C6 · Bash, SSH & tường lửa](course-06-bash-va-hardening/README.md) | Viết script Bash, SSH bằng khoá, iptables | 10,5 |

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
| c2-b6 | Biến môi trường và PATH | env, export, ~/.zshrc, PATH hijacking, /proc/&lt;pid&gt;/environ |
| c2-kt | 🧪 Kiểm tra tổng hợp Course 2 | lab tổng hợp c2-b1 → c2-b6, đạt từ 80% |
| c2-th | 🎭 Tình huống Course 2 | lộ bảng lương, người đã nghỉ, lệnh lạ |
| c3-b1 | Chuyển hướng và pipe | stdout/stderr, >, 2>, \|, tee, xargs |
| c3-b2 | grep và biểu thức chính quy | grep -E/-o/-v, regex |
| c3-b3 | cut, sort, uniq: thống kê dữ liệu | cut, sort, uniq -c, tr, wc |
| c3-b4 | awk và sed | awk theo cột, sed thay thế |
| c3-kt | 🧪 Kiểm tra tổng hợp Course 3 | lab tổng hợp c3-b1 → c3-b4, đạt từ 80% |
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
| c5-kt | 🧪 Kiểm tra tổng hợp Course 5 | lab tổng hợp c5-b1 → c5-b3, đạt từ 80% |
| c5-th | 🎭 Tình huống Course 5 | trỏ sai tên miền, cổng lạ, hết phiên |
| c6-b1 | Bash cơ bản | biến, if, tham số, exit code |
| c6-b2 | Vòng lặp, hàm và tự động hoá recon | for/while, hàm, /dev/tcp |
| c6-b3 | SSH và xác thực bằng khoá | ssh-keygen, sshd_config |
| c6-b4 | Tường lửa với iptables | chain, rule, policy |
| c6-kt | 🧪 Kiểm tra tổng hợp Course 6 | lab tổng hợp c6-b1 → c6-b4, đạt từ 80% |
| c6-th | 🎭 Tình huống Course 6 | script xoá nhầm, 50 máy, tự khoá mình |

## 🧪 Kiểm tra tổng hợp cuối course

Mỗi course kết thúc bằng một bài **kiểm tra tổng hợp** (mã `cN-kt`): một trang ôn tập (`kiem-tra-tong-hop/bai-hoc.md` trong thư mục course) và một lab 8–14 câu trộn kiến thức của mọi bài trong course, xoay quanh một tình huống chung.

- Làm sau khi xong mọi bài của course, lần đầu đừng mở lại bài học.
- Đạt từ **80%** là qua course. Mỗi câu ghi mã bài, ví dụ `Câu 3 [c1-b5]`: câu nào ✗ thì ôn lại đúng bài đó.

## 🎭 Bài tình huống

Qua bài kiểm tra rồi thì làm bài **tình huống** (mã `cN-th`, khoảng 1 giờ). Bạn nhận 3 tin nhắn kêu cứu, chỉ có triệu chứng: tự tìm nguyên nhân, tự chọn lệnh, tự sửa. Đề không nói dùng lệnh gì. Đạt từ **80%** (8/9 câu). Câu nào ✗ thì lúc chấm mới hiện mã bài cần ôn.

## Nhịp học gợi ý

- **Đều đặn:** 1 bài mỗi buổi, 4–5 buổi mỗi tuần, xong trong khoảng 6–7 tuần.
- **Thong thả:** 3 buổi mỗi tuần, khoảng 9–10 tuần.
