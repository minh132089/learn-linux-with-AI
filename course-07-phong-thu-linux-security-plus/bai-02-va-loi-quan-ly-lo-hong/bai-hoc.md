# Bài 2 · Vá lỗi và quản lý lỗ hổng trên Linux

> **Course 7: Phòng thủ Linux theo Security+** · Mã bài: `c7-b2` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Hiểu quản lý lỗ hổng là một **vòng đời liên tục**, không phải quét một lần rồi thôi.
- Đọc được CVE, CWE, NVD, CVSS 4.0, KEV, EPSS, SSVC, và biết vì sao không xếp hạng chỉ bằng CVSS.
- Kiểm tra gói chờ vá bằng `apt`, đọc chuỗi phiên bản Debian, tra CVE trong changelog.
- Nhận ra false positive do **backport** và biết lấy bằng chứng trước khi đóng finding.
- Biết khi nào bản vá cần khởi động lại, và vì sao Kali là bản rolling.
- Phân biệt remediation, mitigation, compensating control và exception.

## 🛡️ Vì sao quan trọng với cybersecurity

Phần lớn vụ xâm nhập không dùng zero-day. Chúng dùng lỗ hổng **đã có bản vá** nhưng chưa ai cài. Pentester đi từ phiên bản phần mềm (banner, `nmap -sV`) tới CVE rồi tới exploit. Blue team phải đi trước một bước: biết máy đang chạy phiên bản nào, lỗ hổng nào đang bị khai thác thật, vá cái gì trước. Scanner thường trả về hàng trăm finding. Xếp hạng sai thì đội vá nhầm chỗ ít nguy hiểm. Tin scanner mù quáng thì mất thời gian với báo nhầm (false positive), hoặc tệ hơn, yên tâm sai vì bị bỏ sót (false negative).

## 📘 Lý thuyết

### 1. Vòng đời quản lý lỗ hổng

| Bước | Làm gì | Trên Linux |
|---|---|---|
| 1. Kiểm kê tài sản | Biết có máy nào, chạy phần mềm gì | `dpkg -l`, `uname -r`, danh sách dịch vụ (bài c7-b1) |
| 2. Phát hiện | Quét, theo dõi thông báo bảo mật | Scanner, `apt list --upgradable` |
| 3. Phân tích, xác minh | Lỗ hổng có thật không, có ảnh hưởng máy mình không | `apt-cache policy`, changelog, `dpkg --compare-versions` |
| 4. Ưu tiên | Làm cái nào trước | KEV, EPSS, CVSS, giá trị tài sản, mức phơi ra Internet |
| 5. Xử lý | Vá, giảm thiểu, hoặc ghi ngoại lệ | `apt install --only-upgrade`, tường lửa, tắt tính năng |
| 6. Xác minh lại | Kiểm tra phiên bản, quét lại | `apt-cache policy`, `uname -r` sau khi khởi động lại |
| 7. Báo cáo | Owner, hạn xử lý, thời gian xử lý trung bình (MTTR) | Ghi lại và theo dõi xu hướng |

Vài thuật ngữ hay bị nhầm:

| Thuật ngữ | Nghĩa |
|---|---|
| Weakness | Điểm yếu trong thiết kế hoặc code, chưa chắc khai thác được |
| Vulnerability | Điểm yếu **khai thác được** |
| Exploit | Mã hoặc kỹ thuật khai thác lỗ hổng |
| Exposure | Tài sản dễ bị tiếp cận, ví dụ database mở ra Internet |
| Risk | Khả năng xảy ra kết hợp với mức thiệt hại |

### 2. Đặt tên và chấm điểm: CVE, CWE, NVD, CVSS 4.0

