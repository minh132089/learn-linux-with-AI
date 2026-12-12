# Bài 3 · curl và wget với dịch vụ web

> **Course 5: Mạng trên Linux cho pentest** · Mã bài: `c5-b3` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Hiểu một request/response HTTP gồm những gì: method, đường dẫn, header, body, mã trạng thái.
- Dùng `curl` để xem header, gửi form/JSON, đổi User-Agent, dùng cookie và token, theo redirect.
- Dùng `wget` và `curl -o` để tải file.
- Biết vì sao `robots.txt` và "chỉ cho app di động truy cập" **không phải** là cơ chế bảo mật.

## 🛡️ Vì sao quan trọng với cybersecurity

Phần lớn mục tiêu pentest ngày nay là **web và API**. Trước khi dùng Burp Suite hay công cụ tự động, bạn cần hiểu HTTP ở mức thô, và `curl` là cách nhanh nhất để làm điều đó. Header `Server` lộ phiên bản phần mềm (để tra lỗ hổng). `robots.txt` hay chỉ ra đúng chỗ admin muốn giấu. Một API kiểm tra quyền bằng `User-Agent` thì ai cũng giả được. Biết gửi token, cookie, JSON bằng tay giúp bạn tự kiểm thử xác thực, và cũng là cách blue team tái hiện một request đáng ngờ tìm thấy trong log.

## 📘 Lý thuyết

### 1. HTTP trong 1 phút

Client gửi **request**:

```text
GET /index.html HTTP/1.1          ← method + đường dẫn + phiên bản
Host: 127.0.0.1:8080              ← header
User-Agent: curl/8.11.1
Accept: */*
                                  ← dòng trống: hết header
```

Server trả **response**:

```text
HTTP/1.1 200 OK                   ← mã trạng thái
Server: nginx/1.18.0              ← header (lộ phần mềm + phiên bản!)
Content-Type: text/html
Set-Cookie: session=abc123        ← server yêu cầu client lưu cookie

<html>...</html>                  ← body
```

| Method | Dùng để |
|---|---|
| `GET` | Lấy dữ liệu |
| `POST` | Gửi dữ liệu (form đăng nhập, upload) |
| `HEAD` | Như GET nhưng chỉ lấy header |
| `PUT` / `DELETE` | Sửa / xoá tài nguyên (hay gặp ở API) |

| Mã | Ý nghĩa |
|---|---|
| `200` | OK |
| `301` / `302` | Chuyển hướng, xem header `Location` |
| `401` | Chưa xác thực (thiếu hoặc sai token, mật khẩu) |
| `403` | Bị cấm (đã biết bạn là ai nhưng không cho phép) |
| `404` | Không tìm thấy |
| `405` | Sai method (ví dụ GET vào chỗ chỉ nhận POST) |
| `500` | Lỗi phía server |

### 2. Xem header

```bash
curl http://127.0.0.1:8080/           # chỉ body
curl -I http://127.0.0.1:8080/        # chỉ header (gửi HEAD)
curl -i http://127.0.0.1:8080/        # header + body
curl -v http://127.0.0.1:8080/        # chi tiết: dòng '>' là request, '<' là response
curl -s ... | head                    # -s: tắt thanh tiến trình
```

```text
$ curl -I http://127.0.0.1:8080/
HTTP/1.0 200 OK
Server: nginx/1.18.0
Content-Type: text/html; charset=utf-8
```

### 3. Gửi dữ liệu: form và JSON

```bash
# Form (giống trình duyệt submit form). -d tự chuyển sang POST
curl -d "username=alice&password=123" http://127.0.0.1:8080/login

# JSON: phải khai báo Content-Type
curl -H "Content-Type: application/json" \
     -d '{"username":"alice","password":"123"}' \
     http://127.0.0.1:8080/api/login

# Chỉ định method rõ ràng
curl -X DELETE http://127.0.0.1:8080/api/item/5
```

### 4. Header tuỳ ý, User-Agent, token

```bash
curl -A "Mozilla/5.0" http://...                    # đổi User-Agent
curl -H "Authorization: Bearer eyJhbGci..." http://...   # gửi token
curl -H "X-Forwarded-For: 10.0.0.1" http://...      # header bất kỳ
```

> 💡 Mọi header đều do **client tự khai**. Server tin vào `User-Agent` hay `X-Forwarded-For` để phân quyền là lỗi thiết kế.

### 5. Cookie

