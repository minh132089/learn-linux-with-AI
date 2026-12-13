# Lab c6-b4 · Tường lửa với iptables

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-06-bash-va-hardening/bai-04-tuong-lua/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c6-b4`

> Tình huống: trên máy của bạn có một dịch vụ báo cáo nội bộ chạy ở cổng `18640`. Chỉ máy "tin cậy" có địa chỉ `127.0.0.2` được dùng nó. Hãy chặn mọi kết nối khác bằng iptables, kiểm chứng kết quả và lưu bộ rule lại.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c6-b4
bash lab.sh setup
```

- Lệnh setup bật một web server nhỏ chỉ lắng nghe trên `127.0.0.1:18640`. Thử ngay: `curl http://127.0.0.1:18640/`.
- Môi trường lab nằm ở `~/lab/c6-b4`.
- Câu trả lời dạng chữ ghi vào `~/lab/c6-b4/answers/`, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c6-b4/answers/q1.txt
```

> 🔐 **Cần sudo**: mọi lệnh `iptables` đều cần quyền root vì chúng thay đổi tường lửa của kernel. `lab.sh check` cũng dùng sudo để đọc rule, còn `lab.sh reset` dùng sudo để gỡ rule của lab.
>
> 🏷️ **Quy ước của lab**: mọi rule bạn thêm phải có nhãn `-m comment --comment lab-c6b4`. Nhờ nhãn này, `reset` gỡ đúng rule của lab mà không đụng vào rule khác của máy.

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

### Nhiệm vụ 1: Xem hiện trạng

Liệt kê rule của chuỗi `INPUT`. Ghi **policy mặc định** của chuỗi `INPUT` (ví dụ `ACCEPT` hay `DROP`) vào `q1.txt`.

<details><summary>💡 Gợi ý</summary><code>sudo iptables -L INPUT -n --line-numbers</code>. Dòng đầu tiên có dạng <code>Chain INPUT (policy ...)</code>.</details>

### Nhiệm vụ 2: Chặn cổng 18640

Thêm rule **DROP** mọi kết nối TCP tới cổng `18640` trên chuỗi `INPUT`, kèm nhãn `lab-c6b4`. Sau đó kiểm chứng: lệnh dưới đây phải **hết giờ** (timeout) thay vì trả về trang web.

```bash
curl --max-time 3 http://127.0.0.1:18640/ ; echo "mã thoát curl: $?"
```

<details><summary>💡 Gợi ý 1</summary>Cấu trúc: <code>sudo iptables -A INPUT -p tcp --dport CỔNG -m comment --comment lab-c6b4 -j HÀNH-ĐỘNG</code></details>
<details><summary>💡 Gợi ý 2</summary>curl hết giờ trả mã thoát <code>28</code>. Đó là dấu hiệu của <code>DROP</code>: gói tin bị vứt bỏ, không ai trả lời.</details>

### Nhiệm vụ 3: Cho phép máy tin cậy

Thêm rule **ACCEPT** cho kết nối TCP tới cổng `18640` **chỉ từ IP nguồn `127.0.0.2`**, kèm nhãn `lab-c6b4`. Rule này phải có tác dụng, tức là phải đứng **trên** rule DROP.

Kiểm chứng: kết nối từ `127.0.0.2` vào được, kết nối thường vẫn bị chặn.

```bash
curl --max-time 3 --interface 127.0.0.2 http://127.0.0.1:18640/   # phải thấy nội dung trang
curl --max-time 3 http://127.0.0.1:18640/                         # vẫn hết giờ
```

> 💡 `--interface 127.0.0.2` bắt curl dùng địa chỉ nguồn `127.0.0.2`. Mọi địa chỉ `127.x.x.x` đều thuộc card loopback, nên ta giả lập được "một máy khác" ngay trên máy mình.

<details><summary>💡 Gợi ý 1</summary>Dùng <code>-s 127.0.0.2</code> để khớp IP nguồn. Nếu bạn dùng <code>-A</code>, rule sẽ nằm dưới DROP và không bao giờ được xét tới.</details>
<details><summary>💡 Gợi ý 2</summary><code>sudo iptables -I INPUT -s 127.0.0.2 -p tcp --dport 18640 -m comment --comment lab-c6b4 -j ACCEPT</code>. Nếu lỡ thêm bằng <code>-A</code>, xoá nó bằng <code>-D</code> rồi thêm lại bằng <code>-I</code>.</details>

### Nhiệm vụ 4: Số thứ tự rule

Liệt kê lại chuỗi `INPUT` có số thứ tự. Ghi **số thứ tự (num) của rule DROP** cổng 18640 vào `q2.txt`.

<details><summary>💡 Gợi ý</summary><code>sudo iptables -L INPUT -n --line-numbers</code>, nhìn cột <code>num</code> ở dòng có <code>DROP</code> và <code>dpt:18640</code>.</details>

### Nhiệm vụ 5: Lưu bộ rule

Xuất toàn bộ rule hiện tại ra file `~/lab/c6-b4/rules.v4`.

<details><summary>💡 Gợi ý</summary><code>sudo iptables-save &gt; ~/lab/c6-b4/rules.v4</code>. Dấu <code>&gt;</code> do shell của bạn xử lý, nên file thuộc về user của bạn dù lệnh chạy bằng sudo.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Chạy `nmap -p 18640 127.0.0.1` khi có rule DROP: kết quả là gì?
2. Đổi rule DROP thành REJECT (xoá rule cũ, thêm rule mới **vẫn kèm nhãn** `lab-c6b4`), chạy lại curl và nmap. Khác gì?
3. Thêm `-v` vào lệnh liệt kê (`sudo iptables -L INPUT -n -v`) và quan sát cột `pkts` tăng lên mỗi khi bạn curl.
4. Xem rule ở tầng nftables: `sudo nft list ruleset | grep -B2 -A2 lab-c6b4`.

## Chấm điểm

```bash
bash lab.sh check
```

Lab có 8 mục chấm. Lệnh sẽ hỏi mật khẩu sudo để đọc rule. Mục nào ✗ thì đọc gợi ý, sửa rồi chấm lại, bao nhiêu lần cũng được.

## Dọn dẹp

```bash
bash lab.sh reset
```

Lệnh này (cần sudo) gỡ **mọi** rule có nhãn `lab-c6b4` trong `INPUT` và `OUTPUT`, tắt web server và xoá `~/lab/c6-b4`. Kiểm tra lại: `sudo iptables -S | grep lab-c6b4` không còn gì.

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c6-b4`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.

🎉 Đây là bài học cuối của Course 6. Tiếp theo, làm [🧪 bài kiểm tra tổng hợp Course 6](../c6-kt/lab.md) (đạt từ 80% là qua), ghi điểm vào Excel, rồi mở Claude Code tại `D:\learn linux` và gõ `/danh-gia-course 6`.