- **CVE** (ví dụ `CVE-2024-6387`): mã định danh duy nhất cho một lỗ hổng đã công bố. CVE **không** phải điểm số, không phải bản vá, cũng không chứng minh máy bạn bị ảnh hưởng.
- **CWE** (ví dụ `CWE-89` SQL injection, `CWE-79` XSS): **loại** điểm yếu. Một CWE gắn với rất nhiều CVE.
- **NVD**: cơ sở dữ liệu của NIST. Nó bổ sung cho mỗi CVE điểm CVSS, CWE và danh sách sản phẩm bị ảnh hưởng.
- **CVSS 4.0**: thang 0–10 đo **mức nghiêm trọng kỹ thuật**. Có bốn nhóm chỉ số: Base (đặc điểm vốn có), Threat (mức độ exploit đã phát triển), Environmental (môi trường của bạn), Supplemental (ngữ cảnh thêm).

| Điểm CVSS | Mức |
|---|---|
| 0.0 | None |
| 0.1–3.9 | Low |
| 4.0–6.9 | Medium |
| 7.0–8.9 | High |
| 9.0–10.0 | Critical |

> ⚠️ CVSS đo độ nặng **kỹ thuật**, không phải **rủi ro** của tổ chức bạn. CVSS 9.8 trên máy lab đã tắt, không có dữ liệu, ít nguy hiểm hơn CVSS 7.5 trên VPN gateway mở ra Internet và đang bị khai thác.

### 3. Ưu tiên theo rủi ro thật: KEV, EPSS, SSVC

| Công cụ | Trả lời câu hỏi | Ghi chú |
|---|---|---|
| **CISA KEV** | Lỗ hổng này **đã** bị khai thác ngoài thực tế chưa? | Có trong KEV thì ưu tiên cao, dù CVSS không cao nhất |
| **EPSS** (của FIRST) | Xác suất bị khai thác trong **30 ngày tới** là bao nhiêu? | Số từ 0 đến 1, cập nhật hằng ngày. Không đo thiệt hại |
| **SSVC** | Với tổ chức của tôi thì nên làm gì? | Cây quyết định, kết quả là Track, Track*, Attend hoặc Act |

Ví dụ trên slide, diễn giải lại: finding A có CVSS 9.8, EPSS 0.01, không trong KEV, nằm trên máy lab đã tắt. Finding B có CVSS 8.1, EPSS 0.87, có trong KEV, nằm trên VPN gateway mở ra Internet. **B phải làm trước.**

> 💡 FIRST khuyên **không nhân** CVSS với EPSS: hai con số đo hai thứ khác nhau, tích của chúng không có nghĩa rõ ràng. Hãy dùng chúng làm các tiêu chí xếp hạng lần lượt.

### 4. Kiểm tra bản vá bằng apt

Bạn đã dùng `apt` ở c4-b5. Giờ nhìn nó bằng con mắt của người vá lỗi:

```bash
sudo apt update                           # tải danh sách gói mới nhất từ kho (cần sudo và Internet)
apt list --upgradable                     # gói nào đang có bản mới hơn bản đã cài
apt-cache policy openssl                  # bản đang cài (Installed) và bản có trong kho (Candidate)
sudo apt install --only-upgrade openssl   # chỉ nâng cấp một gói đã cài
sudo apt full-upgrade                     # nâng cấp toàn bộ (cách Kali khuyên dùng)
```

Output mẫu:

```text
$ apt list --upgradable
Listing... Done
libssl3t64/kali-rolling 3.5.4-1 amd64 [upgradable from: 3.5.3-1]
openssl/kali-rolling 3.5.4-1 amd64 [upgradable from: 3.5.3-1]

$ apt-cache policy openssl
openssl:
  Installed: 3.5.3-1
  Candidate: 3.5.4-1
  Version table:
     3.5.4-1 500
        500 http://http.kali.org/kali kali-rolling/main amd64 Packages
 *** 3.5.3-1 100
        100 /var/lib/dpkg/status
```

`Installed` khác `Candidate` nghĩa là kho đã có bản mới mà máy chưa cài. Dòng `Listing... Done` không phải là gói, đừng đếm nó.

> 💡 `apt update` **không** cài gì cả, nó chỉ làm mới danh sách. Quên chạy nó thì `apt list --upgradable` dựa trên danh sách cũ và báo thiếu.

### 5. Đọc chuỗi phiên bản Debian

