# Đối chiếu giáo trình Linux với slide Security+ của trung tâm

> Nguồn: 16 bài slide CompTIA Security+ SY0-701 (khoảng 1.000 trang) và *Từ điển thuật ngữ Lesson 5 – Network Security* do trung tâm phát cho học viên (slide không kèm trong repo). Mình chỉ lọc phần **làm được trên Linux** để bổ sung vào giáo trình. Phần lý thuyết quản trị như chính sách, rủi ro, pháp lý thì học theo slide ở lớp.

## 1. Mỗi bài Security+ ứng với bài Linux nào

Học bài nào ở trung tâm thì làm các bài Linux tương ứng để thấy lý thuyết chạy thật trên máy.

| Slide Security+ | Nội dung chính | Bài Linux nên làm kèm | Mức phủ |
|---|---|---|---|
| **L1** Khái niệm nền tảng | CIA, AAA, loại control, Zero Trust | c2-b1, c2-b2 (xác thực, phân quyền), c4-b3 (accounting = log) | ✅ |
| **L2** Các loại mối đe doạ | Attack surface, cổng mở, mật khẩu mặc định, *Lab 1: Finding Open Service Ports* | c5-b2, c5-b5 | ✅ |
| **L3** Giải pháp mật mã | Hash, salt, đối xứng/bất đối xứng, PKI, CSR, chữ ký số, TLS | c1-b4, c2-b5, c6-b5, **c7-b5** | ✅ (đã bổ sung) |
| **L4** Danh tính & truy cập | Chính sách mật khẩu NIST, least privilege, loại tài khoản | c2-b1, c2-b4, **c7-b3** | ✅ (đã bổ sung) |
| **L5** Kiến trúc mạng doanh nghiệp | Vùng mạng, firewall, IDS/IPS, SSH, jump server | c5-b1, c6-b3, c6-b4 | ✅ |
| **L6** Kiến trúc mạng đám mây | Cloud, container, IaC, Zero Trust | (chưa có, xem mục 3) | ➖ |
| **L7** Khả năng phục hồi | Backup 3-2-1-1-0, kiểm tra restore, xoá dữ liệu an toàn | c4-b6, c6-b5 | ✅ |
| **L8** Quản lý lỗ hổng | Bề mặt tấn công Linux, CVE/CVSS/KEV/EPSS, patching, false positive do backport | c4-b5, **c7-b2** | ✅ (đã bổ sung) |
| **L9** Năng lực bảo mật mạng | Secure baseline, CIS, hardening server, ACL/firewall rule, HIDS/NIDS | c6-b4, **c7-b1**, **c7-b4** | ✅ (đã bổ sung) |
| **L10** Bảo mật thiết bị đầu cuối | Hardening OS, dịch vụ và cổng, quyền file, host firewall, giám sát | c2-b2, c4-b2, c6-b4, **c7-b1**, **c7-b4** | ✅ (đã bổ sung) |
| **L11** Bảo mật ứng dụng | Giao thức không an toàn, TLS, SFTP, kiểm tra chứng thư, log nhạy cảm | c3-b4, c5-b3, c5-b4, c6-b3, **c7-b5** | ✅ (đã bổ sung) |
| **L12** Cảnh báo & giám sát | Ứng phó sự cố, order of volatility, chứng cứ, syslog, log Linux, *Bài thực hành 2: Syslog & SSH* | c3-b5, c4-b3, **c7-b4**, **c7-b6** | ✅ (đã bổ sung) |
| **L13** Chỉ dấu hoạt động độc hại | Mã độc, persistence, leo thang đặc quyền, phân tích web log | c1-b5, c2-b3, c3-b3, c4-b1, c4-b4, **c7-b6** | ✅ |
| **L14** Quản trị an ninh | Policy, quản lý thay đổi, tự động hoá | c1-b6 (sửa cấu hình an toàn), c6-b1, c6-b2 (tự động hoá) | 🟡 phần lớn là lý thuyết |
| **L15** Quản trị rủi ro | ALE, BIA, các giai đoạn pentest, ROE | Lý thuyết, không có phần Linux riêng | ➖ |
| **L16** Bảo vệ dữ liệu & tuân thủ | Phân loại dữ liệu, lưu giữ/huỷ, DLP, masking | c3-b4 (che dữ liệu nhạy cảm), c4-b6 | 🟡 |
| **NETWORKING** Từ điển thuật ngữ | OSI, subnet, VLAN, ACL, jump server | c5-b1, c5-b2, c6-b4 | ✅ |

