# Lab c5-b5 · Nmap và tcpdump trên localhost

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-05-mang-tren-linux/bai-05-nmap-tcpdump/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c5-b5`

> Tình huống: lab dựng một "máy chủ" giả lập ngay trên `127.0.0.1` với vài dịch vụ trong dải cổng **18550–18560**. Bạn có quyền kiểm thử đầy đủ trên dải này. Nhiệm vụ: quét, nhận diện dịch vụ và phiên bản, lưu bằng chứng, rồi nghe lén đường truyền để chứng minh một agent nội bộ đang gửi **API key** không mã hoá.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c5-b5
bash lab.sh setup
```

- Phạm vi được phép: **chỉ `127.0.0.1`, cổng 18550–18560**. Không quét gì khác.
- Lab cần `nmap` và `tcpdump` (Kali có sẵn). `tcpdump` cần `sudo`.
- Mỗi câu trả lời ghi vào **một file** trong `~/lab/c5-b5/answers/`, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c5-b5/answers/q1.txt
```

> ⚠️ Đừng mở `lab.sh` hay các file trong `.srv/` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

### Nhiệm vụ 1: Cổng nào đang mở?

Quét TCP các cổng **18550–18560** của `127.0.0.1`. Ghi **các cổng đang mở** vào `q1.txt` (mỗi cổng một dòng hoặc cách nhau bằng dấu cách).

<details><summary>💡 Gợi ý</summary><code>nmap -sT -p 18550-18560 127.0.0.1</code></details>

### Nhiệm vụ 2: Quét phiên bản và lưu bằng chứng

Chạy lại lệnh quét có **dò phiên bản dịch vụ**, lưu kết quả dạng normal vào đúng file `~/lab/c5-b5/scan.txt`.

<details><summary>💡 Gợi ý 1</summary>Thêm <code>-sV</code> để dò phiên bản, <code>-oN &lt;file&gt;</code> để lưu.</details>
<details><summary>💡 Gợi ý 2</summary><code>nmap -sV -p 18550-18560 127.0.0.1 -oN ~/lab/c5-b5/scan.txt</code>. Dò phiên bản mất khoảng 10–30 giây.</details>

### Nhiệm vụ 3: Dịch vụ web viết bằng gì?

Dịch vụ HTTP ở cổng **18550** chạy trên Python. Ghi **phiên bản Python** (ví dụ `3.11.2`) vào `q3.txt`.

<details><summary>💡 Gợi ý 1</summary>Xem cột <code>VERSION</code> của cổng 18550 trong <code>scan.txt</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Hoặc tự xem banner HTTP: <code>curl -I http://127.0.0.1:18550/</code>, dòng <code>Server:</code>.</details>

### Nhiệm vụ 4: Dịch vụ ở cổng 18551

Cổng **18551** tự nhận là phần mềm gì, phiên bản nào? Ghi **tên phần mềm và phiên bản** (ví dụ `OpenSSH 9.0p1`) vào `q4.txt`.

<details><summary>💡 Gợi ý</summary>Cột <code>VERSION</code> trong <code>scan.txt</code>. Hoặc đọc banner thô: <code>nc -nv 127.0.0.1 18551</code>.</details>

### Nhiệm vụ 5: Dịch vụ ở cổng 18552

Tương tự, ghi **tên phần mềm và phiên bản** của dịch vụ ở cổng **18552** vào `q5.txt`.

<details><summary>💡 Gợi ý</summary>Đây là một dịch vụ FTP. Banner FTP bắt đầu bằng mã <code>220</code>.</details>

### Nhiệm vụ 6: Bắt gói tin của agent nội bộ

Có một agent cứ khoảng 4 giây gửi báo cáo tới API ở cổng **18553** qua HTTP. Hãy bắt traffic của cổng đó trên interface loopback và ghi ra đúng file `~/lab/c5-b5/capture.pcap`. Bắt khoảng **10–15 giây** rồi `Ctrl+C`.

<details><summary>💡 Gợi ý 1</summary>Traffic tới 127.0.0.1 đi qua interface <code>lo</code>. Lọc bằng <code>'tcp port 18553'</code>, ghi file bằng <code>-w</code>.</details>
<details><summary>💡 Gợi ý 2</summary><code>sudo tcpdump -i lo -n -Z "$USER" -w ~/lab/c5-b5/capture.pcap 'tcp port 18553'</code></details>

### Nhiệm vụ 7: API key bị lộ

Đọc lại file `capture.pcap` dưới dạng chữ, tìm header chứa **API key** mà agent gửi đi và ghi giá trị (dạng `FLAG{...}`) vào `q7.txt`.

<details><summary>💡 Gợi ý 1</summary>Đọc file bằng <code>tcpdump -r</code>, thêm <code>-A</code> để thấy nội dung.</details>
<details><summary>💡 Gợi ý 2</summary><code>tcpdump -r ~/lab/c5-b5/capture.pcap -n -A | grep -i api-key</code></details>

## 🏆 Thử thách thêm (không chấm điểm)

1. So sánh thời gian quét của `nmap -sT` và `sudo nmap -sS` trên cùng dải cổng.
2. Tra cứu (chỉ **đọc**, không chạy exploit): `searchsploit vsftpd 2.3.4` và `searchsploit openssh 7.2`. Vì sao các phiên bản này nổi tiếng?
3. Mở `capture.pcap` bằng Wireshark (`wireshark ~/lab/c5-b5/capture.pcap`), chuột phải một gói → *Follow → TCP Stream*.
4. Thử `nmap -sV -p 18550-18560 127.0.0.1 -oX scan.xml` và mở file XML xem cấu trúc.
5. Nhìn banner ở cổng 18551: đây là banner **giả**. Từ góc nhìn blue team, giả banner có lợi và có hại gì?

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc gợi ý, sửa file câu trả lời rồi chấm lại, bao nhiêu lần cũng được.

## Dọn dẹp

```bash
bash lab.sh reset
```

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c5-b5`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.

🎉 Đây là bài học cuối của Course 5. Tiếp theo, làm [🧪 bài kiểm tra tổng hợp Course 5](../c5-kt/lab.md) (đạt từ 80% là qua), ghi điểm vào Excel, rồi mở Claude Code tại `D:\learn linux` và gõ `/danh-gia-course 5`.
