# Đối chiếu giáo trình với LabEx

> Đọc ngày 12/12/2026 bằng trình duyệt đã đăng nhập của bạn. Chỉ ghi lại **tên khoá, tên lab và chủ đề** để đối chiếu, không chép nội dung bài của LabEx. Lab nào cần gói Pro thì LabEx sẽ báo khi bạn mở.

## 1. Đã đọc những khoá nào

| Khoá trên LabEx | Số lab | Nội dung chính |
|---|---|---|
| Quick Start with Linux | 10 | Lệnh cơ bản, file, quyền, user (bạn đang học khoá này) |
| Linux Commands Practice Online | 41 | Từng lệnh một: file, xem nội dung, tìm kiếm, xử lý văn bản, top/free/df/du |
| Linux for Noobs | 37 | Rộng nhất cho người mới: thêm biến môi trường, nén/sao lưu, ổ đĩa, SSH/SCP, script, backup theo lịch |
| Shell for Beginners | 18 | Bash: biến, tham số, mảng, số học, chuỗi, điều kiện, vòng lặp, hàm, trap |
| CompTIA Linux+ Training Labs | 33 | Thiên về quản trị: vim/nano, tar, phân vùng, RAID/LVM, GRUB, SELinux, GPG |
| Linux Security for DevSecOps | 20 | Hardening: cổng lộ, quyền file bí mật, sudo, cron chạy root, bí mật trong biến môi trường, PATH an toàn |
| Become a Junior System Administrator | 10 ngày | Mô phỏng 2 tuần làm sysadmin: log, quyền, tiến trình, mạng, phần mềm, backup, script |
| Kali Linux for Beginners | 27 | Terminal trên Kali, nmap, curl, tcpdump, John, Hydra, Metasploit, iptables |
| Cybersecurity Labs for Beginners | 22 | Hydra, Nmap, OpenSSL, Netcat, Wireshark, John, Nikto, Steghide |
| CTF for Beginners | 10 | File ẩn, mật khẩu yếu, cổng mở, backup lộ, bí mật trong log và biến môi trường |
| Cryptography for Beginners | 10 | Mã hoá đối xứng/bất đối xứng, SHA-256, chữ ký số, HMAC, chứng chỉ X.509 |

## 2. Bảng đối chiếu chủ đề

✅ giáo trình đã có đủ · 🟡 có một phần · ❌ chưa có

| Chủ đề | LabEx dạy ở | Giáo trình của bạn | |
|---|---|---|---|
| Terminal, man, history | Quick Start, Noobs, Kali | c1-b1 | ✅ |
| Điều hướng, thao tác file | Quick Start, Commands, Kali | c1-b2, c1-b3 | ✅ |
| Xem, so sánh nội dung | Commands, Quick Start | c1-b4 | ✅ |
| Tìm file, file ẩn | Commands, CTF | c1-b5 | ✅ |
| **Trình soạn thảo nano/vim** | Linux+ | c1-b6 | ✅ |
| User, nhóm, quyền, SUID, sudo | Quick Start, Linux+, DevSecOps | c2-b1 → c2-b4 | ✅ |
| Hash, bẻ mật khẩu yếu | Kali, Cyber Labs, CTF | c2-b5 | ✅ |
| **Biến môi trường, PATH, file cấu hình shell** | Noobs, Linux+, DevSecOps (*Safe Script PATH*, *Process Env Secret*), CTF (*Environment Variable Leak*) | c2-b6 | ✅ |
| Pipe, grep, regex, cut/sort/uniq, awk/sed | Commands, Noobs | c3-b1 → c3-b4 | ✅ |
| Điều tra log | Kali, CTF, Junior SysAdmin | c3-b5, c4-b3 | ✅ |
| Tiến trình, systemd, cron | Kali, Noobs, Linux+, DevSecOps | c4-b1 → c4-b4 | ✅ |
| Cài gói, công cụ Kali | Kali, Noobs | c4-b5 | ✅ |
| **Nén, sao lưu, khôi phục (tar, gzip, zip)** | Noobs (4 lab), Linux+, DevSecOps (*Remove Exposed Backup Archive*), CTF (*Exposed Backup*) | c4-b6 | ✅ |
| **Dung lượng đĩa (df, du, free)** | Commands, Noobs | c4-b6 | ✅ |
| Mạng, cổng, curl, netcat, nmap, tcpdump | Kali, Cyber Labs, DevSecOps | c5-b1 → c5-b5 | ✅ |
| Bash: biến, điều kiện, vòng lặp, hàm | Shell for Beginners | c6-b1, c6-b2 | ✅ |
| Bash: số học, chuỗi, `trap` | Shell for Beginners | Chưa có | 🟡 |
| SSH, khoá, scp | Noobs, Linux+ | c6-b3 | ✅ |
| Tường lửa iptables | Kali, Linux+ | c6-b4 | ✅ |
| **Mã hoá file, encoding (openssl, gpg, base64)** | Cyber Labs (3 lab OpenSSL), Linux+ (GPG), Crypto | c6-b5 (nền từ `sha256sum` ở c1-b4, `openssl passwd` ở c2-b5) | ✅ |
| Săn bí mật lộ (mật khẩu trong file, log, biến môi trường) | DevSecOps, CTF | c1-b5 (file), c2-b6 (biến môi trường, `/proc`), c4-b6 (backup lộ), c3-b4, c6-b6 | ✅ |
| Phân vùng, RAID/LVM, GRUB, SELinux, RPM | Linux+ | Không đưa vào, vì là chủ đề quản trị, chưa cần cho người mới học bảo mật | ➖ |

