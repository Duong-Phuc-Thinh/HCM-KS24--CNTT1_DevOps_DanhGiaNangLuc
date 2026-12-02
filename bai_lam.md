# Bài làm DevOps – ShopLite

Họ tên:Duong Phuc Thinh
Mã sinh viên:N24DTCN081
Lớp:CNTT1
Repository:https://github.com/Duong-Phuc-Thinh/HCM-KS24--CNTT1_DevOps_DanhGiaNangLuc

## Pha 1 (không dùng AI) – tự đánh dấu phần đã push trước mốc 1

- [ x] 4.1.1 Git  - [ x] 4.1.2 Nginx  - [ x] 4.1.3 PostgreSQL
- [ x] 4.2.1 Dockerfile  - [ x] 4.2.2 docker-compose  - [x ] 4.2.3 CI

## Pha 2 (được dùng AI)

### Báo cáo sự cố hệ thống junior/

| # | Hiện tượng (lỗi gì, xem ở đâu) | Nguyên nhân | Cách sửa | Kiểm chứng bằng lệnh nào |
|---|---|---|---|---|
| 1 | `docker compose -f junior/docker-compose.yml up -d --build` báo không tìm thấy thư mục `./app` | `junior/docker-compose.yml` nằm trong `junior/`, nên `build: ./app` trỏ vào `junior/app` không tồn tại | Sửa `api.build` thành `../app` | `docker compose -f junior/docker-compose.yml config --quiet` và `up -d --build` |
| 2 | `api` không kết nối được tới host `postgres` (`UnknownHostException` / lỗi kết nối trong `docker compose logs api`) | `postgres` chỉ nối mạng `data`, còn `api` chỉ nối mạng `backend`, hai container bị cô lập | Cho `api` tham gia cả hai mạng `data` và `backend` | `docker compose -f junior/docker-compose.yml logs api` và `curl -s http://localhost:8090/actuator/health` |
| 3 | `api` kết nối `postgres` bị `Connection refused` ở cổng `5433` | `api.environment.DB_PORT` đặt là `"5433"` trong khi `postgres:16-alpine` lắng nghe cổng `5432` trong Docker network | Sửa `DB_PORT` của `api` thành `"5432"` | `curl -s http://localhost:8090/actuator/health` trả `"db":{"status":"UP"}` |
| 4 | `api` khởi động trước khi PostgreSQL hoàn tất `initdb` trên volume trống nên lỗi rồi phải restart | `depends_on: - postgres` chỉ chờ container chạy, chưa có `healthcheck` cho `postgres` và `api` | Thêm `healthcheck` (`pg_isready`) cho `postgres`, thêm `healthcheck` (`wget` `/actuator/health`) cho `api`, đặt `depends_on` dùng `condition: service_healthy` | `docker compose -f junior/docker-compose.yml ps` (cả `postgres` và `api` ở trạng thái `healthy`, restart count = `0`) |
| 5 | Gọi `http://localhost:8090` bị `Connection reset` / `Empty reply from server` | `gateway` ánh xạ `"8090:8080"` trong khi `junior/nginx/default.conf` cấu hình `listen 80;` | Sửa cổng `gateway` thành `"8090:80"` và chờ `api` `healthy` mới chạy `gateway` | `curl -i http://localhost:8090/api/products` trả HTTP `200` |
| 6 | (Nâng cao 4.3.4 a, b) Cần tự khởi động lại khi lỗi và giới hạn RAM cho `api` | Chưa khai báo `restart` và `mem_limit` cho các dịch vụ | Thêm `restart: unless-stopped` cho cả 3 dịch vụ, chỉ `gateway` mở cổng `8090:80`, thêm `mem_limit: 512m` cho `api` | `docker inspect` kiểm tra `RestartPolicy`, `Memory`, `Ports` |

### Pipeline phát hành (release.yml): lỗi đã sửa

1. **Sai tên runner:** `runs-on: ubuntu-lastest` bị sai chính tả → sửa thành `ubuntu-latest`.
2. **Sai thư mục chạy Gradle & quyền thực thi:** `./gradlew test` chạy ở root repo thay vì `app/` → tách job `test` với `working-directory: app`, chuẩn hóa LF và `chmod +x gradlew` trước khi chạy `./gradlew test --no-daemon`.
3. **Sai địa chỉ registry GHCR:** `registry: ghcr.com` → sửa thành `registry: ghcr.io`.
4. **Thiếu quyền ghi package lên GHCR:** `GITHUB_TOKEN` mặc định không có quyền ghi package → thêm `permissions: contents: read` và `packages: write` cho job `image`.
5. **Sai đường dẫn Dockerfile:** `file: Dockerfile` trỏ về root repo thay vì `./app/Dockerfile` → sửa thành `file: ./app/Dockerfile` (cùng `context: ./app`).
6. **Tên repository owner viết hoa gây lỗi định dạng Docker tag:** `github.repository_owner` (`Duong-Phuc-Thinh`) có chữ hoa, vi phạm chuẩn OCI lowercase → thêm bước chuyển `github.repository_owner` sang chữ thường (`tr '[:upper:]' '[:lower:]'`).
7. **Nâng cao (4.3.4 c, d):** Cho job `image` phụ thuộc `needs: test` để chỉ đẩy image khi test xanh; đẩy thêm tag `:latest`; truyền `build-args: APP_VERSION=${{ github.ref_name }}` kết hợp `ARG APP_VERSION=dev` và `ENV APP_VERSION=${APP_VERSION}` trong `app/Dockerfile` để `GET /api/version` trả đúng tên tag.

### Nhật ký dùng AI

| # | Bạn hỏi AI điều gì | AI gợi ý gì | Bạn giữ / sửa / bỏ, vì sao |
|---|---|---|---|
| 1 | Chẩn đoán các lỗi khiến `junior/docker-compose.yml` không lên được và bổ sung healthcheck + cấu hình Junior+ | AI chỉ ra 5 lỗi (`build: ./app`, lệch network `data`/`backend`, `DB_PORT=5433`, thiếu `healthcheck` + `condition: service_healthy`, `gateway` port `8090:8080`) và gợi ý `wget` kiểm tra `/actuator/health`, `mem_limit: 512m`, `restart: unless-stopped` | **Giữ** toàn bộ bản sửa network, port, `healthcheck` và `mem_limit`; **kiểm tra kỹ** lệnh `healthcheck` dùng `wget` thay vì `curl` vì `eclipse-temurin:17-jre-alpine` không cài sẵn `curl` |
| 2 | Sửa lỗi pipeline `.github/workflows/release.yml` để đẩy image GHCR và đáp ứng phần nâng cao 4.3.4 c, d | AI chỉ ra các lỗi `ubuntu-lastest`, thiếu `working-directory: app`, `ghcr.com`, thiếu `packages: write`, `file: Dockerfile`, chữ hoa ở `repository_owner`, và đề xuất thêm `ARG/ENV APP_VERSION` + `needs: test` + tag `latest` | **Giữ** phần tách `test` → `image` (`needs: test`), lowercase owner qua `tr`, sửa `ghcr.io` và `file: ./app/Dockerfile`; **giữ** `ARG APP_VERSION=dev` để khi chạy độc lập vẫn mặc định `dev` còn khi build tag `deploy-*` thì trả đúng tên tag |
