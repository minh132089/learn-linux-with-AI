# Bài 2 · Vòng lặp, hàm và tự động hoá recon

> **Course 6: Bash scripting & hardening** · Mã bài: `c6-b2` · ⏱ ~2,5 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Lặp qua danh sách, dãy số và từng dòng của file bằng `for` và `while read`.
- Viết hàm có tham số, biến `local`, giá trị trả về qua mã thoát hoặc `echo`.
- Dùng mảng để giữ danh sách IP, cổng, kết quả.
- Kiểm tra cổng TCP chỉ bằng Bash (`/dev/tcp`) kèm `timeout`, rồi gom kết quả thành báo cáo.

## 🛡️ Vì sao quan trọng với cybersecurity

Trinh sát (recon) là lặp đi lặp lại: thử từng IP, từng cổng, từng tên miền con. Vòng lặp và hàm giúp bạn biến danh sách mục tiêu thành kết quả có cấu trúc chỉ với vài dòng. Trên thực tế bạn sẽ dùng `nmap` vì nó nhanh và chính xác hơn. Nhưng trên một máy đã xâm nhập, thường không có `nmap`, và một vòng lặp Bash với `/dev/tcp` có thể cứu bạn. Blue team cũng dùng đúng kỹ thuật này để kiểm tra định kỳ xem có cổng lạ nào mở trên máy chủ của mình không.

> ⚖️ Chỉ quét máy của bạn hoặc hệ thống bạn **được phép bằng văn bản**. Quét mạng của người khác khi chưa được phép là vi phạm pháp luật. Lab này chỉ dùng `127.0.0.1`.

## 📘 Lý thuyết

### 1. Vòng lặp `for`

```bash
for cong in 22 80 443; do            # lặp qua danh sách
  echo "Kiểm tra cổng $cong"
done

for i in {1..5}; do echo "10.0.0.$i"; done     # dãy số bằng brace expansion

for (( i = 1; i <= 3; i++ )); do echo "Lượt $i"; done   # kiểu C

for f in /var/log/*.log; do echo "Log: $f"; done        # lặp qua file
```

### 2. Đọc file từng dòng với `while read`

```bash
while IFS= read -r dong; do
  echo "Đọc được: $dong"
done < danh-sach.txt
```

