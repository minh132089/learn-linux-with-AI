# Bài 4 · ACL standard

> **Course 5: Dịch vụ IP & ACL** · Mã bài: `c5-b4` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Tính **wildcard mask** cho mạng, dải địa chỉ, một máy (`host`) và mọi máy (`any`).
- Viết ACL standard, hiểu **thứ tự dòng** (khớp dòng đầu tiên là dừng) và **deny ngầm** ở cuối.
- Áp ACL lên cổng đúng **chiều** (`in`/`out`) và đúng **chỗ** (standard: gần đích).
- Khoá đường quản trị: chỉ phòng IT được SSH vào router, bằng `access-class` trên `line vty`.
- Đọc `show access-lists` với bộ đếm match để chứng minh ACL đang chạy.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

ACL (Access Control List) là **tường lửa không trạng thái** đầu tiên mà mọi kỹ sư mạng viết: chặn phòng này vào phòng kia, chỉ cho vài máy quản trị thiết bị. Trong một cuộc kiểm tra bảo mật, câu hỏi kinh điển là "ai SSH được vào router?": câu trả lời đúng là một danh sách ngắn, có ACL bảo vệ, chứ không phải "cả công ty". Cùng logic "danh sách luật, khớp từ trên xuống, cuối cùng chặn hết" có ở AWS Network ACL, iptables, nftables (Course 6). Học kỹ ở đây là đọc được mọi tường lửa sau này.

- CCNA mục 5.6 (cấu hình và kiểm tra access control list). Câu hỏi wildcard và vị trí đặt ACL rất hay ra.

## 📘 Lý thuyết

### 1. ACL làm việc thế nào

Một ACL là danh sách dòng `permit`/`deny`. Router so gói với từng dòng **từ trên xuống**:

```text
gói tới ──► dòng 10 khớp? ──có──► làm theo (permit/deny), DỪNG
              │ không
              ▼
            dòng 20 khớp? ──có──► làm theo, DỪNG
              │ không
              ▼
            ... hết danh sách ──► DENY (deny ngầm, không hiện ra)
```

Hệ quả:

- **Thứ tự quan trọng**: dòng cụ thể phải đứng **trước** dòng chung.
- ACL chỉ có `deny` mà không có `permit` nào = chặn **tất cả**.
- Gói **do chính router tạo ra** không bị ACL chiều `out` lọc.

### 2. Wildcard mask

Giống ở OSPF (c4-b3): bit **0 = phải khớp**, bit **1 = bỏ qua**. Với mạng liền khối: `wildcard = 255.255.255.255 − mask`.

| Muốn khớp | Viết | Nghĩa |
|---|---|---|
| Mạng `10.10.20.0/24` | `10.10.20.0 0.0.0.255` | 3 octet đầu phải khớp |
| Mạng `10.10.30.0/26` | `10.10.30.0 0.0.0.63` | 10.10.30.0 → .63 |
| Một máy `10.10.30.5` | `host 10.10.30.5` hoặc `10.10.30.5 0.0.0.0` | Đúng một IP |
| Mọi địa chỉ | `any` hoặc `0.0.0.0 255.255.255.255` | Tất cả |
| `10.10.0.0` → `10.10.255.255` | `10.10.0.0 0.0.255.255` | Mọi VLAN của trụ sở |

Kiểm tra nhanh một địa chỉ có khớp không: ở mỗi octet có wildcard 0, số phải **giống hệt**; octet có wildcard 255 thì số nào cũng được; octet lẻ (63, 15...) thì xét theo block size.

### 3. ACL standard: chỉ nhìn IP nguồn

ACL standard đánh số **1–99** (và 1300–1999), chỉ so **địa chỉ nguồn**:

```text
R-HQ(config)# access-list 10 remark Chan Kinh doanh vao Ke toan
R-HQ(config)# access-list 10 deny   10.10.20.0 0.0.0.255
R-HQ(config)# access-list 10 permit any
```

- `remark`: ghi chú (không dấu), ai đọc sau cũng hiểu vì sao có ACL này.
- Thiếu `permit any` ở cuối: chặn luôn mọi phòng khác, vì deny ngầm.

Có tên (named) cũng được, dễ đọc hơn:

```text
R-HQ(config)# ip access-list standard CHAN-KD-VAO-KT
R-HQ(config-std-nacl)# deny 10.10.20.0 0.0.0.255
R-HQ(config-std-nacl)# permit any
```

### 4. Áp lên cổng: chiều và chỗ

```text
R-HQ(config)# interface g0/1.10
R-HQ(config-subif)# ip access-group 10 out
```

- **`in`**: lọc gói **đi vào** router qua cổng này (trước khi tra bảng định tuyến).
- **`out`**: lọc gói **đi ra** cổng này (sau khi đã định tuyến).
- Mỗi cổng, mỗi chiều, mỗi giao thức (IPv4/IPv6): **một** ACL. Gõ ACL thứ hai cùng chiều sẽ thay ACL cũ.

**Đặt ở đâu?** ACL standard chỉ biết nguồn, không biết đích. Đặt **gần nguồn** thì chặn nguồn đó đi **mọi nơi**:

```text
Muốn: Kinh doanh (VLAN 20) không vào Ke toan (VLAN 10), vẫn vào máy chủ, Internet.

Sai:  G0/1.20 in   → Kinh doanh mất luôn máy chủ, Internet (chặn quá tay)
Đúng: G0/1.10 out  → chỉ gói đi VÀO mạng Ke toan bị xét
```

Quy tắc CCNA: **standard gần đích, extended gần nguồn** (c5-b5).

### 5. Khoá đường quản trị VTY

ACL trên cổng không bảo vệ được router khỏi SSH tới **mọi** địa chỉ của nó (router có nhiều IP). Cách đúng: gắn ACL vào chính `line vty`:

```text
R-HQ(config)# access-list 5 remark Chi phong IT duoc SSH
R-HQ(config)# access-list 5 permit 10.10.30.0 0.0.0.255
R-HQ(config)# line vty 0 4
R-HQ(config-line)# access-class 5 in
```

- `access-class` (trên line) khác `access-group` (trên cổng). Gõ nhầm là lỗi rất hay gặp.
- Đi kèm SSH đã học ở c3-b1: `ip domain-name`, `crypto key generate rsa`, `username ... secret ...`, `transport input ssh`, `login local`.
- Mọi máy ngoài IT thử SSH sẽ bị từ chối ngay, kể cả khi biết mật khẩu.
- Nếu router có `line vty 5 15`, áp ACL cho cả dải đó.

### 6. Kiểm tra

```text
R-HQ# show access-lists
Standard IP access list 5
    10 permit 10.10.30.0 0.0.0.255 (2 match(es))
Standard IP access list 10
    10 deny 10.10.20.0 0.0.0.255 (8 match(es))
    20 permit any (12 match(es))

R-HQ# show ip interface g0/1.10
  ...
  Outgoing access list is 10
  Inbound  access list is not set
```

- Số trong ngoặc là số gói **đã khớp** dòng đó: bằng chứng ACL đang làm việc.
- Mỗi dòng có **số thứ tự** (10, 20...). Bài c5-b5 dùng nó để chèn và xoá từng dòng.
- `show running-config | include access` xem nhanh ACL nằm ở đâu.

Từ PC bị chặn, ping hiện `Reply from 10.10.20.1: Destination host unreachable.`: router báo "bị cấm" (administratively prohibited).

### 7. Sửa ACL số kiểu cũ

ACL đánh số kiểu `access-list 10 ...` mà gõ `no access-list 10 deny ...` thì **xoá cả ACL**, không chỉ một dòng. An toàn hơn: gỡ ACL khỏi cổng trước (`no ip access-group 10 out`), sửa, rồi gắn lại; hoặc dùng named ACL và sửa theo số dòng (c5-b5).

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Chế độ | Tác dụng |
|---|---|---|
| `access-list <1-99> permit\|deny <nguồn> <wildcard>` | config | Thêm dòng ACL standard |
| `access-list <số> remark <chữ>` | config | Ghi chú |
| `ip access-list standard <tên>` | config | ACL standard có tên |
| `ip access-group <số\|tên> in\|out` | interface | Áp ACL lên cổng |
| `access-class <số\|tên> in` | line vty | Giới hạn ai được vào VTY |
| `show access-lists` | `#` | Các dòng và số match |
| `show ip interface <cổng>` | `#` | ACL nào đang áp, chiều nào |

## ⚠️ Lỗi hay gặp

- **Quên `permit any`** ở cuối: chặn tất cả vì deny ngầm.
- **Viết mask thay cho wildcard** (`10.10.20.0 255.255.255.0`): khớp sai hoàn toàn.
- **Đặt standard gần nguồn**: chặn quá tay.
- **Áp sai chiều**: `in` thay vì `out` (hoặc ngược lại), ACL không bao giờ thấy gói cần chặn.
- **Dùng `ip access-group` trên `line vty`**, hay `access-class` trên cổng: IOS báo lỗi hoặc không có tác dụng.
- **Khoá chính mình**: áp ACL VTY khi đang SSH từ máy không có trong danh sách. Luôn thử từ console trước.

## ✅ Tự kiểm tra nhanh

1. Wildcard cho `172.16.1.64/27`? Cho đúng một máy `10.10.30.5`?
2. ACL: `permit any` rồi mới `deny 10.10.20.0 0.0.0.255`. Kinh doanh có bị chặn không?
3. ACL chỉ có một dòng `deny host 10.10.20.11`, áp `out` trên G0/1.10. Ai vào được Kế toán?
4. Vì sao ACL standard nên đặt gần đích?
5. Lệnh nào giới hạn SSH vào router theo IP nguồn?

<details><summary>Đáp án</summary>

1. `172.16.1.64 0.0.0.31`; `host 10.10.30.5` (hay `10.10.30.5 0.0.0.0`).
2. Không: mọi gói khớp `permit any` ở dòng đầu, dòng deny không bao giờ được xét.
3. Không ai: deny ngầm chặn mọi thứ còn lại.
4. Vì nó chỉ biết nguồn; đặt gần nguồn sẽ chặn nguồn đó tới mọi nơi.
5. `access-class <ACL> in` dưới `line vty`.

</details>

## 🔗 Tham khảo thêm

- LabEx: *AWS VPC › Network ACL* (khái niệm): NACL cũng là danh sách luật đánh số, không trạng thái, có deny ngầm.
- CCNA 200-301: mục 5.6.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