Mỗi file `bai-hoc.md` giờ đều có dòng **🎓 Slide Security+ ở trung tâm** ở mục *Tham khảo thêm*. File Excel cũng có thêm cột **Slide Security+ (trung tâm)**.

## 2. Phần đã bổ sung: Course 7 · Phòng thủ Linux theo Security+

Đây là những chỗ slide có dạy, liên quan trực tiếp tới Linux, nhưng giáo trình cũ chưa có bài thực hành:

| Mã | Bài | Lấy từ slide | Thực hành gì trên Kali |
|---|---|---|---|
| c7-b1 | Hardening theo baseline với Lynis | L9, L10 | Chạy Lynis, đọc hardening index, phát hiện configuration drift so với baseline |
| c7-b2 | Vá lỗi và quản lý lỗ hổng trên Linux | L8 | `apt list --upgradable`, tìm CVE trong changelog, xếp ưu tiên theo KEV/EPSS/CVSS, nhận ra false positive do backport |
| c7-b3 | Chính sách mật khẩu và khoá tài khoản (PAM) | L4 | Đối chiếu `pwquality.conf` với NIST SP 800-63B, `chage`, khoá tài khoản, tìm tài khoản mồ côi |
| c7-b4 | Giám sát host: auditd và kiểm tra toàn vẹn file | L9, L10, L12 | Đặt rule auditd, tra bằng `ausearch`, dùng baseline sha256 để phát hiện file bị sửa |
| c7-b5 | Chữ ký số, chứng chỉ và TLS với openssl | L3, L11 | Tạo khoá và CSR như demo trên slide, đọc chứng chỉ X.509, `openssl s_client`, ký và xác minh file, HMAC |
| c7-b6 | Dự án: ứng phó sự cố trên máy Linux | L12, L13 | Thu dữ liệu theo order of volatility, tìm tiến trình chạy từ file đã xoá, dựng timeline từ auth.log, giữ chứng cứ bằng hash, viết báo cáo |

Nên học Course 7 **sau Course 6**. Nếu ở trung tâm đang học tới bài nào trong bảng trên thì có thể làm bài đó sớm, miễn đã xong Course 1–3.

## 3. Phần cố ý chưa đưa vào

| Chủ đề trên slide | Lý do |
|---|---|
| Mã hoá ổ đĩa (L3: BitLocker, trên Linux là LUKS) | Thực hành trên máy Kali chính dễ làm mất dữ liệu. Nên làm trên máy ảo riêng với ổ đĩa phụ |
| Container, SELinux/AppArmor, IaC (L6) | Cần Docker và kiến thức cloud. Hợp với một course riêng sau này |
| Kerberos, LDAP, SAML, OAuth (L4) | Thuộc hệ thống danh tính doanh nghiệp, không phải Linux cơ bản |
| VPN/IPsec, Wi-Fi, NAC (L5, L9) | Cần thiết bị mạng hoặc nhiều máy |
| Rủi ro, BIA, chính sách, pháp lý (L14–L16) | Là lý thuyết quản trị, học theo slide là đủ |

## 4. Gợi ý theo lab trên slide

Lab 1 của Lesson 2 dùng mô hình **Kali quét một máy Ubuntu Server** trong mạng Host-only. Các lab Linux của giáo trình chạy trên `127.0.0.1` cho an toàn. Khi đã quen, bạn có thể dựng thêm một máy ảo Ubuntu như slide để luyện c5-b5 và c7-b1 trên "máy mục tiêu" thật.
