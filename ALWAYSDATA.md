# Vận hành demo trên Alwaysdata và Vercel

**Mốc 19.51 đã hoàn tất.** [Giao diện Vercel](https://student-management-kohl-zeta.vercel.app/login) đã dùng được với Laravel và MySQL trên Alwaysdata. Kết quả đã ghi nhận là `ALL CHECKS PASSED` ở bước 19.50 và `3/3 UI CHECKS PASSED` ở bước 19.51. Không cần thực hiện lại các bước triển khai cho mốc này.

Các bước dưới đây dành cho **lần bảo trì tiếp theo đã được phê duyệt**. Người quản trị tự thực hiện qua tài khoản hosting của mình. Xem thêm [danh sách kiểm tra trước khi đồng bộ Git](docs/RELEASE.md).

## 1. Sao lưu trước khi thay đổi

1. Trong [trang quản trị Alwaysdata](https://admin.alwaysdata.com/), mở **Web → Sites**. Tìm `tungstudentdemo.alwaysdata.net` và kiểm tra thư mục web trỏ đến `public/` của đúng bản Laravel. Qua SSH, vào thư mục cha chứa `artisan`. Dùng `pwd` và `ls artisan composer.lock .env` để đối chiếu. Ghi lại đường dẫn đang phục vụ.
2. Trong **Databases → MySQL**, kiểm tra tên database đang dùng với `DB_DATABASE` trong cấu hình hiện tại. Nếu có nhiều bản demo, chọn đúng bản đang hoạt động. Giữ các thông tin kết nối trong hồ sơ quản trị riêng.
3. Trong khung giờ bảo trì, tạm dừng các tác vụ ghi và đưa Laravel vào chế độ bảo trì. Lưu mã, cấu hình và ảnh ngoài thư mục web. Đảm bảo ổ đĩa đủ chỗ và dừng ngay nếu có lỗi.

   ```bash
   umask 077
   BACKUP="$HOME/student-backup-$(date +%Y%m%d-%H%M%S)"
   mkdir "$BACKUP"
   printf '%s\n' "$BACKUP"
   php artisan down
   cp .env "$BACKUP/env.before"
   tar -czf "$BACKUP/uploads.tar.gz" public/uploads
   tar --exclude='./vendor' --exclude='./storage' --exclude='./.env*' --exclude='./public/uploads' --exclude='./bootstrap/cache' --exclude='./.git' -czf "$BACKUP/backend.tar.gz" .
   ```

   Nếu thư mục thuộc một bản Git, lưu thêm `git rev-parse HEAD > "$BACKUP/commit.txt"`. Giữ bản sao các khóa và dữ liệu cần thiết trong `storage/` theo cấu hình của hệ thống. Lưu trữ bản sao ngoài hosting ở nơi có kiểm soát truy cập.

4. Vào [phpMyAdmin của Alwaysdata](https://phpmyadmin.alwaysdata.com/) bằng tài khoản MySQL. Chọn database ở cột trái, mở **Export → Custom**, chọn tất cả bảng, định dạng **SQL**, xuất cả **Structure and data** và lưu thành tệp. Bỏ tùy chọn tạo hoặc chọn database nếu có. Tải tệp `.sql` về thư mục riêng trên máy cá nhân.
5. Kiểm tra tệp có nội dung, có cả `CREATE TABLE` và `INSERT INTO` cho các bảng chính. Đối chiếu số dòng với hệ thống tại thời điểm sao lưu. Bộ mẫu trong Git chỉ dùng để cài local. Nếu chưa có bản sao hợp lệ, dừng đợt cập nhật và dùng `php artisan up` để mở lại bản cũ khi an toàn.

## 2. Cập nhật mã Laravel

Kiểm tra `php -v` và `composer --version`. Cần PHP 8.3 trở lên và Composer 2. Phiên bản PHP của website và CLI đều phải đáp ứng yêu cầu của `composer.lock`.

- **Máy chủ dùng Git**. Kiểm tra `git status --short --branch`, `git remote -v` và mã commit đã phê duyệt. Chỉ khi đang ở nhánh `main` sạch, đúng kho và đúng bản cần phát hành, chạy `git pull --ff-only origin main` rồi đối chiếu `git log -1 --oneline`. Dừng nếu có thay đổi cục bộ hoặc lệch phiên bản.
- **Máy chủ dùng gói mã**. Chuẩn bị thư mục phát hành mới từ đúng bản `backend/` đã duyệt. Bảo toàn `.env`, ảnh, các tệp lưu trữ lâu dài và quyền ghi của `storage/`, `bootstrap/cache/`. Không chép cấu hình máy cá nhân hoặc thư mục `vendor/` lên máy chủ. Giữ nguyên thư mục cũ cho đến khi kiểm tra xong.

Tại thư mục chứa `artisan` của bản cần chạy, cài đúng các phụ thuộc đã khóa.

```bash
composer install --no-dev --prefer-dist --optimize-autoloader --no-interaction
composer check-platform-reqs --no-dev
```

## 3. Đối chiếu .env hiện có

Giữ nguyên `APP_KEY`, kết nối `DB_*`, thông tin SMTP và khóa sao lưu. Không tạo lại khóa. Sửa từng dòng và tránh khóa trùng.

```dotenv
APP_ENV=staging
APP_DEBUG=false
APP_URL=https://tungstudentdemo.alwaysdata.net
FRONTEND_URL=https://student-management-kohl-zeta.vercel.app
SCHOOL_TIMEZONE=Asia/Ho_Chi_Minh
DEMO_MODE=true
DEMO_ALLOW_RESET=false
```

- `APP_ENV=production` chặn tài khoản `@school.test`. Giữ `staging` cho bản demo. [Cấu hình CORS](backend/config/cors.php) chỉ cho phép origin Vercel nêu trên khi chạy staging.
- Nếu dùng tệp cho session và cache, giữ `SESSION_DRIVER=file` và `CACHE_STORE=file`. Có thể dùng `QUEUE_CONNECTION=sync` khi không có worker. Chỉ bật `BACKUP_DAILY` sau khi đã cấu hình nơi lưu, khóa và lịch chạy.
- Không chạy `schema.sql`, `seed.sql`, `demo.sql`, `demo:reset`, `demo:populate` hay `migrate:fresh` trên demo hiện tại.

## 4. Nâng cấp cấu trúc và kiểm tra

```bash
php artisan config:clear
php artisan route:clear
php artisan view:clear
php artisan env
```

Chỉ tiếp tục sau khi xác nhận môi trường là **staging** và kết nối trỏ đúng database vừa sao lưu. Dừng khi có lỗi.

```bash
php artisan portal:upgrade && php artisan portal:check && php artisan config:cache
```

`portal:upgrade` là lệnh duy nhất dùng để bổ sung bảng và cột còn thiếu. Lệnh hiện tại xử lý lượt thích theo tài khoản, nhật ký, đặt lại mật khẩu, phiên bản điểm và điểm danh, thông tin lớp và tín chỉ khi đăng ký. Giữ nguyên dữ liệu, email và mật khẩu. Chờ `Portal checks passed.` và kiểm tra các route.

```bash
php artisan route:list --path=api/activity
php artisan route:list --path=api/grade-review
php artisan route:list --path=api/teacher/courses
```

Nếu dùng thư mục phát hành mới, chỉ chuyển web root sang thư mục `public/` tương ứng khi các kiểm tra trên đã đạt. Chạy `php artisan up` tại bản đang phục vụ, rồi xác nhận API.

## 5. Kiểm tra API và giao diện

Dùng SSH gọi thẳng API, không gửi token. `38` là ID lớp `DEMO-19-1` trong bộ mẫu. Thay ID nếu phiên bản đang kiểm tra dùng lớp khác.

```bash
API=https://tungstudentdemo.alwaysdata.net/api
for path in activity grade-review teacher/courses/38/history
do
  curl -sS -H 'Accept: application/json' -w "\n$path  HTTP %{http_code}  %{content_type}\n" "$API/$path"
done
```

Cả ba yêu cầu phải trả **HTTP 401** và **JSON**. Nếu gặp 404, kiểm tra web root, mã và cache route. Nếu nhận HTML với mã 200 qua Vercel, kiểm tra thứ tự rewrites và địa chỉ API trong bản build. Lỗi 503 có thể do chế độ bảo trì. Khi gặp 500, xem log Laravel và quyền ghi, giữ `APP_DEBUG=false`.

```bash
curl -sSi -X OPTIONS "$API/login" \
  -H 'Origin: https://student-management-kohl-zeta.vercel.app' \
  -H 'Access-Control-Request-Method: POST' \
  -H 'Access-Control-Request-Headers: content-type'
```

Giá trị `Access-Control-Allow-Origin` phải đúng `https://student-management-kohl-zeta.vercel.app`. Origin khác không được nhận giá trị cho phép khớp với nó. Không dùng ký tự đại diện.

Trước khi phát hành frontend, xem lại [cấu hình Vercel và phiên bản mã](docs/RELEASE.md). Sau khi backend đạt yêu cầu, thử [ba tài khoản demo](README.md#live-demo) trên bản giao diện tương thích. Mỗi vai trò cần mở đúng Workspace, kiểm tra chức năng chính, tải lại và đăng xuất. Đăng nhập tạo phiên và token nên chỉ thực hiện khi được phép kiểm thử.

## 6. Khôi phục nếu có lỗi

1. Tạm dừng ghi và lưu lại log cùng bản sao hiện trạng. Nếu chỉ giao diện lỗi, chọn bản Vercel đã chạy tốt với API hiện tại. Nếu Laravel lỗi, ưu tiên trở về đúng thư mục phát hành cũ hoặc bản mã đã sao lưu cùng `composer.lock`. Các bảng và cột bổ sung có thể giữ nguyên.
2. Khôi phục `.env` đã sao lưu với khóa gốc. Cài lại phụ thuộc theo bước 2 nếu cần. Chỉ khôi phục ảnh khi có mất tệp, sau khi giữ lại ảnh mới. Tránh ghi đè thay đổi phát sinh sau thời điểm sao lưu.
3. Nếu cần phục hồi MySQL, tạo một database **mới và rỗng** trong Alwaysdata, cấp quyền cho tài khoản ứng dụng. Kiểm tra tệp sao lưu không có `USE` hoặc `CREATE DATABASE` trỏ đến database đang chạy. Chọn database mới trong phpMyAdmin, mở **Import → SQL**, chọn bản sao riêng đã xuất ở bước 1 và nhập. Nếu thiếu dung lượng hoặc bị giới hạn số database, dừng và liên hệ hỗ trợ hosting. Giữ nguyên database cũ.
4. Đối chiếu bảng và số dòng với mốc sao lưu. Chỉ đổi `DB_DATABASE` sang bản phục hồi sau khi đã kiểm tra. Chạy `php artisan config:clear`, xác nhận `staging`, kiểm tra bản Laravel tương thích, chạy `php artisan portal:check` và `php artisan config:cache`. Sau đó mở lại bằng `php artisan up`, kiểm tra API và ba vai trò theo bước 5. Chỉ mở lại các tác vụ ghi khi hệ thống ổn định.

### Sao lưu định kỳ tùy chọn

Nếu hosting hỗ trợ PHP Zip với AES, MySQL client và công cụ dump, có thể cấu hình `BACKUP_PATH` riêng ngoài web root, khóa cố định và `BACKUP_DAILY=true`. Laravel cần `php artisan schedule:run` mỗi phút để chạy lịch. Giữ cả tệp ZIP mã hóa và tệp `.hmac` cùng nhau, lưu khóa riêng. `portal:verify` kiểm tra gói. `portal:restore` yêu cầu quyền tạo database riêng có tên bắt đầu bằng `portal_restore_`. Đây là quy trình khác với nhập tệp SQL qua phpMyAdmin.
