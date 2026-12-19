# Đối chiếu mã nguồn và nghiệm thu demo

[Trang demo](https://student-management-kohl-zeta.vercel.app/login) · [README](../README.md) · [Bộ dữ liệu](../database/README.md) · [Hướng dẫn máy chủ](../ALWAYSDATA.md)

## 19.52 · Trạng thái trước khi đồng bộ

Nhánh local `main` và tham chiếu `origin/main` lưu trên máy cùng trỏ đến `0a24be7` khi rà soát. Mốc này đã có API Laravel mới. Giao diện đang chạy được phát hành riêng. **Không dùng bản frontend ở commit này để triển khai lại demo.** Giao diện cũ thiếu `version` khi gửi điểm và điểm danh. API hiện tại yêu cầu trường này ở từng dòng, nên yêu cầu cũ có thể bị từ chối với HTTP 422.

| Nguồn frontend | Số tệp đầu vào | Dấu phiên bản |
|---|---:|---|
| Commit `0a24be7` | 52 | `sm-e3e07996f7b2cc9827` |
| Thư mục làm việc ở bước 19.52 | 65 | `sm-1741287eb74ad00678` |
| Bản Vercel đã ghi nhận khi đối chiếu | — | `sm-1741287eb74ad00678` |

Dấu này lấy 18 ký tự đầu của SHA-256 rồi thêm tiền tố `sm-`. Đầu vào là `index.html`, `package.json`, `package-lock.json`, `vite.config.js`, `vercel.json`, hai tệp `public/favicon.svg` và `public/icons.svg` cùng mã trong `src/` trừ `*.test.js`. Sắp xếp theo đường dẫn tương đối trong `frontend/`, dùng dấu `/` và ghép tên, byte NUL, nội dung gốc, byte NUL cho mỗi tệp. Thay đổi LF/CRLF có thể làm đổi dấu. Các biến môi trường khi build nằm ngoài phép đối chiếu này. Bản phát hành thủ công đã gắn thẻ `portal-release` vào HTML, bản build từ Git có thể thiếu thẻ đó.

### Phạm vi rà soát Git

| Nhóm | Quyết định |
|---|---|
| `frontend/` | Giữ 40 tệp đã sửa và 15 tệp mới cùng nhau. Bao gồm các thành phần dùng chung, luồng đăng nhập, nhật ký, điểm, điểm danh, đăng ký, xử lý lỗi, cấu hình API, kiểm thử và lockfile. Các import nội bộ đều tìm thấy tệp đích. |
| `database/schema.sql`, `database/seed.sql` | Giữ thay đổi có sẵn để cài bộ mẫu gốc trong môi trường riêng. Không chạy trên dữ liệu hiện hữu. |
| `database/demo.sql`, `database/README.md` | Bộ bàn giao đã xử lý và hướng dẫn dựng trên MySQL trống. Tệp `.gitattributes` cố định LF để đối chiếu checksum. |
| `README.md`, `ALWAYSDATA.md`, `docs/` | Tài liệu, biên bản kiểm tra và ba ảnh dựng ngoại tuyến. |
| `check-ui-1951.mjs` | Có thể giữ làm kịch bản nghiệm thu cho mốc 19.51. Chỉ chạy khi được phép đăng nhập vào website dùng chung. |
| `.gitignore` | Loại cấu hình cá nhân, tệp xuất SQL ngoài danh sách bàn giao, tệp ZIP gốc và ba công cụ triển khai riêng của máy. Giữ các mẫu biến môi trường. |

Ba công cụ giữ riêng là `deploy-vercel-demo.mjs`, `database/alwaysdata-demo-1945.php` và `database/prepare-alwaysdata-demo.php`. Chúng phụ thuộc quy trình phát hành, quyền vận hành hoặc đường dẫn trên máy cá nhân. Không đưa tệp `.env` thật, thư mục `.vercel/`, token, bản sao lưu riêng, `node_modules/`, `vendor/` hoặc `dist/` vào gói mã nguồn.

Kịch bản [check-ui-1951.mjs](../check-ui-1951.mjs) chờ API trực tiếp trên Alwaysdata, **28** bản ghi nhật ký và **0** hồ sơ cần xem xét. Đổi sang proxy cùng tên miền hoặc phát sinh thêm hoạt động có thể khiến điều kiện cũ không còn phù hợp. Kịch bản có đăng nhập và đăng xuất thật, có thể tải Playwright qua npm. Không dùng làm bước tự động trong đợt rà soát ngoại tuyến.

### Cấu hình cần xác nhận trước lần push sau

1. Kiểm tra kho, nhánh kết nối và chế độ tự động phát hành của dự án Vercel. Đối chiếu thư mục gốc `frontend`, lệnh `npm run build` và đầu ra `dist`. Giữ quy tắc chặn tự động triển khai trên `main` ở bước 19.54.
2. Đọc [quy tắc chọn API](../frontend/src/portalConfig.js). `VITE_PRODUCTION_API_URL` được ưu tiên, tiếp đến là `VITE_API_URL` từ xa và cuối cùng là `/api`. Để giữ cách gọi trực tiếp như kịch bản 19.51, xác nhận URL có hiệu lực là `https://tungstudentdemo.alwaysdata.net/api`. Biến `VITE_DEMO_MODE=true` bật các nút demo, giá trị `false` ẩn chúng. Không đặt bí mật trong biến `VITE_*`.
3. Khi dùng `/api`, [các rewrite](../frontend/vercel.json) chuyển `/api/*` và `/uploads/*` đến Alwaysdata trước khi trả `index.html`. Điều kiện host chỉ khớp tên miền demo chính. Một URL preview khác tên miền cần cấu hình API và CORS phù hợp. Giữ nguyên giới hạn CORS staging cho trang demo.
4. Xem lại thay đổi và danh sách tệp mới theo nhóm. Tránh thêm toàn bộ thư mục một cách tự động. Kiểm tra backend tương thích trước khi phát hành frontend. Việc đồng bộ và phát hành cần phê duyệt riêng.

## 19.53 · Hồ sơ bàn giao

| Mốc | Kết quả và phạm vi |
|---|---|
| Kiểm thử trước đợt bàn giao | Đã ghi nhận 32 bài kiểm thử PHPUnit với 414 assertions, smoke test backend, 11 bài kiểm thử frontend, lint và build. |
| 19.50 | `ALL CHECKS PASSED` theo kết quả nghiệm thu máy chủ đã cung cấp. |
| 19.51 | `3/3 UI CHECKS PASSED`. Admin xem báo cáo, nhật ký và hồ sơ chờ xét. Teacher xem điểm, điểm danh và lịch sử. Student xem đăng ký, thời khóa biểu, điểm và điểm danh. |
| 19.52–19.53 | Rà soát Git, cấu hình, các import, đường dẫn tài liệu và ảnh. Đọc tệp SQL dưới dạng văn bản, đối chiếu 20 bảng, 22 khóa ngoại, quan hệ điểm và điểm danh, 28 hồ sơ đã xử lý và ba mật khẩu demo. |

Ba ảnh trong README được dựng bằng React với dữ liệu giả lập lấy từ bản SQL bàn giao. Không dùng các ảnh này làm bằng chứng đã đăng nhập lại. Số liệu thuộc mốc bàn giao, website dùng chung có thể phát sinh thay đổi.

## 19.54 · Đồng bộ GitHub và giữ nguyên bản demo

Vercel kết nối với `tiloo2003-lab/student-management`, dùng thư mục `frontend`, preset Vite và nhánh Production `main`. Khi kiểm tra trước khi đồng bộ, tên miền demo đang phục vụ bản phát hành bằng CLI có dấu `sm-1741287eb74ad00678`.

[Cấu hình Vercel](../frontend/vercel.json) đặt `git.deploymentEnabled.main` thành `false`. Theo [tài liệu Vercel](https://vercel.com/docs/project-configuration/git-configuration), quy tắc này chặn triển khai tự động từ Git trên `main`. Các nhánh khác vẫn có thể tạo Preview. Phát hành thủ công là thao tác riêng cần được duyệt.

Sau khi push, đối chiếu SHA trên GitHub, lịch sử Deployments và bản đang phục vụ tên miền demo. Dấu của mã nguồn đã sửa cấu hình có thể khác dấu của website vì phép tính bao gồm `vercel.json`. Giữ nguyên bản đang chạy khi chỉ đồng bộ Git.

## 19.55 · Nghiệm thu cuối

Dùng bản sao sạch và MySQL trống riêng để thử cài đặt theo README. Đối chiếu số liệu, thử ba vai trò, kiểm tra tải lại trang, xuất PDF và tình huống xung đột khi lưu. Thử thao tác ghi trên bản riêng. Chỉ đóng gói mã nguồn và đánh dấu phiên bản sau khi nghiệm thu đạt.