Dạng chung: `[epoch:]phiên-bản-upstream[-bản-đóng-gói]`. Ví dụ `1:9.2p1-2+deb12u3` của OpenSSH trên Debian 12:

| Phần | Giá trị | Ý nghĩa |
|---|---|---|
| Epoch | `1:` | Số "thế hệ", dùng khi cách đánh số thay đổi. Epoch lớn hơn luôn thắng |
| Upstream | `9.2p1` | Phiên bản gốc của tác giả phần mềm |
| Bản đóng gói | `2` | Lần đóng gói thứ 2 của Debian cho bản upstream này |
| Đuôi | `+deb12u3` | Bản cập nhật thứ 3 cho Debian 12 (bookworm) |

Các đuôi hay gặp khác:

- `~deb12u1`: dấu `~` làm phiên bản **nhỏ hơn** bản không có nó, ví dụ `3.0.15-1~deb12u1` < `3.0.15-1`.
- `+b1`: biên dịch lại, mã nguồn không đổi.
- `+dfsg`: mã nguồn đã bỏ phần không tự do.
- `kali1`: Kali chỉnh sửa thêm, ví dụ `7.95+dfsg-3kali1`.

Đừng so bằng mắt. Nhờ `dpkg`:

```bash
dpkg --compare-versions 2.36-9+deb12u4 gt 2.36-9+deb12u3 && echo "mới hơn"
dpkg --compare-versions 3.0.15-1~deb12u1 lt 3.0.15-1 && echo "dấu ~ làm nó nhỏ hơn"
```

Toán tử: `lt` (nhỏ hơn), `le`, `eq`, `ge`, `gt`. Lệnh không in gì, chỉ trả mã thoát 0 (đúng) hoặc 1 (sai), nên hay ghép với `&& echo`.

### 6. Backport và false positive: đọc changelog

Debian stable giữ **nguyên phiên bản upstream** suốt vòng đời một bản phát hành, để không làm hỏng hệ thống. Khi có lỗ hổng, đội bảo mật **backport**: lấy riêng đoạn sửa lỗi từ bản upstream mới, vá vào bản cũ, rồi tăng phần đuôi (ví dụ `+deb12u1` lên `+deb12u2`).

Hệ quả: scanner chỉ nhìn phiên bản upstream sẽ thấy "OpenSSH 9.2p1, mà lỗi được sửa ở 9.8p1" và báo có lỗ hổng, dù máy **đã được vá**. Đó là **false positive**. Ví dụ thật: CVE-2024-6387 (regreSSHion) được sửa ở OpenSSH upstream 9.8p1, nhưng Debian 12 vá ngay trên 9.2p1 bằng một bản `+deb12uN`.

Bằng chứng nằm trong changelog mà gói Debian nào cũng cài kèm:

```bash
zcat /usr/share/doc/openssh-client/changelog.Debian.gz | head -n 20    # phần đầu, mới nhất
zgrep -n 'CVE-2024-6387' /usr/share/doc/openssh-client/changelog.Debian.gz   # tìm một CVE cụ thể
zgrep -c 'CVE-' /usr/share/doc/openssh-client/changelog.Debian.gz      # số DÒNG có nhắc CVE
apt changelog openssh-client                                           # bản đầy đủ trên mạng (cần Internet)
```

Mỗi mục changelog có dạng:

```text
curl (7.88.1-10+deb12uN) bookworm-security; urgency=medium     ← tên-nguồn (phiên bản) nhánh; độ khẩn

  * Fix CVE-AAAA-NNNNN: ...                                     ← các thay đổi trong bản này

 -- Người đóng gói <email>  Ngày giờ                            ← ai, khi nào
```

Mục mới nhất nằm trên cùng. CVE nằm trong mục của phiên bản X nghĩa là **từ bản X trở đi** đã có bản vá. Nếu bản đang cài mới hơn hoặc bằng X thì máy đã được vá, finding là false positive: ghi bằng chứng rồi đóng. Phải đọc đúng mục, tức dòng tiêu đề **ngay phía trên** CVE, không phải dòng đầu file.