- `-r` giữ nguyên dấu `\` trong dòng.
- `IFS=` giữ nguyên khoảng trắng đầu/cuối dòng (bỏ đi nếu bạn **muốn** cắt khoảng trắng).
- `< danh-sach.txt` đặt **sau** `done`: cả vòng lặp đọc từ file.

Bỏ qua dòng trống và dòng chú thích:

```bash
while read -r dong; do
  [[ -z "$dong" || "$dong" == \#* ]] && continue   # dòng trống hoặc bắt đầu bằng #
  echo "Xử lý: $dong"
done < danh-sach.txt
```

`continue` bỏ qua phần còn lại của lượt lặp hiện tại; `break` thoát hẳn vòng lặp.

### 3. Hàm

```bash
chao() {
  local ten="$1"          # local: biến chỉ tồn tại trong hàm
  echo "Xin chào $ten"
}

la_so() {
  [[ "$1" =~ ^[0-9]+$ ]]  # mã thoát của dòng cuối là mã thoát của hàm
}

chao "Kali"
if la_so "8080"; then echo "Là số"; fi
```

- Gọi hàm như gọi lệnh, **không có ngoặc**: `chao "Kali"`.
- Tham số của hàm cũng là `$1`, `$2`... (khác với tham số của script).
- `return N` trả **mã thoát** (0–255), không trả chuỗi. Muốn trả dữ liệu thì `echo` rồi bắt bằng `$(...)`.

### 4. Mảng

```bash
CONG=(22 80 443 8080)
echo "${CONG[0]}"         # 22: phần tử đầu tiên
echo "${#CONG[@]}"        # 4: số phần tử
for c in "${CONG[@]}"; do echo "$c"; done
CONG+=(3306)              # thêm phần tử
```

### 5. Kiểm tra cổng bằng `/dev/tcp`

Bash có tính năng đặc biệt: mở `/dev/tcp/HOST/PORT` sẽ tạo kết nối TCP. Kết nối thành công nghĩa là cổng **mở**.

```bash
if timeout 1 bash -c "</dev/tcp/127.0.0.1/22" 2>/dev/null; then
  echo "22 open"
else
  echo "22 closed"
fi
```

- `timeout 1` dừng lệnh sau 1 giây, tránh treo khi cổng bị tường lửa chặn (DROP).
- `2>/dev/null` giấu thông báo lỗi "Connection refused".
- `/dev/tcp` là tính năng **của Bash**, không phải file thật: `ls /dev/tcp` sẽ báo không tồn tại.

Ghép lại thành một script quét nhỏ:

```bash
#!/usr/bin/env bash
kiem_tra() {
  local host="$1" port="$2"
  if timeout 1 bash -c "</dev/tcp/$host/$port" 2>/dev/null; then
    echo "$port open"
  else
    echo "$port closed"
  fi
}

for p in 22 80 443; do
  kiem_tra 127.0.0.1 "$p"
done
```

Output mẫu:

```text
22 closed
80 open
443 closed
```

### 6. Lưu kết quả với `tee`

```bash
./quet.sh | tee ket-qua.txt          # vừa hiện lên màn hình, vừa ghi file
./quet.sh | grep ' open$'            # chỉ lấy cổng mở
```

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `for x in ...; do ...; done` | Lặp qua danh sách | `for p in 22 80; do ...; done` |
| `{1..254}` | Sinh dãy số | `echo 10.0.0.{1..3}` |
| `while read -r` | Đọc từng dòng | `while read -r l; do ...; done < f` |
| `continue` / `break` | Bỏ lượt / thoát vòng lặp | `[[ -z "$l" ]] && continue` |
| `ten() { ...; }` | Định nghĩa hàm | `kiem_tra() { ...; }` |
| `local` | Biến trong hàm | `local port="$1"` |
| `ARR=(...)` | Mảng | `"${ARR[@]}"` |
| `/dev/tcp/H/P` | Kết nối TCP bằng Bash | `bash -c "</dev/tcp/127.0.0.1/80"` |
| `timeout N` | Giới hạn thời gian chạy | `timeout 1 lệnh` |
| `tee` | Ghi file và in màn hình | `... \| tee out.txt` |

## ⚠️ Lỗi hay gặp

- **Script đứng im rất lâu**: thiếu `timeout`, gặp cổng bị chặn kiểu DROP nên phải chờ hết thời gian kết nối mặc định.
- **Vòng lặp xử lý cả dòng chú thích**: quên `continue` cho dòng bắt đầu bằng `#` và dòng trống.
- **Biến trong vòng lặp `cat file | while ...` mất giá trị sau vòng lặp**: vòng lặp sau pipe chạy trong subshell. Dùng `while ...; done < file` thay vì `cat file | while`.
- **Viết `kiem_tra()` khi gọi hàm**: gọi hàm không có ngoặc, viết `kiem_tra 127.0.0.1 80`.
- **Hàm "trả về" chuỗi bằng `return`**: `return` chỉ nhận số 0–255. Dùng `echo` và `$(...)`.

## ✅ Tự kiểm tra nhanh

1. `for i in {1..3}; do echo $i; done` in ra gì?
   <details><summary>Đáp án</summary>Ba dòng: <code>1</code>, <code>2</code>, <code>3</code>.</details>
2. Vì sao nên đặt `< file` sau `done` thay vì `cat file | while ...`?
   <details><summary>Đáp án</summary>Với pipe, vòng lặp chạy trong subshell nên biến thay đổi bên trong bị mất sau vòng lặp. <code>done &lt; file</code> chạy trong shell hiện tại.</details>
3. Vì sao cần `timeout` khi kiểm tra cổng bằng `/dev/tcp`?
   <details><summary>Đáp án</summary>Cổng bị tường lửa DROP không trả lời, kết nối sẽ chờ rất lâu. <code>timeout</code> cắt sau một khoảng ngắn.</details>
4. Trong hàm, `$1` là tham số của script hay của hàm?
   <details><summary>Đáp án</summary>Của <b>hàm</b>. Muốn dùng tham số của script trong hàm thì truyền vào: <code>ham "$1"</code>.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 14 – Automation & Orchestration
- LabEx: *Build a Linux System Monitor Using Bash*
- `man bash` (mục *Looping Constructs*, *Shell Function Definitions*, *Arrays*)
- `help read`, `help for`

---

➡️ **Tiếp theo:** làm [KALI-LAB/c6-b2/lab.md](../../KALI-LAB/c6-b2/lab.md) (trên Kali: `cd ~/learn-linux/c6-b2`)
