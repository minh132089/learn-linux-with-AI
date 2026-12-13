# Course 5 · Ôn tập và kiểm tra tổng hợp

Trang này giúp bạn nhìn lại cả Course 5 trên một trang trước khi làm bài lab kiểm tra. Đọc lướt bản đồ kiến thức, tự trả lời các câu hỏi, chỗ nào chưa chắc thì mở lại đúng bài đó. Bài kiểm tra đặt bạn vào vai quản trị viên rà soát một máy chủ ứng dụng trước ngày chạy thật.

## 🗺️ Bản đồ kiến thức

### c5-b1 · Cấu hình mạng và DNS

| Lệnh | Dùng để làm gì |
|---|---|
| `ip -br a` | Mỗi interface một dòng: tên, trạng thái, IP |
| `ip -4 a show <iface>` | IPv4 của một interface (dạng `IP/số`) |
| `ip route show default` | Default route: gateway sau `via`, interface sau `dev` |
| `cat /etc/hosts` | Tên miền khai báo tay; dòng `#` không có hiệu lực |
| `getent hosts <tên>` | Phân giải theo đúng thứ tự hệ thống: hosts trước, DNS sau |
| `dig <tên>` | Hỏi DNS; xem `ANSWER SECTION`: tên, TTL, lớp, loại, giá trị |

⚠️ Lỗi hay gặp: dùng `dig` để kiểm tra tên vừa thêm vào `/etc/hosts`. `dig` chỉ hỏi DNS, không đọc file hosts.

### c5-b2 · Cổng và kết nối mạng

| Lệnh | Dùng để làm gì |
|---|---|
| `ss -tlnp` | Cổng TCP đang nghe, kèm tên và PID tiến trình |
| `lsof -i :<cổng>` | Ai đang dùng một cổng, chạy bằng user nào |
| `ps -p <PID> -o pid,user,args` | Dòng lệnh đầy đủ của tiến trình |
| `ls -l /proc/<PID>/cwd` | Thư mục làm việc của tiến trình |
| `ls -l /proc/<PID>/exe` | File chương trình thật đang chạy |
| `kill <PID>` | Xin tiến trình dừng lịch sự (SIGTERM) |

⚠️ Lỗi hay gặp: thấy cột Process ghi `python3` là dừng lại. Tên đó không nói gì; phải xem dòng lệnh đầy đủ của PID.

### c5-b3 · curl và wget

| Lệnh | Dùng để làm gì |
|---|---|
| `curl -I` / `curl -i` | Chỉ header / header kèm body |
| `curl -v` | Xem cả request (`>`) lẫn response (`<`) |
| `curl -H "Tên: giá trị"` | Thêm header bất kỳ, kể cả `Host:` |
| `curl -d "a=1&b=2"` | Gửi form bằng POST |
| `curl -c f.txt` / `-b f.txt` | Lưu cookie server gửi / gửi lại cookie đã lưu |
| `curl -L` | Đi theo chuyển hướng 301/302 tới trang cuối |
| `wget -P <thư mục> <URL>` | Tải file vào thư mục chọn |

⚠️ Lỗi hay gặp: quên bọc dữ liệu có dấu `&` trong nháy. Shell hiểu `&` là "chạy nền" và cắt mất nửa sau.

## ✅ Tự hỏi mình trước khi làm

1. Dòng `default via 10.0.2.2 dev eth0 proto dhcp` cho bạn biết hai điều gì?
   <details><summary>Đáp án</summary>Gateway là <code>10.0.2.2</code>, và gói ra ngoài đi qua interface <code>eth0</code>.</details>
2. Trong `dig`, dòng `www.x.lab. 3600 IN CNAME web.x.lab.` nghĩa là gì?
   <details><summary>Đáp án</summary><code>www.x.lab</code> là bí danh của <code>web.x.lab</code>. Bản ghi này được cache tối đa 3600 giây. Muốn biết IP phải xem tiếp bản ghi A của <code>web.x.lab</code>.</details>
3. Dòng `# 127.0.0.1 old.x.lab` trong `/etc/hosts` có tác dụng không?
   <details><summary>Đáp án</summary>Không. Dòng bắt đầu bằng <code>#</code> là ghi chú.</details>
4. `ss -tlnp` cho thấy ba cổng đều do `python3` giữ. Làm sao biết cổng nào chạy script nào?
   <details><summary>Đáp án</summary>Lấy PID ở cột Process, rồi xem dòng lệnh đầy đủ: <code>ps -p &lt;PID&gt; -o args</code> hoặc <code>/proc/&lt;PID&gt;/cmdline</code>.</details>
5. Dòng lệnh của một tiến trình không ghi thư mục nào. Làm sao biết nó đang làm việc trong thư mục nào?
   <details><summary>Đáp án</summary><code>ls -l /proc/&lt;PID&gt;/cwd</code> (hoặc <code>readlink</code>). Đó là symlink tới thư mục làm việc.</details>
6. Một máy chủ web phục vụ nhiều tên miền trên cùng IP và cổng. Nó phân biệt bằng gì? Thử từng tên bằng curl thế nào khi chưa có DNS?
   <details><summary>Đáp án</summary>Bằng header <code>Host</code> trong request. Gửi tới IP và tự khai tên: <code>curl -H "Host: ten.mien" http://127.0.0.1:&lt;cổng&gt;/</code>.</details>
7. Đăng nhập trả về `Set-Cookie: phien=...`. Làm sao để request sau "nhớ" phiên đó?
   <details><summary>Đáp án</summary>Lưu bằng <code>curl -c cookies.txt</code> khi đăng nhập, rồi gửi lại bằng <code>curl -b cookies.txt</code>.</details>
8. Một URL trả mã 302. Làm sao biết nó chuyển đi đâu, và cách đi thẳng tới trang cuối?
   <details><summary>Đáp án</summary>Xem header <code>Location</code> bằng <code>curl -I</code> hoặc <code>-v</code>. Dùng <code>curl -L</code> để tự đi theo tới trang cuối.</details>

## 🧪 Bài lab kiểm tra

Làm bài: [KALI-LAB/c5-kt/lab.md](../../KALI-LAB/c5-kt/lab.md) (trên Kali: `cd ~/learn-linux/c5-kt`).

- Lần đầu làm **không mở lại bài học**, chỉ dùng `man` và `--help`.
- Đạt từ **80%** là qua Course 5. Mục ✗ có ghi mã bài, ví dụ `[c5-b2]`: đó là bài cần ôn lại.
