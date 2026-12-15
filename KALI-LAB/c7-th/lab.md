# Lab c7-th · Tình huống Course 7

> 🎭 Bạn vào vai chuyên viên bảo mật mới của cửa hàng máy tính **An Tâm**, ca đầu tiên đã có ba việc cháy nhà. Đọc tin nhắn, tự tìm nguyên nhân, tự chọn lệnh. Chạy lab trên Kali tại `~/learn-linux/c7-th`

## Luật chơi

- Làm sau khi xong Course 7 và bài kiểm tra tổng hợp cuối course.
- Không mở lại bài học; chỉ được dùng `man` hoặc `--help` để tra lệnh.
- Thời gian khoảng 60–75 phút. Đạt khi được từ 80% (8/9 câu).
- Không mở `lab.sh` khi đang làm bài.
- Mọi dữ liệu đều giả lập, kể cả các mã CVE. Không cần `sudo`.

## Chuẩn bị

```bash
cd ~/learn-linux/c7-th
bash lab.sh setup
```

## Tình huống 1 · Tối nay chỉ kịp vá hai gói

> 📩 **16:00, anh Minh (trưởng nhóm IT) nhắn:**
> "Máy quét vừa trả về 6 lỗ hổng trên máy chủ Debian. Tối nay anh chỉ xin được 30 phút bảo trì, vá được đúng **hai** gói thôi. Bạn Tuấn bảo cứ điểm cao nhất mà vá. Anh thấy nghi nghi, vì lần trước máy quét báo một lỗi mà thật ra mình vá rồi. Em chọn giúp anh, rồi xếp luôn thứ tự cho mấy gói còn lại."

**Hiện trường:** `~/lab/c7-th/th1/`. `lo-hong.csv` là kết quả quét. Thư mục `changelog/` là nhật ký thay đổi của từng gói, bản mới nhất nằm trên cùng.

**Bạn cần giao lại:**

1. Mã CVE của cảnh báo nhầm (lỗi đã được vá trong bản đang cài), ghi vào `answers/th1-bao-nham.txt` (một dòng).
2. Tên hai gói cần vá tối nay, ghi vào `answers/th1-hai-goi.txt` (mỗi dòng một tên gói, thứ tự không quan trọng).
3. Kế hoạch đầy đủ cho **mọi gói thật sự có lỗi**, ghi vào `th1/ke-hoach.csv`. Dòng đầu là `thu_tu,goi`, các dòng sau dạng `1,ten-goi`, làm trước đứng trước.

<details><summary>🆘 Bí quá thì mở</summary>Điểm nặng nhẹ chỉ nói lỗi nguy hiểm tới đâu nếu bị khai thác. Trước đó còn phải hỏi: đã có ai khai thác nó ngoài đời chưa, và khả năng sắp bị khai thác là bao nhiêu. Còn chuyện báo nhầm: so đúng từng ký tự của phiên bản đang cài với phiên bản ghi trong nhật ký của gói.</details>

## Tình huống 2 · Nửa đêm trang khuyến mãi đổi giá

> 📩 **07:50, chị Thu (phòng kinh doanh) nhắn:**
> "Em ơi khách kéo tới đòi giảm 90%! Chị chỉ duyệt 10% thôi. Có ai vào sửa trang web của mình lúc đêm. Bạn Tuấn mặt xanh lè, bạn ấy khai tối qua *có thử* sửa trang nhưng bảo không phải bạn ấy. Em tìm ra ai giúp chị, mà đừng đổ oan cho người ta nha."

**Hiện trường:** `~/lab/c7-th/th2/`. `web/` là trang đang chạy, `baseline.sha256` là mã hash lúc trang còn đúng, `ban-sach/` là bản sao sạch, `audit.txt` là nhật ký giám sát đã dịch giờ, `passwd` là danh sách tài khoản của máy chủ.

**Bạn cần giao lại:**

1. File đã bị đổi, ghi vào `answers/th2-file-bi-doi.txt` (đường dẫn như trong baseline, dạng `web/...`, một dòng).
2. Trang web trở lại đúng như bản gốc, toàn bộ.
3. **Tên** tài khoản thật sự đã sửa file đó, ghi vào `answers/th2-tai-khoan.txt` (một dòng).

<details><summary>🆘 Bí quá thì mở</summary>Mỗi sự kiện trong nhật ký gồm hai dòng có cùng số hiệu: một dòng nói ai làm, một dòng nói làm với file nào. Có người thử mà không được, có người làm được. Và khi ai đó mượn quyền root, vẫn còn một dấu vết cho biết ban đầu họ đăng nhập bằng tên gì.</details>

## Tình huống 3 · Trình duyệt của khách la làng

> 📩 **11:15, bạn Hà (thu ngân) nhắn:**
> "Khách vào `www.antam.lab` thì trình duyệt hiện cảnh báo đỏ lòm, không ai dám đặt hàng. Bạn Tuấn nói chứng chỉ vừa thay hôm qua, *ghi rõ ràng là www.antam.lab mà*. Trong kho còn mấy cái chứng chỉ nữa, tụi em không biết cái nào xài được. Anh Minh còn dặn là nghe nói có cái giả trong đó!"

**Hiện trường:** `~/lab/c7-th/th3/`. `dich-vu/` là chứng chỉ và khoá mà trang web đang dùng, `kho/` có 4 chứng chỉ (đều cấp cho cùng một khoá), `ca-cong-ty.pem` là CA thật của công ty.

**Bạn cần giao lại:**

1. Vì sao chứng chỉ đang dùng bị từ chối, ghi vào `answers/th3-ly-do.txt` đúng **một** trong bốn từ: `sai-ten`, `het-han`, `ca-la`, `sai-khoa`.
2. Chép chứng chỉ đúng từ `kho/` đè lên `th3/dich-vu/cert.pem`.
3. Tên file chứng chỉ giả danh trong `kho/`: tên miền thì đúng, nhưng không phải do CA thật của công ty ký. Ghi vào `answers/th3-gia-danh.txt` (chỉ tên file).

<details><summary>🆘 Bí quá thì mở</summary>Một chứng chỉ có tới hai chỗ ghi tên, và trình duyệt ngày nay chỉ tin một chỗ. Còn chuyện thật giả: ai cũng có thể tự viết tên công ty bạn vào mục người cấp. Chữ ký thì không viết bừa được, nên hãy kiểm chữ ký.</details>

## Viết báo cáo (không chấm điểm)

Với mỗi tình huống, viết 3 dòng vào `answers/bao-cao.md`:

1. Chuyện gì xảy ra
2. Bạn đã làm gì
3. Làm sao để không lặp lại

Xong có thể nhờ AI đọc và góp ý.

## Chấm điểm

```bash
bash lab.sh check
```

## Dọn dẹp

```bash
bash lab.sh reset
```