## 3. Điểm giáo trình của bạn có mà khoá cơ bản của LabEx không có

- Mọi lab chạy **ngay trên máy Kali của bạn**, không phụ thuộc môi trường trình duyệt, nên quen luôn với máy thật.
- Góc nhìn **phòng thủ** xuyên suốt: điều tra auth.log (c3-b5), tìm persistence trong cron (c4-b4), audit dịch vụ lạ (c5-b2), dự án script audit (c6-b6).
- Tiến độ, điểm lab và chỗ vướng được ghi lại để AI đánh giá và chỉnh bài theo bạn.

## 4. Đề xuất bổ sung 4 bài (✅ đã thêm ngày 12/12/2026)

| Bài mới | Đặt ở đâu | Vì sao | Lab LabEx để luyện thêm |
|---|---|---|---|
| ✅ **Trình soạn thảo nano và vim** | Cuối Course 1 (c1-b6) | Các bài sau phải sửa file cấu hình. Bị kẹt trong vim là chuyện người mới nào cũng gặp | Linux+ › Edit Text with Vim and Nano |
| ✅ **Biến môi trường và PATH** | Cuối Course 2 (c2-b6) | Hiểu `export`, `~/.zshrc`, `PATH`. Về bảo mật: PATH hijacking, bí mật lộ qua biến môi trường và `/proc/<pid>/environ` | Noobs › Environment Variables in Linux; DevSecOps › Safe Script PATH, Process Env Secret; CTF › Environment Variable Leak |
| ✅ **Nén, sao lưu và dung lượng đĩa** | Cuối Course 4 (c4-b6) | tar/gzip/zip, df/du, sao lưu và khôi phục, file backup bị lộ là lỗi rất hay gặp khi pentest | Noobs › File Packaging and Compression, Scheduled Backup and Recovery; Linux+ › Back Up and Restore with tar; DevSecOps › Remove Exposed Backup Archive |
| ✅ **Mã hoá dữ liệu: encoding, openssl, gpg** | Course 6, trước dự án cuối (c6-b5, dự án chuyển thành c6-b6) | Phân biệt encoding, hash và mã hoá. Mã hoá/giải mã file bằng `openssl enc` và `gpg` | Cyber Labs › Introduction to Encryption with OpenSSL, Encrypt Files in OpenSSL; Linux+ › Encrypt and Decrypt Files with GPG; Crypto › Hash Data with SHA-256 |

Đã thêm cả 4 bài: giáo trình giờ có **34 bài, khoảng 64,5 giờ**. Phần Bash số học, chuỗi và `trap` có thể thêm làm "thử thách thêm" ở c6-b1, c6-b2 thay vì thành bài riêng.

## 5. Học kết hợp: xong bài nào, luyện thêm lab LabEx nào

Cột **Tham khảo LabEx** trong file Excel đã ghi đúng tên lab cho từng bài. Thứ tự khuyên dùng:

1. Đọc `bai-hoc.md` và làm lab của giáo trình trên Kali.
2. Làm thêm 1–2 lab LabEx tương ứng để gặp lại kiến thức trong môi trường khác. LabEx nhiều lab dùng Ubuntu nên shell là bash chứ không phải zsh.
3. Xong cả 6 course thì học tiếp các khoá chuyên sâu: *Nmap*, *Wireshark*, *Hydra for Beginners*, *Cryptography for Beginners*, *CTF for Beginners*, *Penetration Testing for Beginners*, *Linux Security for DevSecOps*.

> Các chữ viết tắt trong cột Tham khảo LabEx: *Kali Beginners* = Kali Linux for Beginners · *Commands Practice* = Linux Commands Practice Online · *Shell Beginners* = Shell for Beginners · *Linux+* = CompTIA Linux+ Training Labs · *DevSecOps* = Linux Security for DevSecOps · *Cyber Labs* = Cybersecurity Labs for Beginners · *Crypto* = Cryptography for Beginners.