```bash
curl -c cookies.txt -d "user=a&pass=b" http://.../login   # -c: LƯU cookie server gửi
curl -b cookies.txt http://.../profile                    # -b: GỬI cookie đã lưu
curl -b "session=abc123" http://.../profile               # gửi cookie viết tay
```

### 6. Redirect và tải file

```bash
curl -L http://.../old-page               # -L: tự đi theo 301/302 tới trang cuối
curl -o bao-cao.txt http://.../report.txt # lưu với tên tự chọn
curl -O http://.../report.txt             # lưu với tên gốc
wget http://.../report.txt                # tải về thư mục hiện tại
wget -O ~/bao-cao.txt http://.../report.txt
wget -P ~/downloads http://.../report.txt # -P: chọn thư mục lưu
```

### 7. `robots.txt`: tấm bản đồ admin để lại

```bash
curl http://127.0.0.1:8080/robots.txt
```

```text
User-agent: *
Disallow: /backup-cu/
```

`robots.txt` chỉ là **lời đề nghị** cho Google đừng lập chỉ mục. Nó không chặn ai cả, và đôi khi chỉ thẳng tới thư mục nhạy cảm. Pentester luôn đọc file này đầu tiên.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `curl -I` | Chỉ header | `curl -I http://host/` |
| `curl -i` / `-v` | Header + body / chi tiết request | `curl -v http://host/` |
| `curl -d` | Gửi POST form | `curl -d "a=1&b=2" URL` |
| `curl -H` | Thêm header | `curl -H "Authorization: Bearer T" URL` |
| `curl -A` | Đổi User-Agent | `curl -A "Mobile" URL` |
| `curl -c` / `-b` | Lưu / gửi cookie | `curl -b cookies.txt URL` |
| `curl -L` | Theo redirect | `curl -L URL` |
| `curl -o` | Lưu ra file | `curl -o f.txt URL` |
| `wget` | Tải file | `wget -P ~/dl URL` |

## ⚠️ Lỗi hay gặp

- **Quên dấu nháy quanh URL hoặc dữ liệu có `&`**: shell hiểu `&` là "chạy nền". Luôn bọc trong nháy: `curl -d "a=1&b=2" ...`.
- **Gửi JSON mà quên `Content-Type`**: server tưởng là form, đọc sai dữ liệu.
- **JSON trong nháy kép** như `-d "{"user":"a"}"`: dấu nháy bị shell nuốt mất. Dùng nháy đơn bên ngoài: `-d '{"user":"a"}'`.
- **`curl -I` trả kết quả khác `curl`**: một số server xử lý HEAD khác GET. Muốn chắc thì dùng `curl -i`.
- **Thấy 301/302 mà không thấy nội dung**: thêm `-L`.

## ✅ Tự kiểm tra nhanh

1. Khác nhau giữa `curl -I` và `curl -i`?
   <details><summary>Đáp án</summary><code>-I</code> gửi request HEAD và chỉ hiện header. <code>-i</code> gửi request bình thường và hiện cả header lẫn body.</details>
2. Mã 401 và 403 khác nhau thế nào?
   <details><summary>Đáp án</summary>401: chưa xác thực (thiếu hoặc sai thông tin đăng nhập). 403: đã biết bạn là ai nhưng không cho phép.</details>
3. Một API chỉ trả dữ liệu nếu `User-Agent` là app di động của công ty. Đây có phải bảo mật không?
   <details><summary>Đáp án</summary>Không. <code>User-Agent</code> do client tự khai, chỉ cần <code>curl -A "..."</code> là giả được.</details>
4. Làm sao đăng nhập rồi dùng lại phiên đăng nhập ở request sau?
   <details><summary>Đáp án</summary><code>curl -c cookies.txt</code> khi đăng nhập để lưu cookie, rồi <code>curl -b cookies.txt</code> ở request sau. Hoặc gửi token bằng <code>-H "Authorization: Bearer ..."</code>.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 11 – Giao thức không an toàn (HTTP), Secure Cookies; Lesson 13 – HTTP Methods
- LabEx: *Inspecting Web Services with curl in Kali*, *Inspect a Training Web Service*
- `man curl`, `man wget`
- Danh sách mã trạng thái HTTP: <https://developer.mozilla.org/en-US/docs/Web/HTTP/Status>

---

➡️ **Tiếp theo:** làm [KALI-LAB/c5-b3/lab.md](../../KALI-LAB/c5-b3/lab.md) (trên Kali: `cd ~/learn-linux/c5-b3`)