> ⚠️ Không đóng finding chỉ vì quản trị viên nói "đã vá rồi". Cần bằng chứng: phiên bản gói, mục changelog hoặc thông báo bảo mật của nhà phát hành, và kết quả quét lại.

**Quét có xác thực và không xác thực.** Quét không xác thực chỉ nhìn từ bên ngoài, ví dụ đọc banner `SSH-2.0-OpenSSH_9.2p1 Debian-2+deb12u3` như bạn đã làm với `nc` ở c5-b4. Nó dễ báo nhầm vì chỉ thấy số phiên bản. Quét có xác thực (đăng nhập vào máy hoặc dùng agent) đọc được cơ sở dữ liệu gói `dpkg` và dữ liệu vá của nhà phát hành, nên chính xác hơn nhiều.

### 7. Kernel: cài rồi chưa chắc đã chạy

Kernel mới được cài vào `/boot`, nhưng máy **vẫn chạy kernel cũ** cho tới khi khởi động lại. Vì vậy lỗ hổng kernel vẫn còn dù `apt` đã báo cài xong.

```bash
uname -r                                       # kernel ĐANG CHẠY
ls -1 /boot/vmlinuz-*                          # các kernel ĐÃ CÀI
ls -1 /boot/vmlinuz-* | sort -V | tail -n 1    # kernel mới nhất đã cài
dpkg -l 'linux-image-*' | grep '^ii'           # các gói kernel đã cài
```

Output mẫu:

```text
$ uname -r
6.12.38+kali-amd64
$ ls -1 /boot/vmlinuz-*
/boot/vmlinuz-6.12.38+kali-amd64
/boot/vmlinuz-6.16.8+kali-amd64
```

Máy này đã cài kernel 6.16.8 nhưng vẫn chạy 6.12.38: **cần khởi động lại**. `sort -V` so theo phiên bản (6.9 < 6.12), còn `sort` thường thì so từng ký tự nên dễ sai.

Thư viện cũng vậy: sau khi vá `openssl`, dịch vụ đang chạy vẫn giữ bản cũ trong RAM cho tới khi được restart. Gói `needrestart` của Debian liệt kê các dịch vụ cần khởi động lại.

### 8. Kali là bản rolling

Debian stable vá bằng backport và giữ nguyên phiên bản. **Kali Rolling** (dựa trên Debian testing) thì cập nhật liên tục: bản vá thường đến bằng cách lên hẳn phiên bản upstream mới trong kho `kali-rolling`. Không có chuyện một bản snapshot như Kali 2025.4 được vá riêng. Cách duy nhất để được vá là cập nhật thường xuyên:

```bash
sudo apt update && sudo apt full-upgrade -y
```

Hệ quả: Kali hợp làm máy tấn công luôn có công cụ mới, **không** hợp làm server cần ổn định lâu dài. Trước khi `full-upgrade` một máy Kali quan trọng, hãy chụp snapshot máy ảo để có đường lui.

### 9. Xử lý: remediation, mitigation, ngoại lệ

| Cách | Nghĩa | Ví dụ trên Linux |
|---|---|---|
| **Remediation** | Loại bỏ nguyên nhân lỗ hổng | `sudo apt install --only-upgrade sudo`, gỡ dịch vụ không cần, sửa cấu hình sai |
| **Mitigation** | Giảm khả năng hoặc thiệt hại, lỗ hổng **vẫn còn** | Rule tường lửa chặn cổng, tắt tính năng bị lỗi, giảm quyền tài khoản dịch vụ |
| **Compensating control** | Biện pháp thay thế khi chưa thể vá | Server cũ không vá được: đưa vào VLAN riêng, chỉ jump server được truy cập |
| **Exception** | Lỗ hổng có thật, tạm chấp nhận | Phải có owner, lý do, kiểm soát bù trừ, **ngày hết hạn** và người có thẩm quyền duyệt |
| **False positive** | Lỗ hổng **không** tồn tại trên máy | Đã backport bản vá: đóng finding kèm bằng chứng |

