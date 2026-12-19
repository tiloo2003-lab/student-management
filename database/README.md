# Bộ dữ liệu bàn giao

[Quay lại README](../README.md) · [Vận hành Alwaysdata](../ALWAYSDATA.md)

Chọn **một** phương án theo mục đích sử dụng.

| Mục đích | Tệp hoặc lệnh | Phạm vi |
|---|---|---|
| Dựng bản demo giống mốc 19.51 | [demo.sql](demo.sql) | Chỉ nhập một lần vào database MySQL **mới, trống, trên máy local**. Tệp chứa cả cấu trúc lẫn dữ liệu. |
| Thử bộ mẫu ban đầu | [schema.sql](schema.sql) rồi [seed.sql](seed.sql) | Chỉ dùng trên máy thử nghiệm biệt lập. Hai tệp chọn sẵn `student_management`. Có lệnh xóa bảng và làm trống dữ liệu. Bộ này có 90 tài khoản và 150 đăng ký ban đầu. |
| Bảo trì bản đang chạy | `php artisan portal:upgrade` | Sau khi sao lưu và duyệt đợt cập nhật, chỉ bổ sung cấu trúc còn thiếu. Giữ nguyên dữ liệu. |

Không nhập bất kỳ tệp SQL nào ở đây vào Alwaysdata đang chạy. Không ghép các bộ dữ liệu với nhau. Muốn khôi phục hệ thống, dùng bản sao lưu riêng của chính hệ thống đó.

## Dựng lại trên máy local

1. Chuẩn bị MySQL 8.0.16 trở lên và một tài khoản local có quyền trên database thử nghiệm. Ví dụ sau dùng `portal_local`. Thay tên tài khoản nếu cần.
2. Từ thư mục gốc dự án, chạy lệnh tạo database. **Dừng nếu có lỗi hoặc tên đã tồn tại.** Chọn tên mới thay vì dùng lại database cũ. Giữ cùng tên trong các bước tiếp theo.

   ```bash
   mysql -h 127.0.0.1 -u portal_local -p -e "CREATE DATABASE student_portal_demo_local CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci"
   ```

3. Nhập bằng một kết nối mới. Lệnh yêu cầu nhập mật khẩu MySQL của máy local.

   ```bash
   mysql -h 127.0.0.1 -u portal_local -p --default-character-set=utf8mb4 student_portal_demo_local -e "source database/demo.sql"
   ```

   Có thể dùng phpMyAdmin trên máy local. Chọn database trống vừa tạo, vào **Import**, chọn `demo.sql` và bảng mã UTF-8. Nếu có lỗi giữa chừng, dừng để xem lỗi đầu tiên. MySQL có thể đã tạo một số bảng dù quá trình nhập chưa hoàn tất.

4. Trỏ `backend/.env` đến đúng database local và làm tiếp phần [chạy ứng dụng](../README.md#run-locally) của README. Tệp đã bao gồm các bảng và cột của phiên bản này. Không cần nạp thêm dữ liệu mẫu.

## Mốc đối chiếu ngày 18/12/2026

Bộ SQL được tạo từ tệp xuất dữ liệu giả lập ở bước 19.41, đối chiếu với kết quả đến bước 19.51. Tổng cộng có 20 bảng và 2.132 dòng dữ liệu.

| Nhóm | Số lượng |
|---|---|
| Tài khoản | 97, gồm 5 quản trị viên, 25 giảng viên và 67 sinh viên |
| Đào tạo | 20 khoa, 22 lớp, 35 môn, 20 học kỳ và 34 lớp học phần |
| Kết quả | 174 đăng ký, 174 bản ghi điểm, trong đó 131 bản ghi có điểm cuối kỳ |
| Điểm danh | 1.308 lượt trong 215 cặp lớp học phần và ngày học khác nhau |
| Trạng thái | 1.096 có mặt, 45 đi trễ, 45 có phép, 122 vắng |
| Xét cấm thi | 28 bản ghi xử lý trong nhật ký, 0 trường hợp còn điểm cuối kỳ cần xem xét |
| Nội dung | 21 danh mục, 23 bài viết, 2 lượt thích theo tài khoản, 37 bình luận, 24 thông báo, 21 liên hệ |

Học kỳ hiện hành của bộ mẫu kéo dài từ **05/09/2026 đến hết 15/01/2027** theo `Asia/Ho_Chi_Minh`. Chức năng đăng ký phụ thuộc ngày thực tế. Giảng viên cũng chịu giới hạn sửa điểm và điểm danh sau khi học kỳ kết thúc. Khi thuyết trình ngoài thời gian này, vẫn có thể xem lịch sử và báo cáo.

## Dữ liệu đã xử lý

- Giữ email và mật khẩu `password` cho đúng [ba tài khoản demo](../README.md#live-demo). Bản sao dùng giá trị băm bcrypt mới cho cả 97 tài khoản. Các tài khoản còn lại dùng mật khẩu ngẫu nhiên riêng, không lưu mật khẩu gốc.
- Bỏ số điện thoại, địa chỉ, ngày sinh và mã ghi nhớ đăng nhập. Thay tên và email người gửi liên hệ bằng dữ liệu mẫu. Hai bảng token đăng nhập và đặt lại mật khẩu để trống.
- Giữ nguyên quan hệ học vụ và lịch sử xét cấm thi. Ảnh minh họa bài viết nằm trong [backend/public/uploads/posts](../backend/public/uploads/posts).
- Tệp dùng UTF-8, xuống dòng LF. Không có lệnh chọn database, tạo database, xóa bảng hoặc tắt kiểm tra khóa ngoại.

SHA-256 của `demo.sql` tại thời điểm bàn giao là `c8f8532d9008f1373938f0fcf5574635068524fae66fea05c5fa2f9edc6ba4a0`. Kiểm tra từ thư mục gốc bằng `Get-FileHash database/demo.sql -Algorithm SHA256` trong PowerShell hoặc `sha256sum database/demo.sql` trên Linux.

## Đối chiếu sau khi nhập local

Chỉ chạy truy vấn dưới đây khi đã chọn đúng database **local** vừa nhập và trước khi thử đăng nhập.

```sql
SELECT
  (SELECT COUNT(*) FROM users) AS accounts,
  (SELECT COUNT(*) FROM enrollments) AS registrations,
  (SELECT COUNT(*) FROM grades) AS grade_rows,
  (SELECT COUNT(*) FROM attendances) AS attendance_marks,
  (SELECT COUNT(DISTINCT course_id, date) FROM attendances) AS class_sessions,
  (SELECT COUNT(*) FROM activity_log WHERE action = 'Exam ban review') AS reviews;
```

Kết quả mong đợi theo thứ tự là `97 / 174 / 174 / 1308 / 215 / 28`. Đăng nhập Admin và mở **Activity log** để kiểm tra danh sách cần xem xét trống. Chạy `php artisan portal:check` tại `backend/` để kiểm tra quy tắc học vụ.

Ở bước 19.53, việc kiểm tra tệp chỉ phân tích văn bản, quan hệ và số lượng bản ghi. Việc nhập thật vào MySQL trống và đăng nhập lại từ bản cài mới được dành cho lần nghiệm thu riêng.
