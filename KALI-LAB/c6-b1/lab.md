# Lab c6-b1 · Bash cơ bản: biến, điều kiện, tham số

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-06-bash-va-hardening/bai-01-bash-co-ban/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c6-b1`

> Tình huống: nhóm pentest hay phải kiểm tra nhanh một đường dẫn trên máy mục tiêu: có tồn tại không, là file hay thư mục, quyền bao nhiêu. Trưởng nhóm muốn bạn viết một script nhỏ làm việc đó. Mã thoát phải rõ ràng để các script khác gọi lại được.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c6-b1
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c6-b1`. Thư mục `~/lab/c6-b1/test/` chứa sẵn file và thư mục mẫu để bạn thử script.
- Script bạn viết phải nằm đúng chỗ: `~/lab/c6-b1/thong-tin-file.sh`.
- Câu trả lời dạng chữ ghi vào `~/lab/c6-b1/answers/`, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c6-b1/answers/q1.txt
```

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

### Nhiệm vụ 1: Mã thoát

Chạy `ls /khong-co-thu-muc-nay`, rồi xem **mã thoát** của nó. Ghi con số đó vào `q1.txt`.

<details><summary>💡 Gợi ý</summary>Ngay sau lệnh <code>ls</code>, chạy <code>echo $?</code>. Phải chạy <b>ngay</b> sau, vì <code>$?</code> luôn là mã của lệnh vừa chạy.</details>

### Nhiệm vụ 2: Tạo khung script

Tạo file `~/lab/c6-b1/thong-tin-file.sh` với dòng đầu là shebang Bash, rồi cấp **quyền thực thi** cho nó.

<details><summary>💡 Gợi ý 1</summary>Dùng <code>nano ~/lab/c6-b1/thong-tin-file.sh</code>. Dòng 1: <code>#!/usr/bin/env bash</code>. Lưu bằng <code>Ctrl+O</code>, thoát bằng <code>Ctrl+X</code>.</details>
<details><summary>💡 Gợi ý 2</summary><code>chmod +x ~/lab/c6-b1/thong-tin-file.sh</code>, kiểm tra lại bằng <code>ls -l</code>: cột quyền phải có chữ <code>x</code>.</details>

### Nhiệm vụ 3: Viết logic phân loại

Script nhận **một đối số** là đường dẫn và phải xử lý đúng 4 tình huống:

| Tình huống | In ra (ví dụ) | Mã thoát |
|---|---|---|
| Không có đối số nào | `Cách dùng: thong-tin-file.sh <đường-dẫn>` | `3` |
| Đường dẫn không tồn tại | `KHONG TON TAI: /duong/dan` | `1` |
| Là thư mục | `THU MUC: /duong/dan` | `2` |
| Là file | `FILE: /duong/dan (quyen 640)` | `0` |

Phần chữ in ra bạn được tự chọn, nhưng **mã thoát phải đúng bảng**, và với file thì phải in **quyền dạng số** (như `640`).

Thử script của bạn:

```bash
cd ~/lab/c6-b1
./thong-tin-file.sh ; echo "mã: $?"
./thong-tin-file.sh test/khong-co ; echo "mã: $?"
./thong-tin-file.sh test/thu-muc-mau ; echo "mã: $?"
./thong-tin-file.sh test/muc-tieu.conf ; echo "mã: $?"
```

<details><summary>💡 Gợi ý 1</summary>Kiểm tra thiếu đối số bằng <code>if [[ $# -eq 0 ]]; then ... exit 3; fi</code>. Sau đó dùng <code>if / elif / else</code> với <code>-e</code>, <code>-d</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Quyền dạng số: <code>stat -c '%a' "$1"</code>. Lưu vào biến: <code>QUYEN="$(stat -c '%a' "$1")"</code>.</details>

### Nhiệm vụ 4: Tên file có dấu cách

Trong `test/` có file tên `bao cao.txt` (có dấu cách). Script của bạn phải xử lý đúng file này:

```bash
./thong-tin-file.sh "test/bao cao.txt" ; echo "mã: $?"
```

Nếu script báo "không tồn tại" hoặc lỗi lạ, nghĩa là bạn đang quên ngoặc kép ở đâu đó.

<details><summary>💡 Gợi ý</summary>Tìm mọi chỗ viết <code>$1</code> hoặc <code>$BIEN</code> trần trong script và đổi thành <code>"$1"</code>, <code>"$BIEN"</code>.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Thêm tuỳ chọn `-h` / `--help` bằng `case` để in hướng dẫn và thoát mã 0.
2. Cho script nhận **nhiều** đường dẫn cùng lúc (`"$@"`) và in thông tin từng cái.
3. Với file, in thêm chủ sở hữu (`stat -c '%U'`) và cảnh báo nếu file **ai cũng ghi được**.
4. Cài `shellcheck` và chạy `shellcheck ~/lab/c6-b1/thong-tin-file.sh`. Sửa hết cảnh báo.

## Chấm điểm

```bash
bash lab.sh check
```

Lab có 8 mục chấm. Mục nào ✗ thì đọc gợi ý, sửa script rồi chấm lại, bao nhiêu lần cũng được.

## Dọn dẹp

```bash
bash lab.sh reset
```

> 💡 Nên chép script ra chỗ khác trước khi reset nếu muốn giữ làm "thư viện" riêng, ví dụ `cp ~/lab/c6-b1/thong-tin-file.sh ~/scripts/`.

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c6-b1`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.