Quy trình vá chuẩn: thu thập thông tin, xác định phạm vi ảnh hưởng, đánh giá, thử nghiệm, phê duyệt, triển khai theo giai đoạn, rồi xác minh. Triển khai theo giai đoạn: **Lab → Pilot → nhóm ít rủi ro → Production diện rộng → hệ thống đặc biệt**. Bản vá khẩn cấp được rút ngắn quy trình, nhưng không được bỏ bước ghi nhận, xác minh và theo dõi. Trên Linux có vài công cụ hỗ trợ:

```bash
sudo apt-mark hold nginx    # tạm giữ nguyên một gói trong lúc pilot (gỡ bằng apt-mark unhold)
apt-mark showhold           # xem gói nào đang bị giữ
```

Sau khi vá: kiểm tra `apt-cache policy` (Installed đã là bản vá), restart dịch vụ hoặc khởi động lại máy, rồi **quét lại** bằng cùng scanner, cùng quyền truy cập. Không đóng finding chỉ vì phiếu công việc ghi "đã xong".

## 🎓 Góc Security+

| Khái niệm trên slide (Lesson 8) | Làm trên Linux |
|---|---|
| Vulnerability management là vòng đời liên tục | Kiểm kê, quét, xác minh, ưu tiên, xử lý, quét lại, rồi lặp lại |
| CVE, CWE, NVD | `zgrep CVE-` trong changelog; tra NVD để biết CWE và CVSS |
| CVSS 4.0 | Một tiêu chí, không phải tiêu chí duy nhất |
| KEV, EPSS, SSVC | Xếp hạng: KEV trước, rồi EPSS, rồi mới tới CVSS |
| False positive do backport (Lab 3) | Tìm mục changelog chứa CVE, so với bản đang cài bằng `dpkg --compare-versions` |
| Authenticated vs unauthenticated scan | Banner SSH nhìn từ ngoài so với `dpkg -l` và changelog trong máy |
| Remediation, mitigation, compensating control | `apt install --only-upgrade` so với tường lửa, tắt tính năng, cô lập mạng |
| Quy trình patching chuẩn, Lab → Pilot → Production | Snapshot máy ảo, `apt-mark hold`, nâng cấp dần từng nhóm |
| Validation và rescan | `apt-cache policy`, `uname -r` sau khi khởi động lại, quét lại |

> 🎯 Mẹo thi: scanner báo CVE nhưng nhà phát hành đã backport bản vá, phiên bản không đổi → **false positive**. Lỗ hổng có trong KEV nhưng EPSS thấp → **vẫn ưu tiên**, vì đã có bằng chứng bị khai thác. Chưa vá được, tạm chặn bằng tường lửa → **mitigation / compensating control**.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `apt update` | Làm mới danh sách gói | `sudo apt update` |
| `apt list --upgradable` | Gói đang chờ nâng cấp | `apt list --upgradable 2>/dev/null` |
| `apt-cache policy` | Bản đã cài và bản trong kho | `apt-cache policy openssl` |
| `apt install --only-upgrade` | Chỉ nâng cấp một gói | `sudo apt install --only-upgrade sudo` |
| `dpkg --compare-versions` | So hai phiên bản Debian | `dpkg --compare-versions 1.2-1 lt 1.2-2 && echo cũ hơn` |
| `zcat` / `zgrep` | Đọc / tìm trong file `.gz` | `zgrep -n CVE- changelog.Debian.gz` |
| `uname -r` | Kernel đang chạy | `uname -r` |
| `sort -V` | Sắp xếp theo phiên bản | `ls -1 /boot/vmlinuz-* \| sort -V` |
| `apt-mark hold` | Giữ một gói không cho nâng cấp | `sudo apt-mark hold nginx` |

## ⚠️ Lỗi hay gặp

