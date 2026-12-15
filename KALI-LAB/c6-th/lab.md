# Lab c6-th · Tình huống Course 6

> 🎭 Bạn vào vai quản trị viên của cửa hàng máy tính **An Tâm**. Ba người cùng gây ra ba vụ "tự động hoá" để đời. Đọc tin nhắn, tự tìm nguyên nhân, tự chọn lệnh. Chạy lab trên Kali tại `~/learn-linux/c6-th`

## Luật chơi

- Làm sau khi xong Course 6 và bài kiểm tra tổng hợp cuối course.
- Không mở lại bài học; chỉ được dùng `man` hoặc `--help` để tra lệnh.
- Thời gian khoảng 60–75 phút. Đạt khi được từ 80% (8/9 câu).
- Không mở `lab.sh` khi đang làm bài.
- Tình huống 3 chỉ sửa **bản sao**. Đừng áp dụng lên tường lửa hay SSH thật của máy bạn.

## Chuẩn bị

```bash
cd ~/learn-linux/c6-th
bash lab.sh setup
```

## Tình huống 1 · Kịch bản dọn rác ăn nhầm hợp đồng

> 📩 **08:30, bạn Tuấn (thực tập sinh) nhắn:**
> "Anh/chị ơi em toang rồi! Em viết `don-rac.sh` để xoá file `.tam` trong kho, chạy hai tuần nay ổn lắm. Tối qua chị kế toán lưu một file nháp, sáng nay file danh sách hợp đồng bốc hơi. Mà em thề là script em chỉ xoá file đuôi `.tam` thôi! Em có nhật ký những gì nó đã xoá đây ạ."

**Hiện trường:** `~/lab/c6-th/th1/`. Có sẵn thư mục `kho-thu/` để bạn chạy thử, hỏng thì `setup` lại.

**Bạn cần giao lại:**

1. Tên file bị xoá oan theo nhật ký (một file không hề có đuôi `.tam`), ghi vào `answers/th1-bi-xoa.txt` (chỉ tên file, bỏ phần thư mục).
2. Số thứ tự của dòng gây lỗi trong `don-rac.sh`, ghi vào `answers/th1-dong-loi.txt` (chỉ một con số). Ghi trước khi sửa.
3. Sửa ngay trong `th1/don-rac.sh` để nó chỉ xoá đúng file `.tam`, với mọi kiểu tên file. Script sẽ được thử với một thư mục khác.

<details><summary>🆘 Bí quá thì mở</summary>Hãy chạy thử trong kho thử và nhìn xem cái gì biến mất, cái gì còn lại. Để ý tên của file nháp có gì đặc biệt. Với shell, một cái tên có thể bị hiểu thành nhiều cái tên.</details>

## Tình huống 2 · Năm mươi máy, một cái đầu

> 📩 **10:15, anh Minh (trưởng nhóm IT) nhắn:**
> "Mỗi sáng anh phải dò mắt 50 dòng xem máy nào sắp đầy ổ đĩa. Hoa hết cả mắt. Em viết cho anh một script, sau này anh cho hệ thống giám sát gọi nó luôn, nên phải đúng từng chữ theo quy ước nhé."

**Hiện trường:** `~/lab/c6-th/th2/` (có `danh-sach.txt` mẫu: mỗi dòng là tên máy và phần trăm ổ đĩa đã dùng)

**Bạn cần giao lại:** script `th2/kiem-tra.sh`, chạy bằng `bash kiem-tra.sh DUONG_DAN_FILE`. Script sẽ được thử với các danh sách khác.

1. Với mỗi máy, in đúng một dòng `ten-may TRANG-THAI`, giữ thứ tự như trong file. Dưới 80 là `OK`, từ 80 tới 89 là `CANH-BAO`, từ 90 trở lên là `NGUY-HIEM`. Không in thêm gì khác.
2. Bỏ qua dòng trống và dòng bắt đầu bằng `#`.
3. Mã thoát: `0` nếu không máy nào `NGUY-HIEM`; `1` nếu có ít nhất một máy `NGUY-HIEM`; `2` nếu gọi thiếu tham số hoặc file không tồn tại (thông báo lỗi in ra luồng lỗi).

Ví dụ, với file có hai dòng `ke-toan 45` và `kho 93`, script in:

```text
ke-toan OK
kho NGUY-HIEM
```

và thoát với mã `1`.

<details><summary>🆘 Bí quá thì mở</summary>Chia nhỏ: trước hết đọc và in lại được từng dòng, rồi mới tách hai cột, rồi mới so sánh. Mã thoát phải đợi xem hết danh sách mới biết, nên cần một biến ghi nhớ. Các con số ranh giới là chỗ dễ sai nhất.</details>

## Tình huống 3 · Khoá cửa xong mới nhớ mình đang đứng ngoài

> 📩 **16:45, anh Minh (trưởng nhóm IT) nhắn:**
> "Anh vừa siết bảo mật máy chủ web theo yêu cầu của sếp. Siết xong thì chính anh cũng không SSH vào được, ngồi ngay trong mạng quản trị mà cứ treo. Chắc sai ở tường lửa. Mà khoan, hồi anh tạm tắt tường lửa thì nó lại báo từ chối đăng nhập, nên anh nghi là sai cả hai chỗ. Anh gửi em bộ rule, cấu hình SSH và bản yêu cầu."

**Hiện trường:** `~/lab/c6-th/th3/` (`rules.v4`, `sshd_config`, `yeu-cau.txt`)

**Bạn cần giao lại:**

1. Rule khiến người trong mạng quản trị bị chặn SSH, ghi nguyên văn cả dòng vào `answers/th3-rule-sai.txt`. Ghi trước khi sửa.
2. Sửa `rules.v4` để đúng các yêu cầu 1, 2, 3. Giữ policy mặc định, rule cho `lo` và rule cho kết nối đã có sẵn.
3. Sửa `sshd_config` để đúng các yêu cầu 4, 5, 6. Giữ nguyên cổng.

<details><summary>🆘 Bí quá thì mở</summary>Đóng vai một gói tin đi từ mạng quản trị: đọc từng rule từ trên xuống, gặp cái nào khớp thì dừng lại ở đó. Với SSH, hỏi hai câu: vào bằng cách nào khi mọi cách đều bị tắt, và tên người được phép có viết đúng từng chữ không.</details>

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
