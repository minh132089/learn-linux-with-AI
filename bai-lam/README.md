# Bài làm của bạn

Mỗi lab một thư mục con, đặt đúng mã bài:

```text
bai-lam/
├── c1-b1/
│   ├── mang.pkt          ← file Packet Tracer của bạn (nên lưu)
│   ├── so-do.png         ← ảnh chụp sơ đồ
│   ├── ping.txt          ← output lệnh (copy từ cửa sổ CLI / Command Prompt)
│   ├── cau-hoi.md        ← trả lời câu hỏi lý thuyết
│   └── KET-QUA.md        ← Antigravity ghi kết quả chấm vào đây
└── c1-b2/ ...
```

Tên file cần nộp ghi ở mục **📤 Nộp bài** cuối mỗi `lab.md`.

## Mẹo lấy bằng chứng

- **Output CLI** (router, switch): trong tab *CLI* của Packet Tracer, bôi đen phần output rồi `Ctrl+C`, dán vào file `.txt` bằng Notepad. Output dài có `--More--` thì gõ `terminal length 0` ở chế độ `#` trước khi chạy lệnh `show`.
- **Output PC**: tab *Desktop › Command Prompt* cũng bôi đen và copy được.
- **Ảnh chụp**: `Win + Shift + S` để chụp một vùng, dán vào Paint rồi lưu `.png`. Chụp đủ rõ để đọc được chữ.
- **Kali**: chạy lệnh rồi lưu thẳng ra file, ví dụ `ip -br a > kali-ip.txt`, sau đó chép file sang Windows (thư mục chia sẻ, USB...), hoặc copy chữ trong terminal dán vào Notepad.

> Thư mục này chỉ có `README.md` trên GitHub. Bài làm của bạn (`bai-lam/c*/`) nằm trong `.gitignore`, không bị đưa lên.
