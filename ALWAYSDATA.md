# Cập nhật demo Student Management trên Alwaysdata

**Đợt 1 chỉ cập nhật Laravel.** Giữ nguyên giao diện đang chạy trên [Vercel](https://student-management-kohl-zeta.vercel.app/login) cho đến khi cả ba API ở bước 5 trả về JSON với mã 401 và có thể đăng nhập bằng cả ba tài khoản.

Các lệnh dưới đây chạy trong phiên SSH trên Alwaysdata. Dùng đúng thư mục chứa `artisan` của site hiện tại. Nếu thư mục này nằm trong kho Git có cả frontend và backend, lệnh Git vẫn hoạt động khi chạy từ `backend/`. Không đưa tệp sao lưu vào thư mục web hoặc Git.

## 1. Sao lưu trước khi thay đổi

1. Vào [Alwaysdata](https://admin.alwaysdata.com/), chọn đúng tài khoản hosting. Trong **Web → Sites**, kiểm tra tên miền `tungstudentdemo.alwaysdata.net` và đường dẫn tới thư mục `public` của Laravel. Trong **Databases → MySQL**, đối chiếu tên database với `DB_DATABASE` trong `.env` hiện tại.
2. Vào [SSH của Alwaysdata](https://help.alwaysdata.com/en/docs/technical-specifications/login-details/) và chuyển đến thư mục Laravel bằng `cd`. Ví dụ, nếu thư mục web là `~/www/student-management/backend/public` thì chạy `cd ~/www/student-management/backend`. Xác minh bằng các lệnh sau.

   ```bash
   pwd
   ls artisan composer.json .env
   git remote -v
   git status --short --branch
   php -v
   composer --version
   ```

   Kho phải là `tiloo2003-lab/student-management` và nhánh là `main`. Nếu có thay đổi mã trên máy chủ, nhánh khác, hoặc thiếu thư mục Git, hãy dừng và kiểm tra cách triển khai cũ. Không dùng thao tác ép ghi đè. Nên dùng PHP 8.4 cho cả web và SSH. Nếu cần, chạy `export PHP_VERSION=8.4` trong phiên SSH rồi kiểm tra lại bằng `php -v`. [Cách chọn PHP trên Alwaysdata](https://help.alwaysdata.com/en/docs/web-hosting/languages/php/troubleshooting/).
3. Lưu lại phiên bản mã và cấu hình, rồi tạm ngừng truy cập để tránh phát sinh dữ liệu trong lúc sao lưu. Giữ nguyên phiên SSH này và ghi riêng đường dẫn được in ra.

   ```bash
   umask 077
   BACKUP="$HOME/student-backup-$(date +%Y%m%d-%H%M%S)"
   mkdir -p "$BACKUP"
   printf '%s\n' "$BACKUP"
   git rev-parse HEAD > "$BACKUP/commit.txt"
   cp .env "$BACKUP/env.before"
   tar -czf "$BACKUP/uploads.tar.gz" public/uploads
   php artisan down
   ```

4. Mở [phpMyAdmin của Alwaysdata](https://phpmyadmin.alwaysdata.com/) với tài khoản **MySQL** của website. Chọn đúng database bên trái. Mở **Export / Xuất → Quick / Nhanh → SQL → Export / Go**. Nếu dùng **Custom**, chọn tất cả bảng, cả cấu trúc lẫn dữ liệu, lưu thành tệp, tắt tùy chọn tạo hoặc chọn database bằng `CREATE DATABASE` và `USE`. [Thông tin kết nối MySQL](https://help.alwaysdata.com/en/docs/web-hosting/databases/mariadb/).
5. Lưu tệp `.sql` trên máy cá nhân trong thư mục riêng. Xác minh tệp có dung lượng lớn hơn 0, có `CREATE TABLE` và `INSERT INTO` cho các bảng có dữ liệu như `users`, `enrollments` và `grades`. Tải thêm bản sao thư mục sao lưu qua SFTP nếu có thể. Tệp SQL chứa thông tin đăng nhập đã băm và có thể có dữ liệu phiên, cần giữ kín.

**Chưa có bản sao hợp lệ thì dừng.** Nếu chưa cập nhật gì, chạy `php artisan up` để mở lại bản cũ.

## 2. Cập nhật mã Laravel

Chạy từng lệnh trong thư mục chứa `artisan`. Dừng ngay khi gặp lỗi. Giữ nguyên web root ở `public/`.

```bash
git pull --ff-only origin main
git log -1 --oneline
composer install --no-dev --prefer-dist --optimize-autoloader --no-interaction
composer check-platform-reqs --no-dev
```

Nếu Git báo xung đột hoặc Composer báo thiếu extension, giải quyết nguyên nhân trước khi nâng cấp. Giữ nguyên `composer.lock`, `public/uploads`, thư mục `storage` và tệp `.env` đang dùng.

## 3. Chỉnh đúng các biến trong .env hiện có

Mở bằng `nano .env`, tìm từng khóa, sửa tại chỗ và chỉ thêm khi chưa có. Với nano, nhấn **Ctrl+O**, **Enter**, rồi **Ctrl+X**. Tránh tạo hai dòng cho cùng một biến.

```dotenv
APP_ENV=staging
APP_DEBUG=false
APP_URL=https://tungstudentdemo.alwaysdata.net
FRONTEND_URL=https://student-management-kohl-zeta.vercel.app
SCHOOL_TIMEZONE=Asia/Ho_Chi_Minh
DEMO_MODE=true
DEMO_ALLOW_RESET=false
```

- Giữ bản gốc của `APP_KEY`, `DB_*`, thông tin SMTP và các khóa sao lưu. Không tạo khóa ứng dụng mới. Nếu muốn gửi thư khôi phục tài khoản thật, cần cấu hình dịch vụ gửi thư hoạt động.
- Nếu tài khoản hosting chưa có dịch vụ hàng đợi, dùng `QUEUE_CONNECTION=sync`. `SESSION_DRIVER=file` và `CACHE_STORE=file` phù hợp nếu đang dùng lưu trữ tệp. Giữ `BACKUP_DAILY=false` nếu chưa thiết lập tác vụ và nơi lưu bản sao tự động.
- CORS của staging chỉ cho phép `https://student-management-kohl-zeta.vercel.app`. Giữ nguyên `VITE_API_URL=https://tungstudentdemo.alwaysdata.net/api` trên Vercel. Không thay đổi cấu hình hay triển khai giao diện trong đợt này.

## 4. Nâng cấp và kiểm tra

Xóa cache cấu hình và route cũ để Laravel nhận đúng môi trường và các đường dẫn mới.

```bash
php artisan config:clear
php artisan route:clear
php artisan view:clear
php artisan env
```

Chỉ tiếp tục khi kết quả là **staging** và kết nối đang trỏ tới đúng database demo đã sao lưu. Lệnh sau dừng tại bước gặp lỗi.

```bash
php artisan portal:upgrade && php artisan portal:check && php artisan config:cache
```

Chỉ `portal:upgrade` thay đổi cấu trúc MySQL. Lệnh tạo các bảng còn thiếu cho lượt thích, nhật ký, khôi phục mật khẩu và thêm cột phiên bản cùng các cột lưu lớp và tín chỉ tại thời điểm đăng ký. Có thể chạy lại. Không ghi lại dữ liệu cũ, đổi email hoặc đặt lại mật khẩu. Các dòng cũ thiếu cả ba giá trị lịch sử sẽ được cảnh báo, báo cáo dùng lớp và tín chỉ hiện tại. Lịch sử thao tác chỉ có từ lúc hệ thống bắt đầu ghi nhật ký.

**Không chạy** `schema.sql`, `seed.sql`, `demo:reset`, `migrate:fresh`, `migrate`, `demo:populate` hay `portal:check --production` trên demo này.

Khi thấy `Portal checks passed.` và tạo cache thành công, chạy tiếp các lệnh dưới đây. Nếu có lỗi dữ liệu, lưu kết quả để kiểm tra, giữ nguyên dữ liệu và xem bước 6 nếu cần mở lại bản cũ.

```bash
php artisan route:list --path=api/activity
php artisan route:list --path=api/grade-review
php artisan route:list --path=api/teacher/courses
php artisan up
```

## 5. Xác nhận API trước khi phát hành giao diện

Gọi thẳng Alwaysdata bằng SSH, không gửi token. Thay `38` bằng ID lớp có thật nếu khác. Có thể lấy ID từ URL khi mở lớp bằng tài khoản Teacher.

```bash
API=https://tungstudentdemo.alwaysdata.net/api
for path in activity grade-review teacher/courses/38/history
do
  curl -sS -H 'Accept: application/json' -w "\n$path  HTTP %{http_code}  %{content_type}\n" "$API/$path"
done
```

Mỗi dòng phải cho **HTTP 401**, `application/json` và thông báo `Unauthenticated.`. Mã 404 thường do code hoặc cache route cũ, hoặc web root trỏ sai. Mã 503 thường do chưa mở lại site. Nếu gặp 500, xem log Laravel trong `storage/logs`, kiểm tra quyền ghi `storage`, `bootstrap/cache` và PHP của site. Giữ `APP_DEBUG=false`.

Kiểm tra CORS cho đăng nhập.

```bash
curl -sSi -X OPTIONS "$API/login" \
  -H 'Origin: https://student-management-kohl-zeta.vercel.app' \
  -H 'Access-Control-Request-Method: POST' \
  -H 'Access-Control-Request-Headers: content-type'
```

Kết quả cần có `Access-Control-Allow-Origin: https://student-management-kohl-zeta.vercel.app`. Các tên miền khác không được có giá trị khớp với origin của chúng. Không dùng dấu `*`.

Đăng nhập từ [trang demo hiện tại](https://student-management-kohl-zeta.vercel.app/login) lần lượt với mật khẩu `password`, vào Workspace, tải lại trang rồi đăng xuất trước khi chuyển vai trò.

| Vai trò | Email | Sau khi phát hành giao diện mới |
|---|---|---|
| Admin | `admin1@school.test` | Activity log → lọc Grades |
| Teacher | `gv001@school.test` | My course sections → Grades → History |
| Student | `sv0001@school.test` | Course registration → xem Available |

Trong thời gian chờ giao diện mới, chỉ xem dữ liệu. Giao diện cũ thiếu trường phiên bản khi lưu điểm và điểm danh. Khi các kiểm tra đạt, xác nhận để phát hành giao diện mới và thử lại ba vai trò. Nhật ký trống trên máy chủ vừa nâng cấp là bình thường nếu chưa phát sinh thay đổi.

## 6. Khôi phục khi có lỗi

1. Nếu trang đang mở, chạy `php artisan down` và giữ bản sao trạng thái hiện tại trước khi khôi phục. Nếu đã đổi phiên SSH, đặt lại biến `BACKUP` bằng đường dẫn đã ghi ở bước 1 và quay về thư mục chứa `artisan`.
2. **Nếu chỉ lỗi mã hoặc cấu hình**, dùng lại mã và môi trường trước đó. Việc nâng cấp chỉ bổ sung bảng và cột nên thường có thể giữ nguyên MySQL. Kiểm tra Git trước, tránh ghi đè thay đổi trên máy chủ.

   ```bash
   git status --short
   git switch --detach "$(cat "$BACKUP/commit.txt")"
   cp "$BACKUP/env.before" .env
   composer install --no-dev --prefer-dist --optimize-autoloader --no-interaction
   php artisan config:clear
   php artisan route:clear
   php artisan view:clear
   ```

3. **Nếu cần khôi phục MySQL**, tạo database trống riêng trên Alwaysdata, cấp quyền cho tài khoản MySQL phù hợp, rồi chọn đúng database trống trong phpMyAdmin. Kiểm tra tệp SQL không có `USE` hoặc `CREATE DATABASE` trỏ về database đang dùng. Chọn **Import → Choose file → tệp .sql đã lưu → SQL → Import**. Kiểm tra số bản ghi rồi sửa `DB_DATABASE` trong `.env` sang bản đã phục hồi và kiểm tra các biến kết nối. Không xóa database gốc. Nếu không đủ dung lượng hoặc hạn mức tạo database, dừng và dùng [hướng dẫn khôi phục của Alwaysdata](https://help.alwaysdata.com/en/docs/web-hosting/backups/restore-a-site/) sau khi bảo toàn dữ liệu mới. Khôi phục đè sẽ mất thay đổi phát sinh sau mốc sao lưu.
4. Chỉ khôi phục ảnh từ `uploads.tar.gz` nếu có mất tệp. Kiểm tra `APP_ENV=staging`, chạy `php artisan config:cache` rồi `php artisan up`. Thử lại đăng nhập với giao diện cũ. Nếu đã quay về mã trước, các API mới có thể lại trả về 404. Giữ nguyên giao diện cũ cho đến lần nâng cấp thành công. Khi sẵn sàng thử lại, dùng `git switch main` sau khi kiểm tra trạng thái Git và sao lưu lần nữa.