- **`apt list --upgradable | wc -l` ra thừa 1**: dòng `Listing... Done` không phải gói.
- **Quên `sudo apt update`**: danh sách cũ nên `apt list --upgradable` báo thiếu bản vá.
- **Đếm CVE bằng `zgrep -c`**: đó là số **dòng** có nhắc CVE. Một CVE có thể được nhắc nhiều lần. Muốn số mã khác nhau thì `zgrep -oE ... | sort -u | wc -l`.
- **Lấy phiên bản ở dòng đầu changelog**: đó là bản mới nhất, chưa chắc là bản chứa bản vá. Lấy dòng tiêu đề ngay phía trên CVE.
- **So phiên bản bằng mắt hoặc `sort` thường**: `1.10` với `1.9`, dấu `~`, epoch `1:` đều dễ làm sai. Dùng `dpkg --compare-versions`.
- **Xếp hạng chỉ theo CVSS**: lỗ hổng 9.8 trên máy cô lập có thể ít khẩn cấp hơn lỗ hổng 6.5 đang bị khai thác (KEV) trên máy mở ra Internet.
- **Vá kernel rồi quên khởi động lại**: `uname -r` vẫn là bản cũ thì lỗ hổng vẫn còn.
- **Nhầm mitigation là remediation**: chặn cổng bằng tường lửa không xoá lỗ hổng. Finding vẫn mở cho tới khi vá xong và quét lại.

## ✅ Tự kiểm tra nhanh

1. CVE và CVSS khác nhau thế nào?
   <details><summary>Đáp án</summary>CVE là <b>mã định danh</b> của một lỗ hổng. CVSS là <b>thang điểm</b> mức nghiêm trọng kỹ thuật. Bản thân CVE không có điểm.</details>
2. Lỗ hổng A: CVSS 9.8, không trong KEV, EPSS 0.02. Lỗ hổng B: CVSS 7.2, có trong KEV. Vá cái nào trước?
   <details><summary>Đáp án</summary>B, vì đã có bằng chứng bị khai thác thật. CVSS chỉ là một tiêu chí.</details>
3. Scanner báo gói `tar 1.34+dfsg-1.2+deb12u1` dính một CVE đã sửa ở upstream 1.35. Bạn kiểm tra gì trước khi vá?
   <details><summary>Đáp án</summary>Tìm CVE đó trong <code>/usr/share/doc/tar/changelog.Debian.gz</code> (hoặc Debian Security Tracker). Nếu CVE nằm trong mục của một phiên bản nhỏ hơn hoặc bằng bản đang cài thì Debian đã backport bản vá: đó là false positive, đóng finding kèm bằng chứng.</details>
4. Vì sao sau khi `apt full-upgrade` cài kernel mới, lỗ hổng kernel vẫn còn?
   <details><summary>Đáp án</summary>Kernel mới mới chỉ nằm trong <code>/boot</code>. Máy vẫn chạy kernel cũ cho tới khi khởi động lại. Kiểm tra bằng <code>uname -r</code>.</details>
5. Chặn cổng 8080 bằng tường lửa trong lúc chờ cửa sổ bảo trì là remediation hay mitigation?
   <details><summary>Đáp án</summary>Mitigation: giảm khả năng bị khai thác, lỗ hổng vẫn còn. Remediation là cài bản vá hoặc gỡ bỏ thành phần bị lỗi.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 8 – Quản Lý Lỗ Hổng Bảo Mật (CVE, CWE & NVD; CVSS 4.0; KEV, EPSS & SSVC; False Positive & False Negative; Remediation vs Mitigation; Quy Trình Patching Chuẩn; Lab 2 và Lab 3)
- LabEx: *Linux+ › Inspect and Verify RPM Packages* (cùng ý tưởng cho hệ RPM), *Linux Security for DevSecOps*
- Debian Security Tracker (tra một CVE được vá ở bản nào): <https://security-tracker.debian.org/tracker/>
- CISA KEV: <https://www.cisa.gov/known-exploited-vulnerabilities-catalog>
- EPSS: <https://www.first.org/epss/> · CVSS 4.0: <https://www.first.org/cvss/> · NVD: <https://nvd.nist.gov/>
- `man apt`, `man apt-cache`, `man dpkg` (mục `--compare-versions`)

---

➡️ **Tiếp theo:** làm [KALI-LAB/c7-b2/lab.md](../../KALI-LAB/c7-b2/lab.md) (trên Kali: `cd ~/learn-linux/c7-b2`)
